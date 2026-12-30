require 'fileutils'
def each_row(p);File.open(p){|f|h=f.gets.chomp.split("\t");f.each_line{|l|yield h.zip(l.chomp.split("\t",-1)).to_h}};end
def fmt(x);x.is_a?(Rational)&&x.denominator==1 ? x.numerator.to_s : x.to_s;end
def wr(f,*a);f.puts a.flatten.map{|x|fmt(x)}.join("\t");end
def ext(v);v.empty? ? %w[NA NA] : v.minmax;end
raw,out=ARGV;FileUtils.mkdir_p(out)
fs={}
{'cost0-profiles'=>'cell horizon x y payoff_i payoff_j',
 'cost0-equilibria'=>'cell horizon menu x y profit_i profit_j total_enrolled total_skill skill_rate',
 'cost0-contexts'=>'cell horizon menu eq_count both_interior all_pure_mean_x_min all_pure_mean_x_max skill_per_period_min skill_per_period_max profit_per_discounted_period_min profit_per_discounted_period_max delta_i_P delta_i_M delta_j_P delta_j_M',
 'cost0-catchup'=>'cell orientation initial_profit_P initial_profit_M cum_profit_P cum_profit_M'}.each{|k,h|f=File.open("#{out}/#{k}.tsv",'w');f.puts h.gsub(' ',"\t");fs[k]=f}
m={};np=0;ne=0
each_row("#{raw}/profiles.tsv") do |r|
 break if r['cell'].to_i>1024
 h=r['horizon'].to_i;x=r['x'].to_i;y=r['y'].to_i
 den=(0...h).sum{|t|Rational(9,10)**t};u=Rational(r['payoff_i'])+Rational(x,2)*den;v=Rational(r['payoff_j'])+Rational(y,2)*den
 wr(fs['cost0-profiles'],r['cell'],h,x,y,u,v);np+=1
 m[[r['cell'],h,x,y]]=[u,v,Rational(r['enrolled_i'])+Rational(r['enrolled_j']),Rational(r['skill_i'])+Rational(r['skill_j'])]
end
(1..1024).each do |i|
 id=format('%04d',i)
 [1,4,8].each do |h|
  den=(0...h).sum{|t|Rational(9,10)**t}
  [0,4].each do |menu|
   a=menu==0 ? [0,4] : (0..4).to_a
   b=[{},{}]
   2.times do |j|
    a.each do |y|
     v=a.to_h{|x|[x,m.fetch(j==0 ? [id,h,x,y] : [id,h,y,x])[j]]}
     b[j][y]=a.select{|x|v[x]==v.values.max}
    end
   end
   eq=a.product(a).select{|x,y|b[0][y].include?(x)&&b[1][x].include?(y)}
   mx=[];qq=[];uu=[]
   eq.each do |x,y|
    p,q,n,z=m.fetch([id,h,x,y]);wr(fs['cost0-equilibria'],id,h,menu,x,y,p,q,n,z,n==0 ? 'NA' : z/n);ne+=1
    mx<<Rational(x+y,8);qq<<z/h;uu<<(p+q)/den
   end
   ds=[m[[id,h,0,0]][0]-m[[id,h,4,0]][0],m[[id,h,0,4]][0]-m[[id,h,4,4]][0],m[[id,h,0,0]][1]-m[[id,h,0,4]][1],m[[id,h,4,0]][1]-m[[id,h,4,4]][1]]
   wr(fs['cost0-contexts'],id,h,menu,eq.size,eq.count{|x,y|x.between?(1,3)&&y.between?(1,3)},ext(mx),ext(qq),ext(uu),ds)
  end
 end
 [[0,4],[4,0]].each do |x,y|
  p=x==0 ? 0 : 1;j=1-p;v1=m.fetch([id,1,x,y]);v8=m.fetch([id,8,x,y])
  wr(fs['cost0-catchup'],id,x==0 ? 'PM' : 'MP',v1[p],v1[j],v8[p],v8[j])
 end
end
fs.values.each(&:close);puts "COST0_PASS exploratory contexts=1024 payoff_rows=#{np} equilibrium_profiles=#{ne}"
