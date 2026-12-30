# Independent arbitrary-precision implementation. Expanded effort polynomial,
# market allocation through outside share, independent state equations and deviation tests.
require 'json'
def enc(a);a.nil? ? '-' : a.is_a?(Rational)&&a.denominator==1 ? a.numerator.to_s : a.to_s;end
def mismatch(label,e,a);warn "MISMATCH #{label}: expected=#{e.inspect[0,500]} actual=#{a.inspect[0,500]}";exit 1;end
class Reader
 attr_reader :h
 def initialize(p);@p=p;@f=File.open(p);@h=@f.gets.chomp.split("\t");end
 def row;l=@f.gets;l&&l.chomp.split("\t",-1);end
 def check(label,v);e=v.flatten.map{|a|enc(a)};a=row;mismatch("#{@p} #{label}",e,a) unless e==a;end
 def eof;mismatch(@p,'EOF','rows remain') unless @f.eof?;end
end
def r(v);Rational(v);end
def mm(x);x.empty? ? %w[NA NA] : x.minmax;end
class Independent
 def initialize(c)
  @rho=r(c['rho']);@eta=r(c['eta']);@eff=r(c['e']);@qnov=r(c['novelty']);@retain=r(c['carry']);@b=r(c['negative']);@buy=r(c['paid'])
  @rate={'off'=>[0,0],'volume'=>[1,1],'quality'=>[2,0],'ready_gain'=>[2,1]}.fetch(c['tech']);@inc=r(c['p_ready_increment']);@fixed=c['regime']=='fixed';@shrink=c['demand']=='shrink';@seed=c['seed']=='j4' ? r(4) : r(0);@finite=c['reach']!='open'
 end
 def effort(x)
  q=r('7/8')+( @rho-r('5/8'))*x-@rho*x*x
  a0=1+3*(1-@rho)*x+@eta*q+4*@rho*x*q
  [x-@rho*x,@rho*x,(1-x)/2,(1-x)/4,(1-x)/4,q,a0,@buy*x,a0+@buy*x,(2+(1-@rho)*x)/4,4+@eff/2-@eff*x/2,2+2*x,@buy*x/2,@rate[0]+(x==0 ? @inc : 0),@rate[1]]
 end
 def initial;[[r(0),r(0),@finite ? r(12) : nil],[@seed,r(0),@finite ? r(12)-@seed : nil]];end
 def period(t,a,st)
  d=@shrink&&t>1 ? r(12) : r(24)
  blocked=st.map{|s,b,f|s>b ? b : s};available=2.times.map{|i|st[i][0]-blocked[i]}
  requests=available.map{|v|v>4 ? r(4) : v}
  total=requests.sum
  ref=requests.map{|z|@fixed&&total>d ? (d/total)*z : z}
  generic=@fixed ? d-ref.sum : d
  leak=generic/(1+a[0][8]+a[1][8])
  results=[];nextstate=[];checks=0
  2.times do |i|
   v=a[i];s,b,f=st[i];cancel=blocked[i];ref_i=ref[i]
   free=leak*v[6];paid=leak*v[7];gpre=free*v[9]+paid*v[9];rpre=3*ref_i/4
   totalpre=gpre+rpre
   factor=totalpre>v[10] ? v[10]/totalpre : r(1)
   nfree=free*v[9]*factor;npaid=paid*v[9]*factor;nref=rpre*factor
   n=nfree+npaid+nref;z=n*v[5];profit=n-v[11]-v[12]
   gross=n*(v[14]+(v[13]-v[14])*v[5]);novel=gross*@qnov
   added=f&&f<novel ? f : novel;neg=(n-z)*@b
   rem=s-cancel-ref_i;bad=b-cancel
   es=rem-rem*@retain;eb=bad-bad*@retain
   sn=s-cancel-ref_i-es+added;bn=b-cancel-eb+neg;fn=f ? f-added : nil
   vals=[s,b,f,cancel,requests[i],ref_i,free,paid,gpre,rpre,totalpre,nfree,npaid,nref,n,z,profit,gross,novel,added,neg,es,eb,sn,bn,fn]
   mismatch('state/domain','nonnegative',vals) unless [s,b,cancel,requests[i],ref_i,free,paid,gpre,rpre,totalpre,nfree,npaid,nref,n,z,gross,novel,added,neg,es,eb,sn,bn].all?{|q|q>=0}
   mismatch('request bounds','valid',vals) unless cancel<=s&&cancel<=b&&requests[i]<=4&&requests[i]<=s-cancel&&ref_i<=requests[i]
   mismatch('admissions','valid',vals) unless gpre<=free+paid&&rpre<=ref_i&&n<=v[10]&&n<=totalpre&&nfree<=free*v[9]&&npaid<=paid*v[9]&&nref<=rpre&&z<=n
   mismatch('stock flows','valid',vals) unless s+added==cancel+ref_i+es+sn&&b+neg==cancel+eb+bn&&added<=novel&&novel<=gross&&(!f||fn>=0&&fn<=f&&fn+added==f)
   checks+=44
   results<<vals;nextstate<<[sn,bn,fn]
  end
  mismatch('market conservation',generic,leak+results.sum{|v|v[6]+v[7]}) unless leak+results.sum{|v|v[6]+v[7]}==generic
  mismatch('unique prospects',d,generic+ref.sum) if @fixed&&generic+ref.sum!=d
  mismatch('additional demand',d,generic) if !@fixed&&generic!=d
  checks+=3
  [d,generic,leak,generic+ref.sum,results,nextstate,checks]
 end
