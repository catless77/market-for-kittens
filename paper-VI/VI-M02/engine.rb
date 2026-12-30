# Exact rational evaluator, finite-grid pure equilibria and continuum certificates.
require 'fileutils'
require 'json'
def read_rows(path)
 File.open(path){|f|h=f.gets.chomp.split("\t"); f.each_line{|l|yield h.zip(l.chomp.split("\t",-1)).to_h}}
end
def fmt(x)
 x.is_a?(Rational) ? (x.denominator==1 ? x.numerator.to_s : x.to_s) : x.to_s
end
def put(f,*row); f.puts(row.flatten.map{|v|fmt(v)}.join("\t"));end
class Game
 attr_reader :rho,:beta,:lam,:eta,:d,:e,:k,:a0,:mix
 def initialize(r)
  @rho,@beta,@lam,@eta,@d,@e,@k=%w[rho beta lambda eta D e k].map{|s|Rational(r.fetch(s))}
  @mix= r.fetch('mix')=='delivery' ? [Rational(1,2),Rational(1,4),Rational(1,4)] : [Rational(1,4),Rational(1,2),Rational(1,4)]
  @a0=@mix.zip([Rational(1,2),Rational(3,4),Rational(3,4)]).sum{|a,b|a*b}
 end
 def quality(x); Rational(1,4)+@a0*(1-x)+@lam*@rho*x*(1-x);end
 def primitive(x)
  p=(1-@rho)*x; i=@rho*x;t,u,g=@mix.map{|v|v*(1-x)}
  q=quality(x); a=1+3*p+(@eta+@beta*i)*q
  c=Rational(1,2)+p/4; cap=4+@e*t; cost=2+@k*x
  [p,i,t,u,g,q,a,c,cap,cost]
 end
 def outcome(a,b)
  q,att,c,cap,k=a[5..9]
  contact=@d*att/(1+att+b[6])
  prospect=c*contact
  n=[cap,prospect].min
  [contact,prospect,n,q*n,n-k]
 end
 def value(x,b);outcome(primitive(x),b)[4];end
 def upper(l,r,b)
  qhi=[quality(l),quality(r)].max
  coef=@lam*@rho
  if coef>0
   v=(coef-@a0)/(2*coef)
   qhi=[qhi,quality(v)].max if l<v && v<r
  end
  ahi=1+3*(1-@rho)*r+(@eta+@beta*@rho*r)*qhi
  chi=Rational(1,2)+(1-@rho)*r/4
  caphi=4+@e*@mix[0]*(1-l)
  [caphi,@d*chi*ahi/(1+ahi+b[6])].min-2-@k*l
 end
 def certificate(b,gx,gv,mutant=nil)
  bestx=gx; best=gv; uppermax=nil; leaf=[]
  complete=true
  stack=(0...32).reverse_each.map{|i|[Rational(i,32),Rational(i+1,32),0]}
  until stack.empty?
   l,r,depth=stack.pop
   ub=upper(l,r,b)
   # executable fault changes the enclosure; not used in baseline
   ub-=Rational(1,10) if mutant=='unsafe_bound'
   if ub>best+Rational(1,100) && depth<18
    m=(l+r)/2; v=value(m,b)
    if v>best || v==best && m<bestx;best=v;bestx=m;end
    if ub>best+Rational(1,100)
     stack.push([m,r,depth+1],[l,m,depth+1]);next
    end
   end
   leaf<<[l,r]; uppermax=uppermax ? [uppermax,ub].max : ub
  end
  complete=(uppermax-best<=Rational(1,100) && uppermax>=best)
  [bestx,best,uppermax,complete ? 1 : 0,leaf]
 end
