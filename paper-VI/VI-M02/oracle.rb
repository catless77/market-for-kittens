# Independent exact checker: polynomial expansion, explicit deviation sets,
# complete-row byte comparison, interval-cover proof from first principles.
require 'json'
def enc(v);v.is_a?(Rational) && v.denominator==1 ? v.numerator.to_s : v.to_s;end
def fail_at(label,exp,got)
 warn "MISMATCH #{label}: expected=#{exp.inspect[0,500]} actual=#{got.inspect[0,500]}";exit 1
end
class Reader
 attr_reader :h
 def initialize(path);@path=path;@f=File.open(path);@h=@f.gets.chomp.split("\t");end
 def row
  l=@f.gets;l && l.chomp.split("\t",-1)
 end
 def check(label,v)
  a=v.flatten.map{|x|enc(x)};b=row
  fail_at("#{@path} #{label}",a,b) unless a==b
 end
 def eof;fail_at(@path,'EOF','extra row') unless @f.eof?;end
end
def rat(s);Rational(s);end
def ex(v);v.empty? ? %w[NA NA] : v.minmax;end
class Polynomial
 attr_reader :D
 def initialize(row)
  @r,@b,@l,@eta,@D,@eff,@cost=row[1..7].map{|v|rat(v)}
  @t=row[8]=='delivery' ? rat('1/2') : rat('1/4')
  @u=row[8]=='delivery' ? rat('1/4') : rat('1/2')
  @g=rat('1/4')
  h=@t/2+3*(@u+@g)/4
  @qcoeff=[rat('1/4')+h,@r*@l-h,-@r*@l]
 end
 def q(x);(@qcoeff[2]*x+@qcoeff[1])*x+@qcoeff[0];end
 def a(x);1+3*(1-@r)*x+@eta*q(x)+@b*@r*x*q(x);end
 def c(x);(2+(1-@r)*x)/4;end
 def cap(x);4+@eff*@t-@eff*@t*x;end
 def k(x);2+@cost*x;end
 def row(x);[(1-@r)*x,@r*x,@t-@t*x,@u-@u*x,@g-@g*x,q(x),a(x),c(x),cap(x),k(x)];end
 def result(x,y)
  all=@D/(1+a(x)+a(y));contacts=all*a(x)
  pre=contacts*c(x);n=pre>cap(x) ? cap(x) : pre
  [contacts,pre,n,n*q(x),n-k(x)]
 end
 def bound(l,r,y)
  qa=q(l);qb=q(r);qhi=qa>qb ? qa : qb
  if @qcoeff[2]<0
   v=-@qcoeff[1]/(2*@qcoeff[2])
   # endpoint inclusive is equivalent, but no interpolation assumptions.
   if v>=l && v<=r
    vval=@qcoeff[0]-@qcoeff[1]**2/(4*@qcoeff[2])
    qhi=vval if vval>qhi
   end
  end
  best_a=1+3*(1-@r)*r+@eta*qhi+@b*@r*r*qhi
  # equivalent transform to avoid product/division ordering dependency
  pre=@D*c(r)/(1+(1+a(y))/best_a)
  (pre>cap(l) ? cap(l) : pre)-k(l)
 end
