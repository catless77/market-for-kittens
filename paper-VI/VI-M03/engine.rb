# VI-M03 exact rational primary evaluator. Network sentinel nil = no finite reach bound.
require 'fileutils'
def fmt(v);v.nil? ? '-' : v.is_a?(Rational)&&v.denominator==1 ? v.numerator.to_s : v.to_s;end
def put(f,*v);f.puts(v.flatten.map{|a|fmt(a)}.join("\t"));end
def eachrow(path);File.open(path){|f|h=f.gets.chomp.split("\t");f.each_line{|l|yield h.zip(l.chomp.split("\t",-1)).to_h}};end
def rat(v);Rational(v);end
class Game
 attr_reader :row,:carry,:novelty,:negative,:regime,:dispatch,:cr
 def initialize(row,dispatch=4,cr=Rational(3,4),mutant=nil)
  @row=row;@carry=rat(row['carry']);@novelty=rat(row['novelty']);@negative=rat(row['negative']);@regime=row['regime'];@dispatch=dispatch;@cr=cr;@mutant=mutant
 end
 def primitive(x)
  rho=rat(@row['rho']);p=(1-rho)*x;i=rho*x;t=(1-x)/2;u=(1-x)/4;g=u
  q=rat('1/4')+t/2+3*u/4+3*g/4+i*(1-x)
  a0=1+3*p+(rat(@row['eta'])+4*i)*q
  paid=rat(@row['paid'])*x;a=a0+paid;c=rat('1/2')+p/4;cap=4+rat(@row['e'])*t;cost=2+2*x;pc=paid/2
  rr,ru={'off'=>[0,0],'volume'=>[1,1],'quality'=>[2,0],'ready_gain'=>[2,1]}.fetch(@row['tech'])
  rr+=rat(@row['p_ready_increment']) if x==0
  [p,i,t,u,g,q,a0,paid,a,c,cap,cost,pc,rr,ru]
 end
 def state
  [0,@row['seed']=='j4' ? 4 : 0].map{|s|[rat(s),rat(0),@row['reach']=='open' ? nil : rat(@row['reach'])-s]}
 end
 def demand(t);t==1||@row['demand']=='constant' ? rat(24) : rat(12);end
 # State=(pending positive, pending negative, uncommitted finite reach).
 # Primitives may also be supplied directly for predecessor correspondence.
 def period(ps,ss,d)
  cancels=ss.map{|s|[s[0],s[1]].min};elig=ss.each_with_index.map{|s,i|v=s[0]-cancels[i];@dispatch ? [v,@dispatch].min : v}
  if @mutant=='ignore_negative'
   cancels=[rat(0),rat(0)];elig=ss.map{|s|@dispatch ? [s[0],@dispatch].min : s[0]}
  end
  cancels=[rat(0),rat(0)] if @mutant=='uncounted_cancel'
  er=elig.sum
  scale=@regime=='fixed'&&er>d ? d/er : rat(1)
  refs=elig.map{|x|x*scale}
  generic=@regime=='fixed' ? d-refs.sum : d
  generic=d if @mutant=='no_crowdout'
  denom=1+ps.sum{|p|p[8]};outside=generic/denom
  out=2.times.map do |i|
   p=ps[i];s,b,f=ss[i];cancel=cancels[i];ref=refs[i]
   q,a0,paid,a,c,cap,k,pc,rr,ru=p[5..14]
   free=generic*a0/denom;pay=generic*paid/denom
   gconv=(free+pay)*c;rc=ref*@cr;pros=gconv+rc;n=[pros,cap].min
   n=pros if @mutant=='omit_cap'
   scale=pros==0 ? rat(0) : n/pros
   nf=free*c*scale;np=pay*c*scale;nr=rc*scale;z=q*n;profit=n-k-pc
   profit=n-k if @mutant=='omit_paid_cost'
   gross=rr*z+ru*(n-z)
   gross=rr*q*(free+pay+ref)+ru*(1-q)*(free+pay+ref) if @mutant=='raw_lead_generation'
   novel=@novelty*gross;new=f ? [novel,f].min : novel
   new=novel if @mutant=='unbounded_reach'
   neg=@negative*(n-z)
   left=s-cancel-ref;bl=b-cancel
   # Contacts are spent once regardless of conversion or enrollment.
   left=s-cancel if @mutant=='recycle_requests'
   exp_s=(1-@carry)*left;exp_b=(1-@carry)*bl
   ns=@carry*left+new;nb=@carry*bl+neg;ff=f ? f-new : nil
   [[s,b,f,cancel,elig[i],ref,free,pay,gconv,rc,pros,nf,np,nr,n,z,profit,gross,novel,new,neg,exp_s,exp_b,ns,nb,ff],[ns,nb,ff]]
  end
  [generic,outside,generic+refs.sum,out.map(&:first),out.map(&:last)]
 end