end
def extrema(v);v.empty? ? ['NA','NA'] : v.minmax;end
if $PROGRAM_NAME == __FILE__
roster,out,mutant=ARGV
FileUtils.mkdir_p(out)
headers={
 'primitives'=>'cell x p i t u g q a c cap cost',
 'profiles'=>'cell x y contact prospective enrolled skill profit',
 'best-responses'=>'cell mesh rival actions best endpoint_best gain endpoint_delta',
 'equilibria'=>'cell mesh x y profit_i profit_j total_enrolled total_skill skill_rate',
 'contexts'=>'cell mesh eq_count both_interior any_interior strict_hybrid_rivals rival_count mean_x_min mean_x_max total_skill_min total_skill_max total_profit_min total_profit_max delta_P delta_M',
 'continuous'=>'cell rival best_x lower upper complete leaves',
 'regrets'=>'cell x y lower_i upper_i lower_j upper_j epsilon_pass'
}
fs=headers.transform_values.with_index{|h,i|f=File.open(File.join(out,headers.keys[i]+'.tsv'),'w');f.puts(h.split(' ').join("\t"));f}
total=0; certcnt=0; leaves=0; profiles=0
read_rows(roster) do |r|
 id=r['cell'];g=Game.new(r);xs=(0..32).map{|i|Rational(i,32)}
 ps=xs.map{|x|g.primitive(x)}
 ps.each_with_index{|v,x|put(fs['primitives'],id,x,v)}
 m=Array.new(33){Array.new(33)}
 33.times do |x|
  33.times do |y|
   v=g.outcome(ps[x],ps[y])
   if mutant=='omit_cap'
    v=[v[0],v[1],v[1],ps[x][5]*v[1],v[1]-ps[x][9]]
   elsif mutant=='wrong_rival'
    v=g.outcome(ps[x],ps[x])
   elsif mutant=='quality_revenue'
    v[4]=v[3]-ps[x][9]
   elsif mutant=='fee_omitted'
    v[4]=v[2]
   end
   m[x][y]=v
   put(fs['profiles'],id,x,y,v); profiles+=1
  end
 end
 fine_eq=nil;fine_br=nil
 [[0,[0,32]],[16,(0..32).step(2).to_a],[32,(0..32).to_a]].each do |mesh,actions|
  br={}
  actions.each do |y|
   v=actions.map{|x|m[x][y][4]}; best=mutant=='bad_br' ? v.min : v.max
   ties=actions.select{|x|m[x][y][4]==best}
   ep=[m[0][y][4],m[32][y][4]].max
   br[y]=[ties,best,best-ep]
   put(fs['best-responses'],id,mesh,y,ties.join(','),best,ep,best-ep,m[0][y][4]-m[32][y][4])
  end
  eq=[]
  actions.each{|x|br[x][0].each{|y|eq<<[x,y] if br[y][0].include?(x)}}
  eq.sort!
  quality=[]; avg=[]; profits=[]
  eq.each do |x,y|
   v=m[x][y]; u=m[y][x]; z=v[3]+u[3]; n=v[2]+u[2]
   quality<<z;avg<<Rational(x+y,64);profits<<v[4]+u[4]
   put(fs['equilibria'],id,mesh,x,y,v[4],u[4],n,z,n>0 ? z/n : 'NA')
  end
  put(fs['contexts'],id,mesh,eq.size,eq.count{|x,y|x>0&&x<32&&y>0&&y<32},eq.count{|x,y|(x>0&&x<32)||(y>0&&y<32)},br.values.count{|v|v[2]>0},actions.size,extrema(avg),extrema(quality),extrema(profits),m[0][0][4]-m[32][0][4],m[0][32][4]-m[32][32][4])
  if mesh==32; fine_eq=eq; fine_br=br;end
 end
 targets=([0,32]+fine_eq.flatten).uniq.sort
 cert={}
 targets.each do |y|
  b=ps[y]; br=fine_br[y];cx,lo,hi,ok,parts=g.certificate(b,xs[br[0].first],br[1],mutant)
  cert[y]=[lo,hi,ok]; certcnt+=1;leaves+=parts.size
  put(fs['continuous'],id,y,cx,lo,hi,ok,parts.map{|l,r|fmt(l)+':'+fmt(r)}.join(','))
 end
 fine_eq.each do |x,y|
  li,ui,ci=cert[y];lj,uj,cj=cert[x]
  a=m[x][y][4];b=m[y][x][4]
  put(fs['regrets'],id,x,y,li-a,ui-a,lj-b,uj-b,(ci==1&&cj==1&&ui-a<=Rational(1,10)&&uj-b<=Rational(1,10)) ? 1 : 0)
 end
 total+=1
end
fs.values.each(&:close)
puts "ENGINE_PASS contexts=#{total} ordered_profiles=#{profiles} continuum_targets=#{certcnt} partition_leaves=#{leaves} mutant=#{mutant||'none'}"

end
