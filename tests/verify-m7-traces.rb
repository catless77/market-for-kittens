# Independent scalar event replay, reading actual emitted traces and upstream M6 input/config.
require 'csv'
require 'digest'
OUT=ARGV.fetch(0,'results-m7'); M6=ARGV.fetch(1,'results-m6'); M5=ARGV.fetch(2,'results-m5')
CLS=%w[W G B]; MODES=%w[center W_corner G_corner B_corner]; EPS=1e-8
$count=0
def check(x,msg); raise "M7 TRACE FAIL: #{msg}" unless x; $count+=1; end
def read(n,dir=OUT); CSV.read(File.join(dir,n),headers:true); end
def num(r,k); x=r[k]; x.nil?||x.empty? ? nil : Float(x); end
def close(a,b); return a.nil?&&b.nil? if a.nil?||b.nil?; (a-b).abs<=1e-7*[1,a.abs,b.abs].max; end
def same(a,b,msg); check(close(a,b),"#{msg}: #{a} != #{b}"); end
def key(r,ks); ks.map{|k|r[k]}; end
[['m6_input_receipt.csv',M6],['m5_input_receipt.csv',M5]].each do |filename,dir|
  read(filename).each do |r|
    f=File.join(dir,r['file']);check(File.size(f)==Integer(r['bytes'])&&Digest::MD5.file(f).hexdigest==r['md5'],'upstream bytes')
  end
end
c=read('m7-constants.csv').to_h{|r|[r['parameter'],num(r,'value')]}
policy=read('policies.csv').to_h{|r|[r['policy'],r]}; grid=read('m6_grid.csv').to_h{|r|[r['regime'],r]}
check(policy.size==20&&grid.size==99,'policy and regime counts')
%w[m5_factorial_grid.csv m5_stress_grid.csv m6_grid.csv].each{|f| check(File.binread(File.join(OUT,f))==File.binread(File.join(M6,f)),'exact design snapshot')}
axes=%w[fixed post cost loss reference]; tables=axes.to_h{|k|[k,read("m6-#{k}.csv",M6).to_h{|r|[r['level'],r]}]}
features=read('m5_world_features.csv',M6).to_h{|r|[key(r,%w[scope cell market seed]),r]}
cases=read('trace_cases.csv').group_by{|r|r['case']}; trace=read('monthly_traces.csv').group_by{|r|r['case']}
want=[]
policy.each_value do |p|
  regs=case p['design'];when 'reference' then %w[3 66 83 101];when 'policy' then ['66'];else %w[3 66 83];end
  features.each_value do |z|
    next unless z['seed']=='270501'&&z['defined']=='TRUE'
    selected=case p['design'];when 'reference' then %w[1 96 106].include?(z['cell'])&&%w[GO QA DE].include?(z['market']);when 'policy' then z['cell']=='36'&&z['market']=='GO';else z['cell']=='36'&&z['market']=='QA';end
    next unless selected
    regs.product(MODES).each{|r,w|want<<[p['policy'],r,w,*key(z,%w[scope cell market seed])].join('|')}
  end
end
check(cases.keys.sort==want.sort&&trace.keys.sort==want.sort,'fixed trace coverage')
# Scalar water filling using active sets and saturation, not R's simultaneous residual loop.
def allocate(cap,weights)
  out=[0.0,0.0,0.0];active=(0..2).select{|i|cap[i]>EPS};rest=1.0
  while rest>EPS&&!active.empty?
    ws=active.sum{|i|weights[i]};eff=active.to_h{|i|[i,ws>EPS ? weights[i] : cap[i]]};sw=eff.values.sum
    break if sw<=EPS
    sat=active.select{|i|cap[i]<=rest*eff[i]/sw}
    if sat.empty?
      active.each{|i|out[i]=rest*eff[i]/sw};break
    end
    sat.each{|i|out[i]=cap[i];rest-=cap[i]};active-=sat
  end
  out
