# Independent replay: no import of primary evaluator; own row vs symmetric rival,
# market balance and discounted event certificates; exhaustive strict-deviation enumeration.
require 'json'
OUT=ARGV.fetch(0)
R=->(v){Rational(v)}
def table(name)
 f=File.open("#{OUT}/#{name}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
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
actions=table('actions');phys=table('physical');ec=table('economic').group_by{|a|a['physical']}
readers=%w[primitives ledger profiles equilibria contexts fixed-comparisons fixed-witnesses].to_h{|n|[n,Reader.new(n)]}
menus={'solo_noplace'=>[0,6,12],'solo'=>[0,3,6,9,12],'noplace'=>[0,1,2,6,7,8,12,13],'full'=>(0..13).to_a}
pairs={'delegate'=>[[0,1],[3,4],[6,7],[9,10],[12,13]],'supervise'=>[[1,2],[4,5],[7,8],[10,11]],'placement'=>[[0,3],[1,4],[2,5],[6,9],[7,10],[8,11]]}
bn={'enroll'=>[0,1],'offer'=>[1,R.call('9/16')],'start'=>[2,R.call('27/64')],'retain'=>[3,R.call('405/1024')],'skill'=>[1,R.call('7/8')]}
discount=R.call('9/10');df=(0..6).map{|t|discount**t};sumd=df[0,4].sum
phys.each_with_index do |c,count|
 pid=c['physical'];e=c['e'].to_i;k=R.call(c['founder_tech']);sigma=c['supervision_efficacy'].to_i
 a=actions.map do |b|
  x=R.call(b['x']);z=R.call(b['z']);v=z*(1-x);d=b['mode']=='solo' ? 0 : 1
  residual=(1-x)*(1-z);h=b['mode']=='supervised' ? residual/4 : 0;l=residual-h
  cap=4+e*l/2;tc=8*d;qf=(4+7*k*l+3*l+8*x*l)/16
  qt0=(1+2*R.call(c['tech'])+R.call(c['ped']))/4;qt=1-(1-qt0)*(1-sigma*k*h)
  qm=(cap*qf+tc*qt)/(cap+tc);sig=c['disclosure']=='mix_visible' ? qm : qf
  weight=1+3*x/2+(c['eta'].to_i+2*x)*sig;conv=(4+x)/8
  abort 'bad primitive domain' unless [qf,qt,qm,sig,conv].all?{|q|q>=0&&q<=1}&&[x,z,v,h,l].all?{|q|q>=0&&q<=1}&&x+v+h+l==1
  readers['primitives'].check([pid,b['action'],x,z,d,x/2,x/2,v,h,l/2,l/4,l/4,cap,tc,qf,qt,qm,sig,weight,conv,R.call(4)/e+l/2])
  {x:x,v:v,h:h,d:d,f:cap,t:tc,qf:qf,qt:qt,w:weight,c:conv}
 end
 ledger={};statistics={}
 14.times do |i|
  14.times do |j|
   stock=[R.call(0),R.call(0)];series=[]
   4.times do |t|
    demand=t==0||c['demand']=='constant' ? 24 : 12
    ref=stock.map{|s|s>4 ? 4 : s}
    abort 'out of preregistered range' if ref.sum>demand
    gen=demand-ref.sum;outside=gen/(1+a[i][:w]+a[j][:w]);nstock=[]
    [i,j].each_with_index do |act,k2|
     m=a[act];g=gen*m[:w]/(1+a[i][:w]+a[j][:w]);gp=g*m[:c];rp=ref[k2]*3/4;candidate=gp+rp
     cap=m[:f]+m[:t];scale=candidate>cap ? cap/candidate : 1;ga=gp*scale;ra=rp*scale;n=ga+ra
     nt=if c['assignment']=='founder_first';[n-m[:f],0].max;else;n*m[:t]/cap;end
     nf=n-nt;z=nf*m[:qf]+nt*m[:qt]
     # expand weighted event moments, rather than calculating group pipelines.
     o=(n*(1+3*m[:v])+4*z)/8;start=o*(6+m[:v])/8
     second=nf*m[:qf]**2+nt*m[:qt]**2
     weighted_o_q=((1+3*m[:v])*z+4*second)/8
     retained=(o+weighted_o_q)*(6+m[:v])/16
     add=c['referral']=='quality' ? 2*z : 0
     rest=(stock[k2]-ref[k2])*3/4+add
     abort 'mass/outcome bound' unless [n,z,o,start,retained,nf,nt,ga,ra,rest].all?{|v|v>=0}&&n<=cap&&z<=n&&retained<=start&&start<=o&&o<=n&&nf<=m[:f]&&nt<=m[:t]&&ga+ra==n
     if k2==0
      readers['ledger'].check([pid,i,j,t+1,demand,gen,outside,stock[0],ref[0],g,candidate,ga,ra,n,z,o,start,retained,nf,nt,add,rest])
      series<<[n,z,o,start,retained,nf,nt]
     end
     nstock<<rest
    end
    abort 'market conservation' unless ref.sum+outside*(1+a[i][:w]+a[j][:w])==demand
    stock=nstock
   end
   ledger[[i,j]]=series;statistics[[i,j]]=series.transpose.map(&:sum)
  end
 end
 ec.fetch(pid).each do |b|
  cell=b['cell'];tr=b['trigger'];lag,rate=bn.fetch(tr);ix=%w[enroll skill offer start retain].index(tr)
  ell=R.call(b['climate']);fee=b['price_rule']=='matched' ? 1/(rate*discount**lag) : 1
  scale=%w[offer start retain].include?(tr) ? ell : 1
  pay={};cash={}
  14.times do |i|
   base=2+b['wage'].to_i*a[i][:d]+a[i][:h]
   14.times do |j|
    masses=ledger[[i,j]].map{|l|l[ix]}
    nominal=fee*scale;discounted=nominal*discount**lag*masses.zip(df).sum{|m,d|m*d}
    u=discounted-(base+2*a[i][:x])*sumd
    # Reserve needed BEFORE receipt on each payment day; lag shifts cohort mapping.
    deficit=(1..4).map{|period|period*base-nominal*masses.take([period-1-lag,0].max).sum}.max
    inrec=nominal*masses.take(4-lag).sum;tail=nominal*masses.drop(4-lag).sum
    endcash=nominal*masses.sum-4*base
    readers['profiles'].check([cell,i,j,u,discounted,inrec,tail,deficit,endcash]);pay[[i,j]]=u;cash[[i,j]]=deficit
   end
  end
  menus.each do |menu,ids|
   values=[];n8=n24=0
   ids.product(ids).each do |i,j|
    next if ids.any?{|k2|pay[[k2,j]]>pay[[i,j]]||pay[[k2,i]]>pay[[j,i]]}
    n,z,o,st,re,nf,nt=statistics[[i,j]].zip(statistics[[j,i]]).map{|v,w|v+w}
    o*=ell;st*=ell;re*=ell;rate=z/n;v=(a[i][:v]+a[j][:v])/2;d=R.call(a[i][:d]+a[j][:d])/2
    pr=pay[[i,j]]+pay[[j,i]];fund=[cash[[i,j]],cash[[j,i]]].max
    vals=[v,d,n,z,rate,o,st,re,nf/e,nt/8,pr,fund];values<<vals
    f8=fund<=8 ? 1 : 0;f24=fund<=24 ? 1 : 0;n8+=f8;n24+=f24
    readers['equilibria'].check([cell,menu,i,j,pay[[i,j]],pay[[j,i]],*vals[0,10],fund,f8,f24])
   end
   mm=values.empty? ? ['NA']*24 : values.transpose.flat_map(&:minmax)
   readers['contexts'].check([cell,menu,values.size,n8,n24,*mm])
  end
  pairs.each do |family,list|
   signs=[];cross=[0,0,0,0];seen={}
   list.each do |i,k2|
    14.times do |j|
     vals=[i,k2].map do |k3|
      n,z,o,st,re,nf,nt=statistics[[k3,j]]
      [pay[[k3,j]],n,z,z/n,o*ell,st*ell,re*ell,nf/e,nt/8,cash[[k3,j]]]
     end
     b0,b1=vals;sg=b0.zip(b1).map{|s,t|t<=>s};signs<<sg
     cross[0]+=1 if sg[0]==1&&sg[3]==-1;cross[1]+=1 if sg[0]==1&&sg[2]==-1
     cross[2]+=1 if sg[0]==1&&sg[3]==1;cross[3]+=1 if sg[0]==1&&sg[2]==1
     key=sg.values_at(0,2,3)
     if !seen[key]
      seen[key]=true
      vals=[0,1,2,3,4,5,6,9].flat_map{|k3|[b0[k3],b1[k3]]}
      readers['fixed-witnesses'].check([cell,family,i,k2,j,*vals])
     end
    end
   end
   cf=signs.transpose.flat_map{|vs|[-1,0,1].map{|s|vs.count(s)}}
   readers['fixed-comparisons'].check([cell,family,list.size*14,*cf,*cross])
  end
 end
 STDERR.puts "audit physical #{count+1}/#{phys.size}" if (count+1)%16==0
end
readers.each{|n,f|f.close;puts "AUDIT_PASS #{n} #{f.n}"}