end
FIELDS=%w[s b f cancel eligible ref nonpaid_contact paid_contact generic_prospective ref_prospective prospective admitted_nonpaid admitted_paid admitted_ref enrolled skill profit gross_positive novel_positive new_positive negative_new expired_s expired_b end_s end_b end_f]
def extrema(v);v.empty? ? %w[NA NA] : v.minmax;end
if $PROGRAM_NAME==__FILE__
 roster,out,mutant=ARGV;FileUtils.mkdir_p(out)
 heads={
 'primitives'=>%w[cell x p i t u g q a0 paid_weight a c cap cost paid_cost r_ready r_nonready],
 'ledger'=>%w[cell x y period D generic outside unique_total]+%w[i j].flat_map{|s|FIELDS.map{|n|"#{s}_#{n}"}},
 'profiles'=>%w[cell horizon x y payoff_i payoff_j enrolled_i enrolled_j skill_i skill_j ref_admitted_i ref_admitted_j paid_admitted_i paid_admitted_j gross_positive_i gross_positive_j new_positive_i new_positive_j],
 'best-responses'=>%w[cell horizon menu player rival actions best endpoint_best gain endpoint_delta],
 'equilibria'=>%w[cell horizon menu x y profit_i profit_j total_enrolled total_skill skill_rate],
 'contexts'=>%w[cell horizon menu eq_count both_interior all_pure_mean_x_min all_pure_mean_x_max skill_per_period_min skill_per_period_max profit_per_discounted_period_min profit_per_discounted_period_max delta_i_P delta_i_M delta_j_P delta_j_M],
 'catchup'=>%w[cell orientation initial_P initial_M first_cross last_P last_M last_three_P_strict cum_discounted_profit_P cum_discounted_profit_M cum_enrolled_P cum_enrolled_M higher_rate_lower_gross_periods generated_P generated_M new_P new_M]
 }
 fs=heads.transform_values.with_index{|h,i|f=File.open(File.join(out,heads.keys[i]+'.tsv'),'w');f.puts(h.join("\t"));f}
 ncell=nperiod=nprofile=0; horizons=[1,4,8];xs=(0..4).map{|i|rat(i)/4}
 eachrow(roster) do |r|
  id=r['cell'];g=Game.new(r,4,rat('3/4'),mutant);ps=xs.map{|x|g.primitive(x)};ps.each_with_index{|p,x|put(fs['primitives'],id,x,p)}
  mat=horizons.to_h{|h|[h,Array.new(5){Array.new(5)}]}
  5.times do |x|
   5.times do |y|
    s=g.state;p=[ps[x],ps[y]];cum=Array.new(2){Array.new(7,rat(0))};hist=[];discount=rat(1)
    1.upto(8) do |t|
     d=g.demand(t);gen,outs,uniq,rows,s=g.period(p,s,d)
     put(fs['ledger'],id,x,y,t,d,gen,outs,uniq,rows);nperiod+=1
     hist<<rows if (x==0&&y==4)||(x==4&&y==0)
     rows.each_with_index do |rr,i|
      vals=[rr[16]*discount,rr[14],rr[15],rr[13],rr[12],rr[17],rr[19]]
      cum[i]=cum[i].zip(vals).map{|a,b|a+b}
     end
     discount*=rat('9/10')
     if horizons.include?(t)
      mat[t][x][y]=cum.map(&:dup)
      put(fs['profiles'],id,t,x,y,*cum.transpose)
     end
    end
    nprofile+=1
    unless hist.empty?
     i=x==0 ? 0 : 1;j=1-i
     a=hist.map{|v|v[i][14]};b=hist.map{|v|v[j][14]}
     first=(1...8).find{|t|a[t]>b[t]};first=first ? first+1 : 0
     ri=p[i][13]*p[i][5]+p[i][14]*(1-p[i][5]);rj=p[j][13]*p[j][5]+p[j][14]*(1-p[j][5])
     less=hist.count{|v|ri>rj&&v[i][17]<v[j][17]}
     put(fs['catchup'],id,x==0 ? 'PM' : 'MP',a[0],b[0],first,a[-1],b[-1],(5...8).all?{|t|a[t]>b[t]} ? 1 : 0,cum[i][0],cum[j][0],cum[i][1],cum[j][1],less,cum[i][5],cum[j][5],cum[i][6],cum[j][6])
    end
   end
  end
  horizons.each do |h|
   m=mat[h];sumd=(0...h).sum{|t|rat('9/10')**t}
   {0=>[0,4],4=>(0..4).to_a}.each do |menu,acts|
    br=[{},{}]
    2.times do |i|
     acts.each do |y|
      vals=acts.to_h{|x|[x,i==0 ? m[x][y][0][0] : m[y][x][1][0]]}
      best=vals.values.max
      best=vals.values.min if mutant=='bad_br'
      tie=acts.select{|x|vals[x]==best}
      ep=[vals[0],vals[4]].max;delta=vals[0]-vals[4]
      br[i][y]=[tie,best,ep,delta]
      put(fs['best-responses'],id,h,menu,i==0 ? 'i':'j',y,tie.join(','),best,ep,best-ep,delta)
     end
    end
    eq=acts.product(acts).select{|x,y|br[0][y][0].include?(x)&&br[1][x][0].include?(y)}
    mx=[];qq=[];uu=[]
    eq.each do |x,y|
     a,b=m[x][y];n=a[1]+b[1];z=a[2]+b[2]
     mx<<rat(x+y)/8;qq<<z/h;uu<<(a[0]+b[0])/sumd
     put(fs['equilibria'],id,h,menu,x,y,a[0],b[0],n,z,n>0 ? z/n : 'NA')
    end
    put(fs['contexts'],id,h,menu,eq.size,eq.count{|x,y|x.between?(1,3)&&y.between?(1,3)},extrema(mx),extrema(qq),extrema(uu),br[0][0][3],br[0][4][3],br[1][0][3],br[1][4][3])
   end
  end
  ncell+=1
 end
 fs.values.each(&:close);puts "ENGINE_PASS contexts=#{ncell} profiles=#{nprofile} period_rows=#{nperiod} horizon_profiles=#{nprofile*3} mutant=#{mutant||'none'}"
end