end
def clip(x,lo,hi); [[x,lo].max,hi].min; end
def share(a); s=a.sum; s>EPS ? a.map{|v|v/s} : [0.0]*3; end
# Reconstruct the feasible joint point independently from M6 configuration and source features.
def joint(z,g,tables,mode)
  tabs=tables.to_h{|k,t|[k,t.fetch(g.fetch(k))]}; q0=num(z,'q0')||0.0
  wh=[clip(q0-num(tabs['reference'],'q_width'),0,1),clip(q0+num(tabs['reference'],'q_width'),0,1)]
  ordered=tabs['post']['relation']=='ordered';coupled=tabs['cost']['relation']=='coupled'
  ah=ordered ? [0.0,wh[1]] : [clip(q0-num(tabs['post'],'local_width'),0,1),clip(q0+num(tabs['post'],'local_width'),0,1)]
  wk=%w[w_cost_lo w_cost_hi].map{|x|num(tabs['reference'],x)}
  out=CLS.map.with_index do |k,i|
    x=k.downcase; f=%w[lo hi].map{|e|num(tabs['fixed'],"#{x}_#{e}")};l=%w[lo hi].map{|e|num(tabs['loss'],"#{x}_#{e}")};q=i==0 ? wh : ah
    cost=i==0||coupled ? wk : %w[lo hi].map{|e|num(tabs['cost'],"#{x}_#{e}")}
    if mode=='center'; [f,q,cost,l].map{|pair|pair.sum/2.0}
    elsif mode.start_with?(k+'_'); [f[1],q[1],cost[0],l[0]]
    else [f[0],q[0],cost[1],l[1]];end
  end
  if ordered; [1,2].each{|i|out[i][1]=mode=='center' ? out[0][1]/2.0 : [out[i][1],out[0][1]].min};end
  out.each{|a|a[2]=wk.sum/2.0} if coupled
  out
