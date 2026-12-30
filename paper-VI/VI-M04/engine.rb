require 'json'
require 'fileutils'
D=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')))
OUT=ARGV.fetch(0)
def rows(n)
 lines=File.readlines("#{OUT}/#{n}.tsv",chomp:true); h=lines.shift.split("\t"); lines.map{|l|h.zip(l.split("\t")).to_h}
end
def r(x); Rational(x); end
def fmt(x); x.is_a?(Rational)&&x.denominator==1 ? x.numerator.to_s : x.to_s; end
def put(f,x); f.puts x.map{|v|fmt(v)}.join("\t"); end
def file(n,h); f=File.open("#{OUT}/#{n}.tsv",'w');put(f,h);f;end
A=rows('actions')
P=rows('physical')
E=rows('economic').group_by{|a|a['physical']}
N=A.size
H=4
DELTA=r('9/10')
DIS=(0..6).map{|i|DELTA**i}
LAG={'enroll'=>0,'offer'=>1,'start'=>2,'retain'=>3,'skill'=>1}
REF={'enroll'=>1,'offer'=>r('9/16'),'start'=>r('27/64'),'retain'=>r('405/1024'),'skill'=>r('7/8')}
IDX={'enroll'=>9,'offer'=>11,'start'=>12,'retain'=>13,'skill'=>10}
# own-indexed row; opponent values are exactly the transposed own row.
def primitive(c,a)
 x,z=%w[x z].map{|k|r(a[k])}; e=c['e'].to_i; theta=r(c['founder_tech']);d=a['mode']=='solo' ? 0 : 1
 p=i=x/2;v=z*(1-x);h=a['mode']=='supervised' ? (1-x-v)/4 : 0
 l=1-x-v-h;t=l/2;u=g=l/4
 cf=4+e*t;ct=8*d
 qf=r('1/4')+theta*(t/2+3*u/4)+3*g/4+i*l
 qt0=r('1/4')+r(c['tech'])/2+r(c['ped'])/4
 qt=qt0+c['supervision_efficacy'].to_i*theta*h*(1-qt0)
 qm=(cf*qf+ct*qt)/(cf+ct);qs=c['disclosure']=='founder_proxy' ? qf : qm
 attraction=1+3*p+(c['eta'].to_i+4*i)*qs;conv=r('1/2')+p/4
 raise 'effort' unless p+i+v+h+t+u+g==1
 {x:x,z:z,d:d,p:p,i:i,v:v,h:h,t:t,u:u,g:g,cf:cf,ct:ct,qf:qf,qt:qt,qm:qm,qs:qs,a:attraction,c:conv,fh:r(4)/e+t}
end
PRIM_KEYS=%i[x z d p i v h t u g cf ct qf qt qm qs a c fh]
def pair(c,m,n)
 stock=[0,0]; result=[[],[]]
 H.times do |t|
  demand=(t==0||c['demand']=='constant') ? 24 : 12
  ref=stock.map{|s|[4,s].min};sum=ref.sum;ref=ref.map{|v|v*demand/sum} if sum>demand
  gen=demand-ref.sum;outside=gen/(1+m[:a]+n[:a])
  [m,n].each_with_index do |a,k|
   contact=outside*a[:a];gpros=a[:c]*contact;rpros=r('3/4')*ref[k];pros=gpros+rpros
   total=[a[:cf]+a[:ct],pros].min;rg=pros==0 ? 0 : total*gpros/pros;rr=total-rg
   nf=c['assignment']=='founder_first' ? [total,a[:cf]].min : total*a[:cf]/(a[:cf]+a[:ct]);nt=total-nf
   skill=nf*a[:qf]+nt*a[:qt]
   of=nf*(r('1/8')+a[:qf]/2+3*a[:v]/8);ot=nt*(r('1/8')+a[:qt]/2+3*a[:v]/8)
   o=of+ot;b=r('3/4')+a[:v]/8;start=o*b;retain=b*(of*(r('1/2')+a[:qf]/2)+ot*(r('1/2')+a[:qt]/2))
   newstock=c['referral']=='quality' ? 2*skill : 0
   nextstock=r('3/4')*(stock[k]-ref[k])+newstock
   result[k]<<[demand,gen,outside,stock[k],ref[k],contact,pros,rg,rr,total,skill,o,start,retain,nf,nt,newstock,nextstock]
   stock[k]=nextstock
  end
 end
 result
