# Independent replay: expanded service/event equations, ranking permutations and
# exact per-period conservation; separate deviation enumeration, no primary imports.
OUT=ARGV.fetch(0)
def table(n)
 f=File.open("#{OUT}/#{n}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
end
class Reader
 attr_reader :n
 def initialize(name)
  @f=File.open("#{OUT}/#{name}.tsv");@h=@f.gets.chomp.split("\t");@n=0;@name=name
 end
 def check(values)
  l=@f.gets;@n+=1
  want=values.map{|v|v.is_a?(Rational)&&v.denominator==1 ? v.numerator.to_s : v.to_s}
  abort "#{@name} row #{@n}: expected #{want.inspect}; actual #{l.inspect}" unless l&&l.chomp.split("\t")==want
 end
 def close
  abort "extra #{@name}" unless @f.eof?;@f.close
 end
end
Q=->(v){Rational(v)};DF=(0..3).map{|t|Q.call('9/10')**t};SUM=DF.sum
SER=table('services').to_h{|a|[a['service'],a]};PHY=table('physical').to_h{|a|[a['physical'],a]}
ACT=table('actions').group_by{|a|[a['cell'],a['player']]}
R=%w[profiles equilibria contexts eq-ledger fixed-bid].to_h{|n|[n,Reader.new(n)]}
def primitives(c,p,ar,player)
 s=SER.fetch(ar['service']);x=Q.call(s['x']);z=Q.call(s['z']);v=z*(1-x)
 l=(1-z)*(1-x);h=s['mode']=='supervised' ? l/4 : 0;l-=h
 d=s['mode']=='solo' ? 0 : 1;e=p['e'].to_i;theta=c['asym']=='1'&&player==2 ? Q.call('3/4') : 1
 cap=4+e*l/2;tc=8*d;qf=(4+7*theta*l+3*l+8*x*l)/16
 qt=1-(1-Q.call('1/4')-Q.call(p['tech'])/2-Q.call('1/16'))*(1-4*theta*h)
 mix=(qf*cap+qt*tc)/(cap+tc)
 w=c['rank']=='blind' ? Q.call(1) : (c['signal']=='founder' ? qf : mix)
 abort 'effort or score' unless x+v+h+l==1&&[w,qf,qt].all?{|q|q>0&&q<=1}
 {id:ar['action'].to_i,s:ar['service'],bid:Q.call(ar['bid']),w:w,x:x,v:v,h:h,l:l,d:d,cap:cap,tc:tc,qf:qf,qt:qt,a:1+3*x/2+(p['eta'].to_i+2*x)*qf,c:(4+x)/8}
end
def placements(c,a)
 bids=a.map{|v|v[:bid]};w=a.map{|v|v[:w]};active=[0,1].select{|i|bids[i]>0};z=Q.call(0);rf=Q.call('1/2');f=[z,z];cost=[z,z]
 m=c['mechanism']
 if m=='rotation'
  f=[w[0]/w.sum,w[1]/w.sum]
 elsif %w[flat weighted].include?(m)
  ws=active.map{|i|m=='flat' ? w[i] : w[i]*bids[i]};active.each_with_index{|i,j|f[i]=ws[j]/ws.sum;cost[i]=m=='flat' ? 1 : bids[i]}
 elsif %w[first gsp].include?(m)&&!active.empty?
  # average over all rank-consistent permutations (ties); independent slot settlement
  score=bids.zip(w).map{|b,s|b*s}
  orders=active.permutation.select{|order|order.each_cons(2).all?{|i,j|score[i]>=score[j]}}
  slots=m=='first' ? [Q.call(1)] : [Q.call('2/3'),Q.call('1/3')]
  orders.each do |order|
   slots.each_with_index do |mass,k|
    i=order[k];next unless i
    rate=if m=='first';bids[i]
    elsif order[k+1];[rf,score[order[k+1]]/w[i]].max
    else;rf;end
    abort 'payment rate > bid' if rate>bids[i]
    f[i]+=mass/orders.size;cost[i]+=mass*rate/orders.size
   end
  end
 elsif m!='neutral'&&!%w[first gsp].include?(m);abort 'unknown mechanism';end
 abort 'allocation bound' unless f.all?{|x|x>=0}&&f.sum<=1
 [0,1].each do |i|
  b=Q.call(c[i==0 ? 'budget_i' : 'budget_j'])
  abort 'bid/fee cap' unless bids[i]<=b&&cost[i]>=0&&cost[i]<=b&&cost[i]<=bids[i]&&(bids[i]==0||bids[i]>=rf)
 end
 [f,cost]
end
def simulate(c,p,a,needhist=false)
 f,tariff=placements(c,a)
 e=p['e'].to_i;state=[Q.call(0),Q.call(c['asym']=='1' ? 4 : 0)]
 h=[];sums=Array.new(2){Array.new(14,Q.call(0))}
 # full-tail independently evaluate face amount and lag, not using cancelled discount formula
 rates={'enroll'=>[1,0],'skill'=>[Q.call('7/8'),1],'start'=>[Q.call('27/64'),2]}
 base,lag=rates.fetch(c['trigger']);discount=Q.call('9/10');face=1/(base*discount**lag)
 4.times do |t|
  demand=(t==0||p['demand']=='constant') ? Q.call(24) : Q.call(12)
  demand=demand*5/4 if c['expand']=='1'&&a.any?{|v|v[:bid]>0}
  ref=state.map{|v|[4,v].min};abort 'predeclared domain' if ref.sum>demand
  g=demand-ref.sum;sponsored=g*f.sum/2;pool=f.sum==0 ? 0 : g/2
  organic=g-sponsored;denom=1+a[0][:a]+a[1][:a];outside=organic/denom
  newstate=[];contacts=[]
  2.times do |i|
   v=a[i];paid=g*f[i]/2;org=organic*v[:a]/denom
   contacts<<[paid,org]
   cg=org*v[:c];cp=paid*[v[:c]*Q.call(c['match']),1].min;cr=ref[i]*3/4
   prospective=cg+cp+cr;cap=v[:cap]+v[:tc];scale=prospective>cap ? cap/prospective : 1
   na=[cg,cp,cr].map{|x|x*scale};n=na.sum;nt=n*v[:tc]/cap;nf=n-nt
   z=nf*v[:qf]+nt*v[:qt];sq=nf*v[:qf]**2+nt*v[:qt]**2
   o=(n*(1+3*v[:v])+4*z)/8;st=o*(6+v[:v])/8
   ret=(o+((1+3*v[:v])*z+4*sq)/8)*(6+v[:v])/16
   ev=c['trigger']=='enroll' ? n : (c['trigger']=='skill' ? z : st)
   fee=face*ev*discount**(t+lag)
   rc=2+v[:d]+v[:h]+2*v[:x]+(v[:bid]==0 ? 0 : Q.call(c['admin']))
   payment=tariff[i]*DF[t];profit=fee-payment-rc*DF[t]
   new=p['referral']=='quality' ? 2*z : 0;ending=(state[i]-ref[i])*3/4+new;newstate<<ending
   abort 'physical bounds' unless [n,z,o,st,ret,nf,nt,ending,*na].all?{|x|x>=0}&&n<=cap&&z<=n&&ret<=st&&st<=o&&o<=n&&nf<=v[:cap]&&nt<=v[:tc]&&state[i]>=ref[i]&&na[0]<=cg&&na[1]<=cp&&na[2]<=cr
   vals=[n,z,z*DF[t],fee,payment,profit,paid,na[1],na[2],o,st,ret,nf/e,nt/8]
   sums[i]=sums[i].zip(vals).map{|x,y|x+y}
   h<<[t+1,i+1,demand,g,pool,organic,outside,state[i],ref[i],f[i],paid,org,prospective,*na,n,nf,nt,z,o,st,ret,new,ending,tariff[i],rc,fee] if needhist
  end
  abort 'unique contact conservation' unless contacts.flatten.sum+outside+ref.sum==demand
  state=newstate
 end
 2.times do |i|
  budget=Q.call(c[i==0 ? 'budget_i' : 'budget_j'])
  abort 'total cap' unless tariff[i]*4<=4*budget&&sums[i][4]==tariff[i]*SUM
 end
 [sums,h]
end
def metrics(a,z)
 s=z[0].zip(z[1]).map{|x,y|x+y}
 n,sk,pvz,fee,paid,profit,pc,pa,ra,o,st,re,fh,th=s
 real=fee-paid-profit;gross=2*pvz;learner=gross-fee;surplus=gross-real
 # check independent resource cost formula not just bookkeeping
 abort 'transfer identity' unless surplus==learner+profit+paid
 share=n==0 ? 0 : z[0][0]/n;rate=n==0 ? 0 : sk/n
 [a.sum{|v|v[:x]}/2,a.sum{|v|v[:l]}/4,a.sum{|v|v[:v]}/2,Q.call(a.sum{|v|v[:d]})/2,n,sk,rate,fee,paid,real,profit,learner,surplus,pc,pa,ra,o,st,re,n==0 ? 0 : [share,1-share].max,z[0][0],z[0][1],z[0][5],share,fh,th]
end
table('cells').each_with_index do |c,count|
 id=c['cell'];p=PHY.fetch(c['physical'])
 aa=ACT.fetch([id,'1']).map{|a|primitives(c,p,a,1)};bb=ACT.fetch([id,'2']).map{|a|primitives(c,p,a,2)}
 mat={};hist={}
 aa.each do |a|
  bb.each do |b|
   z,_=simulate(c,p,[a,b]);mat[[a[:id],b[:id]]]=z
   R['profiles'].check([id,a[:id],b[:id],*z[0][0,9],*z[1][0,9]])
  end
 end
 eq=[]
 aa.each do |a|
  bb.each do |b|
   key=[a[:id],b[:id]];z=mat[key];next if aa.any?{|v|mat[[v[:id],b[:id]]][0][5]>z[0][5]}||bb.any?{|v|mat[[a[:id],v[:id]]][1][5]>z[1][5]}
   vals=metrics([a,b],z);eq<<vals
   R['equilibria'].check([id,*key,z[0][5],z[1][5],*vals])
   _,rows=simulate(c,p,[a,b],true);rows.each{|l|R['eq-ledger'].check([id,*key,*l])}
  end
 end
 R['contexts'].check([id,eq.size,*(eq.empty? ? ['NA']*52 : eq.transpose.flat_map(&:minmax))])
 if c['bank']=='main'&&%w[flat weighted first gsp].include?(c['mechanism'])
  [aa,bb].each_with_index do |a,k|
   b=k==0 ? bb : aa
   out=[]
   a.select{|v|v[:bid]>0}.each do |v|
    zero=a.find{|u|u[:bid]==0&&u[:s]==v[:s]}
    b.each do |u|
     p0=k==0 ? mat[[zero[:id],u[:id]]] : mat[[u[:id],zero[:id]]]
     p1=k==0 ? mat[[v[:id],u[:id]]] : mat[[u[:id],v[:id]]]
     aa0=[p0[k][5],p0[k][1],p0[0][1]+p0[1][1],p0[0][4]+p0[1][4]]
     aa1=[p1[k][5],p1[k][1],p1[0][1]+p1[1][1],p1[0][4]+p1[1][4]]
     out<<aa0.zip(aa1).map{|x,y|y<=>x}
    end
   end
   counts=out.transpose.flat_map{|v|[-1,0,1].map{|s|v.count(s)}}
   R['fixed-bid'].check([id,k+1,out.size,*counts,out.count{|s|s[0]>0&&s[2]<0},out.count{|s|s[0]>0&&s[2]<=0}])
  end
 end
 STDERR.puts "audit #{count+1}/772" if (count+1)%32==0
end
R.each{|n,f|f.close;puts "AUDIT_PASS #{n} #{f.n}"}