end
cases.each do |id,rows|
  check(rows.map{|r|r['practice']}.sort==CLS.sort,'three trace practices'); rr=CLS.map{|k|rows.find{|r|r['practice']==k}}
  p=policy.fetch(rr[0]['policy']);g=grid.fetch(rr[0]['regime']);z=features.fetch(key(rr[0],%w[scope cell market seed]));mode=rr[0]['witness']
  point=joint(z,g,tables,mode)
  terms=rr.each_with_index.map do |r,i|
    %w[F A D V q0 royalty].each{|k|same(num(r,k),num(z,k),'trace exposure')}
    %w[f q k l].each_with_index{|k,j|same(num(r,k),point[i][j],'joint coordinate')}
    f,q,k,l=point[i]; rate=1-num(z,'royalty'); v=[rate*num(z,'F')*f,rate*num(z,'A')*q,num(z,'D')*k,num(z,'V')*l]
    %w[fixed post delivery loss].zip(v).each{|field,val|same(num(r,field),val,'financial term')};same(num(r,'pi'),v[0]+v[1]-v[2]-v[3],'static bridge');v
  end
  months=Integer(p['months']);lag=Integer(p['lag']);capital=num(p,'capital'); end_t=months+lag
  rtrace=trace.fetch(id).to_h{|r|[[Integer(r['month']),r['practice']],r]};check(rtrace.size==end_t*3&&trace.fetch(id).size==end_t*3,'monthly key coverage')
  cap=%w[w g b].map{|v|num(p,"#{v}_initial")*c['initial_capacity']};cash=cap.map{|k|k*capital}
  req=[c['bid_initial']]*3;signal=[0.0]*3;util=[0.0]*3;prior=[0.0]*3;streak=[0]*3;cohorts={}
  (1..end_t).each do |t|
    startcap=cap.dup;open=cash.dup;due=cohorts.delete(t)||[[0.0,0.0,0.0],[0.0,0.0,0.0]];post,loss=due
    ex,wd,en,inj,sub,bid,served,fixed,delivery=Array.new(9){[0.0]*3}
    phase=t<=months ? 'intake' : 'drain'
    3.times{|i|cash[i]+=post[i]-loss[i]}
    if phase=='intake'
      3.times do |i|
        next if cap[i]<=EPS
        if cash[i]< -EPS||cash[i]+EPS<c['subscription']*cap[i]; ex[i]=cap[i]
        elsif streak[i]>=c['exit_streak']&&cash[i]<c['exit_reserve']*capital*cap[i]; ex[i]=cap[i]*c['exit_fraction'];end
        wd[i]=[cash[i],0.0].max*ex[i]/cap[i];cash[i]-=wd[i];cap[i]-=ex[i]
      end
      if p['entry']=='responsive'&&t>=c['entry_start']
        scores=3.times.map{|i|cap[i]>EPS&&util[i]>=c['entry_utilization'] ? [signal[i],0.0].max : 0.0};room=[c['entry_step'],[c['capacity_limit']-cap.sum,0.0].max].min
        sh=share(scores);3.times{|i|en[i]=sh[i]*room;inj[i]=en[i]*capital;cap[i]+=en[i];cash[i]+=inj[i]}
      end
      3.times{|i|sub[i]=c['subscription']*cap[i];cash[i]-=sub[i]}
      if p['visibility']=='paid'
        3.times do |i|
          req[i]=clip(req[i]*(prior[i]>=0&&util[i]<c['bid_utilization'] ? c['bid_up'] : c['bid_down']),c['bid_min'],c['bid_max']) if t>1
          bid[i]=[req[i]*cap[i],c['bid_cash_fraction']*[cash[i],0.0].max].min;cash[i]-=bid[i]
        end
      end
      weights=share(cap)
      if p['visibility']=='paid'&&bid.sum>EPS;paid=share(bid);weights=3.times.map{|i|(1-c['paid_weight'])*weights[i]+c['paid_weight']*paid[i]};end
      caps=3.times.map{|i|m=terms[i][0]-terms[i][2];m< -EPS ? [cap[i],[cash[i],0.0].max/(-m)].min : cap[i]}
      served=allocate(caps,weights)
      3.times{|i|fixed[i]=terms[i][0]*served[i];delivery[i]=terms[i][2]*served[i];cash[i]+=fixed[i]-delivery[i]}
      cohorts[t+lag]=[3.times.map{|i|terms[i][1]*served[i]},3.times.map{|i|terms[i][3]*served[i]}]
    end
    op=3.times.map{|i|post[i]-loss[i]-sub[i]-bid[i]+fixed[i]-delivery[i]}
    if phase=='intake'
      3.times do |i|
        signal[i]=(1-c['signal_weight'])*signal[i]+c['signal_weight']*(cap[i]>EPS ? op[i]/cap[i] : 0.0)
        streak[i]=op[i]< -EPS&&cap[i]>EPS ? streak[i]+1 : 0;util[i]=served[i]/(cap[i]>EPS ? cap[i] : 1.0);prior[i]=op[i]
      end
    end
    vals=[startcap,open,post,loss,ex,wd,en,inj,cap,sub,req,bid,served,fixed,delivery,cash,op,signal,streak,util]
    fields=%w[k_open cash_open due_post due_loss exit withdraw entry inject capacity subscription request bid enrolled fixed delivery cash operating signal streak utilization]
    CLS.each_with_index do |k,i|
      r=rtrace.fetch([t,k]);check(r['phase']==phase,'event phase')
      fields.zip(vals).each{|field,v|same(num(r,field),v[i],"#{id} month #{t} #{k} #{field}")}
    end
  end
  check(cohorts.empty?,'independent terminal settlement')
end
puts "PASS: #{$count} independent M7 trace, source, parameter and scalar event checks on #{cases.size} actual trajectories"