end
roster,dir,scope=ARGV
d=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')))
r=Reader.new(roster)
keys=d['axis_order'];axes=keys.map{|k|d['axes'][k]}
lengths=axes.map(&:length)
names=%w[primitives profiles best-responses equilibria contexts continuous regrets]
f=names.to_h{|n|[n,Reader.new(File.join(dir,n+'.tsv'))]}
count=profiles=parts=targets=checks=0
while (row=r.row)
 id=row[0];ordinal=id.to_i-1
 fail_at('roster-id',format('%04d',ordinal+1),id) unless ordinal>=0&&ordinal<576&&id==format('%04d',ordinal+1)
 rem=ordinal; coord=lengths.reverse.map{|n|v=rem%n;rem/=n;v}.reverse
 expected=coord.each_with_index.map{|v,k|axes[k][v].to_s}
 fail_at('roster-axes',expected,row.drop(1)) unless row.drop(1)==expected
 fail_at('roster order',count,ordinal) unless scope=='subset'||ordinal==count
 model=Polynomial.new(row);x=(0..32).map{|v|rat(v)/32};v=x.map{|s|model.row(s)}
 v.each_with_index do |t,i|
  fail_at('budget/profile domain','valid',t) unless t.take(5).sum==1&&t.take(5).all?{|q|q>=0}&&t[5]>=0&&t[5]<=1&&t[6]>0&&t[7]>=0&&t[7]<=1&&t[8]>=0
  f['primitives'].check(id,[id,i,t]);checks+=9
 end
 m=Array.new(33){Array.new(33)}
 x.each_with_index do |a,i|
  x.each_with_index do |b,j|
   o=model.result(a,b);m[i][j]=o
   f['profiles'].check("#{id}/#{i}/#{j}",[id,i,j,o]);profiles+=1
   outside=model.D/(1+v[i][6]+v[j][6])
   other=outside*v[j][6]
   fail_at('market conservation',model.D,outside+o[0]+other) unless outside+o[0]+other==model.D
   fail_at('conversion/admission/conservation','valid',o) unless o[0]>=0&&o[0]<=model.D&&o[1]<=o[0]&&o[2]>=0&&o[2]<=o[1]&&o[2]<=v[i][8]&&o[3]>=0&&o[3]<=o[2]&&o[4]+v[i][9]==o[2]
   checks+=10
  end
 end
 fine=nil;bestmap=nil
 {0=>[0,32],16=>(0..32).step(2).to_a,32=>(0..32).to_a}.each do |mesh,actions|
  best={}
  actions.each do |j|
   candidates=actions.reject{|i|actions.any?{|z|m[z][j][4]>m[i][j][4]}}
   payoff=m[candidates.first][j][4];ep=[m[0][j][4],m[32][j][4]].max
   best[j]=[candidates,payoff,payoff-ep]
   f['best-responses'].check("#{id}/#{mesh}/#{j}",[id,mesh,j,candidates.join(','),payoff,ep,payoff-ep,m[0][j][4]-m[32][j][4]])
  end
  eq=actions.product(actions).select{|i,j|best[j][0].include?(i)&&best[i][0].include?(j)}
  qq=[];aa=[];pp=[]
  eq.each do |i,j|
   z=m[i][j][3]+m[j][i][3];n=m[i][j][2]+m[j][i][2]
   qq<<z;aa<<rat(i+j)/64;pp<<m[i][j][4]+m[j][i][4]
   f['equilibria'].check("#{id}/#{mesh}",[id,mesh,i,j,m[i][j][4],m[j][i][4],n,z,n==0 ? 'NA' : z/n])
  end
  f['contexts'].check("#{id}/#{mesh}",[id,mesh,eq.length,eq.count{|i,j|i.between?(1,31)&&j.between?(1,31)},eq.count{|i,j|i.between?(1,31)||j.between?(1,31)},best.values.count{|a|a[2]>0},actions.size,ex(aa),ex(qq),ex(pp),m[0][0][4]-m[32][0][4],m[0][32][4]-m[32][32][4]])
  if mesh==32; fine=eq;bestmap=best;end
 end
 cert={}
 ([0,32]+fine.flatten).uniq.sort.each do |j|
  a=f['continuous'].row
  fail_at('certificate id',[id,j],a) unless a&&a[0]==id&&a[1]==j.to_s&&a.length==7
  bx,lo,hi=a[2..4].map{|v|rat(v)};flag=a[5];expected_lo=model.result(bx,x[j])[4]
  fail_at('certificate lower',[expected_lo,bestmap[j][1]],lo) unless bx.between?(0,1)&&lo==expected_lo&&lo>=bestmap[j][1]
  pos=rat(0);ub=nil
  a[6].split(',').each do |part|
   l,h=part.split(':').map{|v|rat(v)}
   width=h-l;n=width.denominator
   fail_at('certificate cover',pos,[l,h]) unless l==pos&&l<h&&h<=1&&width.numerator==1&&n>=32&&n<=32*(2**18)&&(n&(n-1))==0&&(l*n).denominator==1
   bound=model.bound(l,h,x[j]);ub=ub ? [ub,bound].max : bound
   # Direct endpoint and midpoint evaluations independently exercise enclosure.
   [l,(l+h)/2,h].each{|z|fail_at('invalid interval enclosure',bound,model.result(z,x[j])[4]) if model.result(z,x[j])[4]>bound}
   pos=h;parts+=1;checks+=4
  end
  fail_at('certificate upper',[1,ub], [pos,hi]) unless pos==1&&ub==hi&&hi>=lo
  good=hi-lo<=rat('1/100') ? '1' : '0'
  fail_at('certificate flag',good,flag) unless good==flag
  cert[j]=[lo,hi,flag];targets+=1
 end
 fine.each do |i,j|
  li,ui,ci=cert[j];lj,uj,cj=cert[i];pi=m[i][j][4];pj=m[j][i][4]
  f['regrets'].check("#{id}/#{i}/#{j}",[id,i,j,li-pi,ui-pi,lj-pj,uj-pj,(ci=='1'&&cj=='1'&&ui-pi<=rat('1/10')&&uj-pj<=rat('1/10')) ? 1 : 0])
 end
 count+=1
end
f.values.each(&:eof)
fail_at('roster cardinality',576,count) unless scope=='subset'||count==576
puts "ORACLE_PASS contexts=#{count} profiles=#{profiles} targets=#{targets} partition_leaves=#{parts} explicit_checks=#{checks} exact profile/BR/NE/certificate correspondence"
