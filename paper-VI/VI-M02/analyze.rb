require 'json'
def rows(path)
 f=File.open(path);h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t",-1)).to_h};f.close;a
end
def q(s);Rational(s);end
def sign(x);x>0 ? '+' : x<0 ? '-' : '0';end
def range(a,b,key)
 l,h=q(a[key+'_min']),q(a[key+'_max']);u,v=q(b[key+'_min']),q(b[key+'_max'])
 return 'same' if l==u&&h==v
 return 'up' if u>h
 return 'down' if v<l
 'overlap_or_touch'
end
def add(h,key,n=1);h[key]=(h[key]||0)+n;end
roster,raw,out=ARGV;Dir.mkdir(out) unless Dir.exist?(out)
cells=rows(roster)
coords=cells.map{|r|[r.values.drop(1),r['cell']]}.to_h
ctx=rows("#{raw}/contexts.tsv").map{|r|[[r['cell'],r['mesh']],r]}.to_h
eq=rows("#{raw}/equilibria.tsv").group_by{|r|[r['cell'],r['mesh']]}
br=rows("#{raw}/best-responses.tsv").group_by{|r|[r['cell'],r['mesh']]}
cert=rows("#{raw}/continuous.tsv");reg=rows("#{raw}/regrets.tsv").group_by{|r|r['cell']}
pr=rows("#{raw}/primitives.tsv").group_by{|r|r['cell']}
s={'contexts'=>cells.length,'mesh'=>{},'continuous'=>{},'unique_hybrid_vs_unique_endpoint'=>{},'matched_contrasts'=>{},'complementarity'=>{}}
%w[0 16 32].each do |mesh|
 cs=cells.map{|r|ctx.fetch([r['cell'],mesh])};h=Hash.new(0)
 cs.each do |r|
  n=r['eq_count'].to_i;add(h,n==0 ? 'no_pure' : n==1 ? 'unique' : 'multiple')
  add(h,'equilibrium_profiles',n)
  add(h,'any_both_interior') if r['both_interior'].to_i>0
  add(h,'all_both_interior') if n>0&&r['both_interior'].to_i==n
  add(h,'some_strict_hybrid_rival') if r['strict_hybrid_rivals'].to_i>0
  add(h,'all_strict_hybrid_rivals') if r['strict_hybrid_rivals']==r['rival_count']
  add(h,'strict_hybrid_rivals',r['strict_hybrid_rivals'].to_i);add(h,'rival_count',r['rival_count'].to_i)
 end
 s['mesh'][mesh]=h
end
gaps=cert.map{|r|q(r['upper'])-q(r['lower'])}
s['continuous']={'targets'=>cert.length,'complete'=>cert.count{|r|r['complete']=='1'},'max_gap'=>gaps.max.to_s,'partition_leaves'=>cert.sum{|r|r['leaves'].count(',')+1},'epsilon_profiles'=>reg.values.flatten.count{|r|r['epsilon_pass']=='1'},'epsilon_contexts'=>reg.values.count{|v|v.any?{|r|r['epsilon_pass']=='1'}},'all_epsilon_contexts'=>reg.values.count{|v|v.all?{|r|r['epsilon_pass']=='1'}},'failures'=>reg.values.flatten.reject{|r|r['epsilon_pass']=='1'}}
w={}
cells.each do |r|
 id=r['cell'];a=ctx.fetch([id,'0']);b=ctx.fetch([id,'32'])
 if a['eq_count']=='1'&&b['eq_count']=='1'&&b['both_interior']=='1'
  signkey=sign(q(b['total_skill_min'])-q(a['total_skill_min']))+'/'+sign(q(b['total_profit_min'])-q(a['total_profit_min']))
  add(s['unique_hybrid_vs_unique_endpoint'],signkey)
  w["skill/profit #{signkey}"]||={'cell'=>r,'endpoint'=>eq[[id,'0']],'fine'=>eq[[id,'32']],'fine_regret'=>reg[id],'endpoint_rival_BR'=>br[[id,'32']].select{|v|%w[0 32].include?(v['rival'])}}
 end
 # Higher quality than pure delivery at a strict interior allocation.
 qs=pr[id];best=qs[1...-1].max_by{|a|q(a['q'])}
 if q(best['q'])>q(qs.first['q'])
  add(s['complementarity'],'interior_q_above_P')
  w['interior_q_above_P']||={'cell'=>r,'P'=>qs.first,'best_quality_grid'=>best,'fine_equilibria'=>eq[[id,'32']]}
 end
end
# Endpoint and grid equilibrium shifts; no equilibrium selection in overlaps.
comparisons={'eta'=>[%w[0 1],%w[1 4],%w[0 4]],'lambda'=>[%w[0 1]],'beta'=>[%w[0 4]],'rho'=>[%w[0 1/2],%w[1/2 1],%w[0 1]],'D'=>[%w[12 24]],'k'=>[%w[0 2]],'e'=>[%w[8 24]],'mix'=>[%w[delivery currency]]}
File.open("#{out}/paired.tsv",'w') do |f|
 f.puts %w[axis transition before after delta_P_change delta_M_change mean_x_range total_skill_range total_profit_range strict_hybrid_rivals_change].join("\t")
 comparisons.each do |axis,pairs|
  pairs.each do |lo,hi|
   key="#{axis}:#{lo}->#{hi}";h=Hash.new(0);s['matched_contrasts'][key]=h
   cells.select{|r|r[axis]==lo}.each do |r|
    alt=r.merge(axis=>hi);id=coords.fetch(alt.values.drop(1))
    a=ctx[[r['cell'],'32']];b=ctx[[id,'32']]
    dp=q(b['delta_P'])-q(a['delta_P']);dm=q(b['delta_M'])-q(a['delta_M'])
    xr=range(a,b,'mean_x');zr=range(a,b,'total_skill');ur=range(a,b,'total_profit')
    gain=b['strict_hybrid_rivals'].to_i-a['strict_hybrid_rivals'].to_i
    f.puts [axis,"#{lo}->#{hi}",r['cell'],id,dp,dm,xr,zr,ur,gain].join("\t")
    add(h,'pairs');add(h,"dP_#{sign(dp)}");add(h,"dM_#{sign(dm)}");add(h,"x_#{xr}");add(h,"Z_#{zr}");add(h,"profit_#{ur}");add(h,"hybrid_#{sign(gain)}")
   end
  end
 end
end
# H7: exact coarse/fine best-response gain frequency comparisons per context.
cs=cells.map{|r|[ctx[[r['cell'],'16']],ctx[[r['cell'],'32']]]}
s['mesh_refinement']={'coarse_none_fine_some'=>cs.count{|a,b|a['strict_hybrid_rivals']=='0'&&b['strict_hybrid_rivals'].to_i>0},'coarse_some_fine_none'=>cs.count{|a,b|a['strict_hybrid_rivals'].to_i>0&&b['strict_hybrid_rivals']=='0'},'fine_both_interior_none_coarse_some'=>cs.count{|a,b|a['both_interior'].to_i>0&&b['both_interior']=='0'}}
File.write("#{out}/summary.json",JSON.pretty_generate(s)+"\n")
File.write("#{out}/witnesses.json",JSON.pretty_generate(w)+"\n")
puts "ANALYSIS_PASS contexts=#{cells.length} matched_pairs=#{s['matched_contrasts'].values.sum{|h|h.fetch('pairs')}} witness_types=#{w.size}"