end
pfile=file('primitives',%w[physical action]+PRIM_KEYS)
ledger=file('ledger',%w[physical own rival period D generic outside stock referral contact prospective generic_admitted referral_admitted N Z O A retained NF NT new_stock end_stock])
profiles=file('profiles',%w[cell own rival payoff discounted_receipts receipts_in receipts_tail reserve ending_cash])
eqs=file('equilibria',%w[cell menu own rival payoff_i payoff_j placement delegation N Z skill_rate O A retained owner_used team_used reserve_max both8 both24])
MET=%w[placement delegation N Z skill_rate O A retained owner_used team_used profit reserve]
summary=file('contexts',%w[cell menu count funded8 funded24]+MET.flat_map{|m|["#{m}_min","#{m}_max"]})
fc=file('fixed-comparisons',%w[cell family comparisons]+%w[payoff N Z rate O A retained owner_used team_used reserve].flat_map{|m|["#{m}_down","#{m}_tie","#{m}_up"]}+%w[profit_up_rate_down profit_up_Z_down profit_up_rate_up profit_up_Z_up])
witness=file('fixed-witnesses',%w[cell family from to rival payoff_before payoff_after N_before N_after Z_before Z_after rate_before rate_after O_before O_after A_before A_after retain_before retain_after reserve_before reserve_after])
families={'delegate'=>[[0,1],[3,4],[6,7],[9,10],[12,13]],'supervise'=>[[1,2],[4,5],[7,8],[10,11]],'placement'=>[[0,3],[1,4],[2,5],[6,9],[7,10],[8,11]]}
P.each_with_index do |c,pc|
 cid=c['physical'];m=A.map{|a|primitive(c,a)}
 m.each_with_index{|a,j|put(pfile,[cid,j,*PRIM_KEYS.map{|k|a[k]}])}
 phy=Array.new(N){Array.new(N)}
 N.times do |i|
  (i...N).each do |j|
   u,v=pair(c,m[i],m[j]);phy[i][j]=u;phy[j][i]=v
   raise 'diagonal' if i==j&&u!=v
  end
 end
 sums=Array.new(N){Array.new(N)}
 N.times do |i|
  N.times do |j|
   seq=phy[i][j];seq.each_with_index{|l,t|put(ledger,[cid,i,j,t+1,*l])}
   sums[i][j]=(9..15).map{|k|seq.sum{|l|l[k]}}
  end
 end
 E[cid].each do |e|
  cell=e['cell'];w=e['wage'].to_i;ell=r(e['climate']);tr=e['trigger'];lag=LAG.fetch(tr);ix=IDX.fetch(tr)
  price=e['price_rule']=='matched' ? 1/(REF[tr]*DIS[lag]) : 1
  price*=ell if %w[offer start retain].include?(tr)
  mat=Array.new(N){Array.new(N)}
  N.times do |i|
   cashcost=2+w*m[i][:d]+m[i][:h];cost=cashcost+2*m[i][:x]
   N.times do |j|
    seq=phy[i][j];rec=seq.map{|l|price*l[ix]}
    pv=rec.each_with_index.sum{|v,t|v*DIS[t+lag]};payoff=pv-cost*DIS.take(H).sum
    inrec=rec.take(H-lag).sum;tail=rec.drop(H-lag).sum;bal=0;reserve=0
    H.times do |t|
     bal-=cashcost;reserve=[reserve,-bal].max
     bal+=rec[t-lag] if t>=lag
    end
    ending=bal+tail
    mat[i][j]=[payoff,pv,inrec,tail,reserve,ending]
    put(profiles,[cell,i,j,*mat[i][j]])
   end
  end
  D['menus'].each do |menu,ids|
   best=ids.to_h{|j|[j,ids.map{|i|mat[i][j][0]}.max]}
   result=[];f8=f24=0
   ids.product(ids).each do |i,j|
    pi=mat[i][j];pj=mat[j][i];next unless pi[0]==best[j]&&pj[0]==best[i]
    si=sums[i][j];sj=sums[j][i]
    n,z,o,aa,ret,nf,nt=si.zip(sj).map{|a,b|a+b}
    o*=ell;aa*=ell;ret*=ell
    v=(m[i][:v]+m[j][:v])/2;d=r(m[i][:d]+m[j][:d])/2
    rate=n==0 ? 0 : z/n;reserve=[pi[4],pj[4]].max;f8+=1 if reserve<=8;f24+=1 if reserve<=24
    vals=[v,d,n,z,rate,o,aa,ret,nf/c['e'].to_i,nt/8,pi[0]+pj[0],reserve]
    result<<vals
    put(eqs,[cell,menu,i,j,pi[0],pj[0],*vals.take(10),reserve,reserve<=8 ? 1 : 0,reserve<=24 ? 1 : 0])
   end
   ranges=MET.each_index.flat_map{|k|result.empty? ? ['NA','NA'] : result.map{|l|l[k]}.minmax}
   put(summary,[cell,menu,result.size,f8,f24,*ranges])
  end
  # all fixed-rival comparisons, count signs incl null; first counterexample of each tradeoff class.
  families.each do |fam,ps|
   counts=Array.new(10){[0,0,0]};cross=[0,0,0,0];seen={}
   ps.each do |i,k|
    N.times do |j|
     a,b=[i,k].map do |p|
      s=sums[p][j];n,z,o,aa,ret,nf,nt=s
      [mat[p][j][0],n,z,n==0 ? 0 : z/n,o*ell,aa*ell,ret*ell,nf/c['e'].to_i,nt/8,mat[p][j][4]]
     end
     ds=b.zip(a).map{|u,v|u<=>v};ds.each_with_index{|x,l|counts[l][x+1]+=1}
     flags=[ds[0]>0&&ds[3]<0,ds[0]>0&&ds[2]<0,ds[0]>0&&ds[3]>0,ds[0]>0&&ds[2]>0]
     flags.each_with_index{|x,l|cross[l]+=1 if x}
     # deterministic first witness for each sign pattern; no selective exclusion from counts.
     key=[ds[0],ds[2],ds[3]]
     unless seen[key]
      seen[key]=true
      vals=[0,1,2,3,4,5,6,9].flat_map{|l|[a[l],b[l]]}
      put(witness,[cell,fam,i,k,j,*vals])
     end
    end
   end
   put(fc,[cell,fam,ps.size*N,*counts.flatten,*cross])
  end
 end
 STDERR.puts("physical #{pc+1}/#{P.size}") if (pc+1)%16==0
end
[pfile,ledger,profiles,eqs,summary,fc,witness].each(&:close)