end
roster,dir,scope=ARGV
design=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')));keys=design['main_axes'].keys;axes=keys.map{|k|design['main_axes'][k]}
lens=axes.map(&:size)
expected=[];base=[]
1024.times do |ord|
 rem=ord;indices=lens.reverse.map{|n|z=rem%n;rem/=n;z}.reverse
 v=indices.each_with_index.map{|z,i|axes[i][z].to_s}
 id=format('%04d',ord+1);base<<[id,v];expected<<[id,'main','-']+v+%w[1 3/4 0 0]
end
base.each do |id,v|
 h=keys.zip(v).to_h
 next unless h['reach']=='open'&&h['seed']=='zero'
 {'novelty'=>%w[1/2 3/4 0 0],'carry'=>%w[1 0 0 0],'paid'=>%w[1 3/4 2 0]}.each{|k,a|expected<<[format('%04d',expected.size+1),k,id]+v+a}
end
base.each do |id,v|
 h=keys.zip(v).to_h
 expected<<[format('%04d',expected.size+1),'isolated',id]+v+%w[1 3/4 0 1] if h['tech']=='volume'&&h['negative']=='0'&&h['reach']=='open'&&h['seed']=='zero'
end
rr=Reader.new(roster)
fs=%w[primitives ledger profiles best-responses equilibria contexts catchup].to_h{|n|[n,Reader.new(File.join(dir,n+'.tsv'))]}
nc=np=nt=checks=0;xs=(0..4).map{|i|r(i)/4}
while (line=rr.row)
 id=line[0];idx=id.to_i-1
 mismatch('roster',expected[idx],line) unless idx>=0&&idx<1824&&expected[idx]==line&&(scope=='subset'||idx==nc)
 c=rr.h.zip(line).to_h;g=Independent.new(c);ps=xs.map{|x|g.effort(x)}
 ps.each_with_index do |p,i|
  mismatch('resource domain','valid',p) unless p.take(5).sum==1&&p.take(5).all?{|v|v>=0}&&p[5].between?(0,1)&&p[9].between?(0,1)&&p[8]>0&&p[10]>=0
  fs['primitives'].check(id,[id,i,p]);checks+=9
 end
 mats={1=>{},4=>{},8=>{}}
 (0..4).to_a.product((0..4).to_a).each do |i,j|
  ss=g.initial;cum=Array.new(2){Array.new(7,r(0))};hist=[]
  1.upto(8) do |t|
   d,gen,leak,uniq,rows,ss,cnt=g.period(t,[ps[i],ps[j]],ss);checks+=cnt
   fs['ledger'].check("#{id}/#{i}/#{j}/#{t}",[id,i,j,t,d,gen,leak,uniq,rows]);nt+=1
   hist<<rows if [i,j]==[0,4]||[i,j]==[4,0]
   rows.each_with_index do |v,z|
    cum[z][0]+=v[16]*r('9/10')**(t-1)
    [14,15,13,12,17,19].each_with_index{|ix,k|cum[z][k+1]+=v[ix]}
   end
   if mats.key?(t)
    a=cum.map(&:dup);mats[t][[i,j]]=a
    fs['profiles'].check("#{id}/#{i}/#{j}/#{t}",[id,t,i,j,a.transpose])
   end
  end
  np+=1
  unless hist.empty?
   pidx=i==0 ? 0 : 1;midx=1-pidx
   a=hist.map{|v|v[pidx][14]};b=hist.map{|v|v[midx][14]}
   cr=(2..8).find{|t|a[t-1]>b[t-1]}||0
   p0,p1=[ps[0],ps[4]]
   rr0=p0[5]*p0[13]+(1-p0[5])*p0[14];rr1=p1[5]*p1[13]+(1-p1[5])*p1[14]
   less=hist.count{|v|rr0>rr1&&v[pidx][17]<v[midx][17]}
   fs['catchup'].check(id,[id,i==0 ? 'PM' : 'MP',a.first,b.first,cr,a.last,b.last,a.last(3).zip(b.last(3)).all?{|u,v|u>v} ? 1 : 0,cum[pidx][0],cum[midx][0],cum[pidx][1],cum[midx][1],less,cum[pidx][5],cum[midx][5],cum[pidx][6],cum[midx][6]])
  end
 end
 mats.each do |h,m|
  {0=>[0,4],4=>(0..4).to_a}.each do |menu,acts|
   dev=->(player,own,rival){player==0 ? m.fetch([own,rival])[0][0] : m.fetch([rival,own])[1][0]}
   2.times do |player|
    acts.each do |y|
     tie=acts.reject{|x|acts.any?{|z|dev.call(player,z,y)>dev.call(player,x,y)}}
     best=dev.call(player,tie.first,y);p0=dev.call(player,0,y);p4=dev.call(player,4,y);ep=[p0,p4].max
     fs['best-responses'].check("#{id}/#{h}/#{menu}",[id,h,menu,player==0 ? 'i':'j',y,tie.join(','),best,ep,best-ep,p0-p4])
    end
   end
   eq=acts.product(acts).select{|x,y|acts.none?{|z|dev.call(0,z,y)>dev.call(0,x,y)||dev.call(1,z,x)>dev.call(1,y,x)}}
   qa=[];xa=[];pa=[];den=(0...h).sum{|t|r('9/10')**t}
   eq.each do |x,y|
    a,b=m[[x,y]];n=a[1]+b[1];z=a[2]+b[2]
    xa<<r(x+y)/8;qa<<z/h;pa<<(a[0]+b[0])/den
    fs['equilibria'].check(id,[id,h,menu,x,y,a[0],b[0],n,z,n>0 ? z/n : 'NA'])
   end
   ds=[0,1].flat_map{|p|[0,4].map{|y|dev.call(p,0,y)-dev.call(p,4,y)}}
   fs['contexts'].check(id,[id,h,menu,eq.length,eq.count{|x,y|x>0&&x<4&&y>0&&y<4},mm(xa),mm(qa),mm(pa),ds])
  end
 end
 nc+=1
end
fs.values.each(&:eof)
mismatch('cardinality',1824,nc) unless scope=='subset'||nc==1824
puts "ORACLE_PASS contexts=#{nc} profiles=#{np} period_rows=#{nt} explicit_checks=#{checks} exact stock/channel/prefix/deviation/equilibrium/catchup correspondence"
