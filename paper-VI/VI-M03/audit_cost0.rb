# Independent cost-only transformation and reclassification.
def read(p)
 File.open(p){|f|h=f.gets.chomp.split("\t");f.map{|l|h.zip(l.chomp.split("\t",-1)).to_h}}
end
def ck(v,s);raise "COST0_AUDIT_FAIL #{s}" unless v;end
def q(v);Rational(v);end
def ff(v);v.is_a?(Rational)&&v.denominator==1 ? v.numerator.to_s : v.to_s;end
def norm(a);a.flatten.map{|v|ff(v)};end
def ext(v);v.empty? ? %w[NA NA] : v.minmax;end
def den(h);(1-q('9/10')**h)/q('1/10');end
raw,out=ARGV
source=read("#{raw}/profiles.tsv").select{|r|r['cell'].to_i<=1024}
actual=read("#{out}/cost0-profiles.tsv");ck(source.size==76800&&actual.size==source.size,'payoff row count')
m={}
source.zip(actual).each do |r,a|
 id,h,x,y=r.values_at('cell','horizon','x','y');h=h.to_i;x=x.to_i;y=y.to_i
 # Recover discounted enrolled net of base fixed cost, not original profit addition.
 u=q(r['payoff_i'])+(2+q(x)/2)*den(h)-2*den(h)
 v=q(r['payoff_j'])+(2+q(y)/2)*den(h)-2*den(h)
 ck(a.values==norm([id,h,x,y,u,v]),"transformed profile #{id}/#{h}/#{x}/#{y}")
 m[[id,h,x,y]]=[u,v,q(r['enrolled_i'])+q(r['enrolled_j']),q(r['skill_i'])+q(r['skill_j'])]
end
eq=read("#{out}/cost0-equilibria.tsv");ctx=read("#{out}/cost0-contexts.tsv")
catch=read("#{out}/cost0-catchup.tsv");ie=ic=ia=0
(1..1024).each do |ix|
 id=format('%04d',ix)
 [1,4,8].each do |h|
  {0=>[0,4],4=>(0..4).to_a}.each do |menu,a|
   pairs=a.product(a).reject do |x,y|
    a.any?{|z|m[[id,h,z,y]][0]>m[[id,h,x,y]][0]||m[[id,h,x,z]][1]>m[[id,h,x,y]][1]}
   end
   xv=[];zv=[];uv=[]
   pairs.each do |x,y|
    u,v,n,z=m.fetch([id,h,x,y])
    ck(eq[ie].values==norm([id,h,menu,x,y,u,v,n,z,n==0 ? 'NA' : z/n]),"pure equilibrium #{id}")
    ie+=1;xv<<q(x+y)/8;zv<<z/h;uv<<(u+v)/den(h)
   end
   del=[m[[id,h,0,0]][0]-m[[id,h,4,0]][0],m[[id,h,0,4]][0]-m[[id,h,4,4]][0],m[[id,h,0,0]][1]-m[[id,h,0,4]][1],m[[id,h,4,0]][1]-m[[id,h,4,4]][1]]
   ck(ctx[ic].values==norm([id,h,menu,pairs.size,pairs.count{|x,y|x.between?(1,3)&&y.between?(1,3)},ext(xv),ext(zv),ext(uv),del]),"context #{id}")
   ic+=1
  end
 end
 [[0,4],[4,0]].each do |x,y|
  i=x==0 ? 0:1;j=1-i
  z=m[[id,1,x,y]];v=m[[id,8,x,y]]
  ck(catch[ia].values==norm([id,x==0 ? 'PM':'MP',z[i],z[j],v[i],v[j]]),"catchup #{id}");ia+=1
 end
end
ck(ie==eq.size&&ic==ctx.size&&ia==catch.size&&ic==6144&&ia==2048,'complete inventories')
puts "COST0_AUDIT_PASS exact #{actual.size} adjusted payoffs, #{ie} equilibrium profiles, #{ic} contexts, #{ia} PM/MP profit rows"
