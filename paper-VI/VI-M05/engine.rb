# VI-M05 exact primary evaluator. See frozen DESIGN.json for units and rules.
require 'json'
OUT=ARGV.fetch(0)
def rows(n)
 f=File.open("#{OUT}/#{n}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
end
def r(x);Rational(x);end
def fmt(x);x.is_a?(Rational)&&x.denominator==1 ? x.numerator.to_s : x.to_s;end
def put(f,x);f.puts x.map{|v|fmt(v)}.join("\t");end
def file(n,h);f=File.open("#{OUT}/#{n}.tsv",'w');put(f,h);f;end
D=(0..3).map{|t|r('9/10')**t};DS=D.sum
P=rows('physical').to_h{|a|[a['physical'],a]}
S=rows('services').to_h{|a|[a['service'],a]}
A=rows('actions').group_by{|a|[a['cell'],a['player']]}
C=rows('cells')
# per-player aggregate fields indexed explicitly
AG=%w[N Z PVZ fee transfer profit paid_contacts paid_admitted ref_admitted O A retained founder_hours team_hours]
PROFILE=%w[N Z PVZ fee transfer profit paid_contacts paid_admitted ref_admitted]
MET=%w[x teaching placement delegation N Z rate fee transfer real_cost profit learner surplus paid_contacts paid_admitted ref_admitted O A retained concentration N_i Z_i profit_i share_i founder_hours team_hours]
def service(c,p,a,k)
 s=S.fetch(a['service']);x,z=r(s['x']),r(s['z']);v=z*(1-x);h=s['mode']=='supervised' ? (1-x-v)/4 : 0;l=1-x-v-h
 theta=(c['asym']=='1'&&k==1) ? r('3/4') : 1
 t=l/2;u=g=l/4;d=s['mode']=='solo' ? 0 : 1;cf=4+p['e'].to_i*t;ct=8*d
 qf=r('1/4')+theta*(t/2+3*u/4)+3*g/4+x*l/2
 qt0=r('1/4')+r(p['tech'])/2+r('1/4')/4;qt=qt0+4*theta*h*(1-qt0)
 mix=(cf*qf+ct*qt)/(cf+ct)
 w=c['rank']=='blind' ? 1 : (c['signal']=='founder' ? qf : mix)
 {id:a['action'].to_i,service:a['service'].to_i,b:r(a['bid']),w:w,x:x,t:t,v:v,h:h,d:d,cf:cf,ct:ct,qf:qf,qt:qt,a:1+3*x/2+(p['eta'].to_i+2*x)*qf,c:r('1/2')+x/8}
end
def alloc(rule,u,v)
 a=[u,v];b=a.map{|s|s[:b]};w=a.map{|s|s[:w]};active=(0..1).select{|i|b[i]>0};f=[r(0),r(0)];pay=f.dup;reserve=r('1/2')
 case rule
 when 'neutral';return [f,pay]
 when 'rotation';f=w.map{|x|r(x)/w.sum};return [f,pay]
 when 'flat','weighted'
  return [f,pay] if active.empty?
  weights=active.map{|i|w[i]*(rule=='weighted' ? b[i] : 1)}
  active.each_with_index{|i,j|f[i]=r(weights[j])/weights.sum;pay[i]=rule=='flat' ? 1 : b[i]}
 when 'first','gsp'
  return [f,pay] if active.empty?
  scores=b.zip(w).map{|x,y|x*y}
  if rule=='first'
   win=active.select{|i|scores[i]==active.map{|j|scores[j]}.max}
   win.each{|i|f[i]=r(1)/win.size;pay[i]=b[i]*f[i]}
  elsif active.size==1
   i=active.first;f[i]=r('2/3');pay[i]=f[i]*reserve
  elsif scores[0]==scores[1]
   2.times{|i|f[i]=r('1/2');pay[i]=(r('2/3')*[reserve,scores[1-i]/w[i]].max+r('1/3')*reserve)/2}
  else
   i=scores[0]>scores[1] ? 0 : 1;j=1-i
   f[i]=r('2/3');f[j]=r('1/3')
   pay[i]=f[i]*[reserve,scores[j]/w[i]].max;pay[j]=f[j]*reserve
  end
 else;raise 'mechanism'
 end
 [f,pay]
end
def evaluate(c,p,a,b,trace=false)
 m=[a,b];f,pay=alloc(c['mechanism'],a,b)
 raise 'budget' if pay[0]>r(c['budget_i'])||pay[1]>r(c['budget_j'])||pay.any?{|x|x<0}||f.sum>1
 cost=m.map{|s|2+s[:d]+s[:h]+2*s[:x]+(s[:b]>0 ? r(c['admin']) : 0)}
 result=Array.new(2){Array.new(AG.size,r(0))}
 stock=[r(0),c['asym']=='1' ? r(4) : r(0)]
 hist=[];tr=c['trigger'];den={'enroll'=>1,'skill'=>r('7/8'),'start'=>r('27/64')}.fetch(tr)
 4.times do |t|
  demand=(t==0||p['demand']=='constant') ? r(24) : r(12)
  demand*=r('5/4') if c['expand']=='1'&&m.any?{|s|s[:b]>0}
  ref=stock.map{|s|[4,s].min};ref=ref.map{|x|x*demand/ref.sum} if ref.sum>demand
  gen=demand-ref.sum;sponsor=f.sum>0 ? gen/2 : 0
  pc=f.map{|x|sponsor*x};organic=gen-pc.sum;outside=organic/(1+a[:a]+b[:a]);endstock=[]
  m.each_with_index do |s,i|
   org=outside*s[:a];gpros=org*s[:c];ppros=pc[i]*[1,s[:c]*r(c['match'])].min;rpros=ref[i]*r('3/4')
   prospective=gpros+ppros+rpros;n=[s[:cf]+s[:ct],prospective].min
   scale=prospective==0 ? 0 : n/prospective;ga=gpros*scale;pa=ppros*scale;ra=rpros*scale
   nf=n*s[:cf]/(s[:cf]+s[:ct]);nt=n-nf;z=nf*s[:qf]+nt*s[:qt]
   of=nf*(r('1/8')+s[:qf]/2+3*s[:v]/8);ot=nt*(r('1/8')+s[:qt]/2+3*s[:v]/8)
   o=of+ot;start=o*(r('3/4')+s[:v]/8)
   ret=(of*(r('1/2')+s[:qf]/2)+ot*(r('1/2')+s[:qt]/2))*(r('3/4')+s[:v]/8)
   event={'enroll'=>n,'skill'=>z,'start'=>start}.fetch(tr)
   fee=event*D[t]/den;transfer=pay[i]*D[t];profit=fee-transfer-cost[i]*D[t]
   newstock=p['referral']=='quality' ? 2*z : 0
   es=r('3/4')*(stock[i]-ref[i])+newstock;endstock<<es
   vals=[n,z,z*D[t],fee,transfer,profit,pc[i],pa,ra,o,start,ret,nf/p['e'].to_i,nt/8]
   vals.each_with_index{|val,k|result[i][k]+=val}
   if trace
    hist<<[t+1,i+1,demand,gen,sponsor,organic,outside,stock[i],ref[i],f[i],pc[i],org,prospective,ga,pa,ra,n,nf,nt,z,o,start,ret,newstock,es,pay[i],cost[i],fee]
   end
  end
  stock=endstock
 end
 [result,hist]
end
def metric(a,b,z)
 u,v=z;nn,skill,pvz,fee,transfer,profit,pc,pa,ra,o,st,ret,fh,th=u.zip(v).map{|x,y|x+y}
 real=fee-transfer-profit;learner=2*pvz-fee;surplus=2*pvz-real
 rate=nn==0 ? 0 : skill/nn;share=nn==0 ? 0 : u[0]/nn;conc=nn==0 ? 0 : [share,1-share].max
 [(a[:x]+b[:x])/2,(a[:t]+b[:t])/2,(a[:v]+b[:v])/2,r(a[:d]+b[:d])/2,nn,skill,rate,fee,transfer,real,profit,learner,surplus,pc,pa,ra,o,st,ret,conc,u[0],u[1],u[5],share,fh,th]
end
pf=file('profiles',%w[cell i j]+%w[i j].flat_map{|s|PROFILE.map{|v|"#{s}_#{v}"}})
eq=file('equilibria',%w[cell i j payoff_i payoff_j]+MET)
co=file('contexts',%w[cell count]+MET.flat_map{|m|["#{m}_min","#{m}_max"]})
le=file('eq-ledger',%w[cell i j period player D generic sponsor organic outside stock referral fraction sponsored_contact organic_contact prospective organic_admitted sponsored_admitted referral_admitted N NF NT Z O A retained new_stock end_stock payment real_cost cohort_receipt_PV])
fc=file('fixed-bid',%w[cell player count profit_down profit_tie profit_up ownZ_down ownZ_tie ownZ_up marketZ_down marketZ_tie marketZ_up transfer_down transfer_tie transfer_up profit_up_marketZ_down profit_up_marketZ_nogain])
C.each_with_index do |c,ncell|
 id=c['cell'];p=P.fetch(c['physical'])
 aa=A.fetch([id,'1']).map{|a|service(c,p,a,0)};bb=A.fetch([id,'2']).map{|a|service(c,p,a,1)}
 sym=c['asym']=='0'&&c['budget_i']==c['budget_j']
 mat=Array.new(aa.size){Array.new(bb.size)}
 aa.each_with_index do |a,i|
  bb.each_with_index do |b,j|
   if sym&&j<i;mat[i][j]=mat[j][i].reverse
   else;mat[i][j]=evaluate(c,p,a,b)[0];end
   u,v=mat[i][j]
   put(pf,[id,a[:id],b[:id],*u.take(PROFILE.size),*v.take(PROFILE.size)])
  end
 end
 besti=bb.each_index.map{|j|aa.each_index.map{|i|mat[i][j][0][5]}.max}
 bestj=aa.each_index.map{|i|bb.each_index.map{|j|mat[i][j][1][5]}.max}
 vals=[]
 aa.each_with_index do |a,i|
  bb.each_with_index do |b,j|
   z=mat[i][j];next unless z[0][5]==besti[j]&&z[1][5]==bestj[i]
   met=metric(a,b,z);vals<<met;put(eq,[id,a[:id],b[:id],z[0][5],z[1][5],*met])
   _,history=evaluate(c,p,a,b,true);history.each{|l|put(le,[id,a[:id],b[:id],*l])}
  end
 end
 ranges=vals.empty? ? ['NA']*(2*MET.size) : vals.transpose.flat_map(&:minmax)
 put(co,[id,vals.size,*ranges])
 if c['bank']=='main'&&%w[flat weighted first gsp].include?(c['mechanism'])
  [aa,bb].each_with_index do |actions,k|
   other=k==0 ? bb : aa;abstain=actions.each_index.select{|i|actions[i][:b]==0}.to_h{|i|[actions[i][:service],i]}
   counts=Array.new(4){[0,0,0]};g1=g2=count=0
   actions.each_with_index do |a,i|
    next if a[:b]==0
    base=abstain.fetch(a[:service])
    other.each_index do |j|
     z0=k==0 ? mat[base][j] : mat[j][base];z1=k==0 ? mat[i][j] : mat[j][i]
     v0=[z0[k][5],z0[k][1],z0.sum{|v|v[1]},z0.sum{|v|v[4]}]
     v1=[z1[k][5],z1[k][1],z1.sum{|v|v[1]},z1.sum{|v|v[4]}]
     ds=v1.zip(v0).map{|x,y|x<=>y};ds.each_with_index{|sg,l|counts[l][sg+1]+=1};count+=1
     g1+=1 if ds[0]>0&&ds[2]<0;g2+=1 if ds[0]>0&&ds[2]<=0
    end
   end
   put(fc,[id,k+1,count,*counts.flatten,g1,g2])
  end
 end
 STDERR.puts "cell #{ncell+1}/#{C.size}" if (ncell+1)%32==0
end
[pf,eq,co,le,fc].each(&:close)
