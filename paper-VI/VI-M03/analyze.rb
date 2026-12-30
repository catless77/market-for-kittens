require 'json';require 'fileutils'
def rows(p)
 File.open(p){|f|h=f.gets.chomp.split("\t");f.map{|l|h.zip(l.chomp.split("\t",-1)).to_h}}
end
def rr(x);Rational(x);end
def fmt(x);x.is_a?(Rational)&&x.denominator==1 ? x.numerator.to_s : x.to_s;end
def sign(x);x>0 ? '+' : x<0 ? '-' : '0';end
def cat(a,b,k)
 return 'no_pure' if a['eq_count']=='0'||b['eq_count']=='0'
 l,h=rr(a[k+'_min']),rr(a[k+'_max']);u,v=rr(b[k+'_min']),rr(b[k+'_max'])
 return 'same' if [l,h]==[u,v]
 return 'up' if u>h
 return 'down' if v<l
 'overlap_or_touch'
end
def ckstats(v)
 h={'cases'=>v.size,'no_pure'=>0,'unique'=>0,'multiple'=>0,'eq_profiles'=>0,'any_both_interior'=>0,'all_both_interior'=>0}
 v.each do |r|
  n=r['eq_count'].to_i;h[n==0 ? 'no_pure' : n==1 ? 'unique' : 'multiple']+=1;h['eq_profiles']+=n
  h['any_both_interior']+=1 if r['both_interior'].to_i>0
  h['all_both_interior']+=1 if n>0&&r['both_interior'].to_i==n
 end
 h
end
roster,raw,cost,out=ARGV;FileUtils.mkdir_p(out)
cells=rows(roster);map=cells.to_h{|r|[r['cell'],r]};main=cells.select{|r|r['bank']=='main'}
keys=cells.first.keys- %w[cell bank parent];coords=main.to_h{|r|[keys.map{|k|r[k]},r['cell']]}
ctx=rows("#{raw}/contexts.tsv").to_h{|r|[[r['cell'],r['horizon'],r['menu']],r]}
c0=rows("#{cost}/cost0-contexts.tsv").to_h{|r|[[r['cell'],r['horizon'],r['menu']],r]}
catch=rows("#{raw}/catchup.tsv").to_h{|r|[[r['cell'],r['orientation']],r]}
catch0=rows("#{cost}/cost0-catchup.tsv").to_h{|r|[[r['cell'],r['orientation']],r]}
s={'counts'=>cells.group_by{|r|r['bank']}.transform_values(&:size),'equilibria_main'=>{},'equilibria_all'=>{},'equilibria_cost0'=>{},'matched'=>{},'catchup'=>{},'catchup_pairs'=>{},'horizon_no_pure'=>[]}
%w[1 4 8].each do |h|
 %w[0 4].each do |m|
  s['equilibria_main']["#{h}/#{m}"]=ckstats(main.map{|r|ctx.fetch([r['cell'],h,m])})
  s['equilibria_all']["#{h}/#{m}"]=ckstats(cells.map{|r|ctx.fetch([r['cell'],h,m])})
  s['equilibria_cost0']["#{h}/#{m}"]=ckstats(main.map{|r|c0.fetch([r['cell'],h,m])})
 end
end
s['horizon_no_pure']=ctx.values.select{|r|r['eq_count']=='0'}.map{|r|{'cell'=>map.fetch(r['cell']),'context'=>r}}
def ds(h);(0...h.to_i).sum{|i|rr('9/10')**i};end
pairs=[]
{'tech'=>[%w[off volume],%w[off quality],%w[volume quality],%w[volume ready_gain],%w[ready_gain quality],%w[off ready_gain]],
 'negative'=>[%w[0 1/2]],'regime'=>[%w[fixed additional]],'demand'=>[%w[constant shrink]],'reach'=>[%w[open 12]],'seed'=>[%w[zero j4]]}.each do |axis,trs|
 trs.each do |a,b|
  main.select{|r|r[axis]==a}.each do |r|
   v=keys.map{|k|k==axis ? b : r[k]};pairs<<["#{axis}:#{a}->#{b}",r['cell'],coords.fetch(v)]
  end
 end
end
cells.reject{|r|r['bank']=='main'}.each{|r|pairs<<["extension:#{r['bank']}",r['parent'],r['cell']]}
# All pairs evaluated at all three horizons; horizon shifts and cost0 are separate groups.
rowspec=pairs.flat_map{|k,a,b|%w[1 4 8].map{|h|[k,a,b,h,h,'main']}}
cells.each{|r|[%w[1 4],%w[4 8],%w[1 8]].each{|a,b|rowspec<<["horizon:#{a}->#{b}",r['cell'],r['cell'],a,b,'main']}}
main.each{|r|%w[1 4 8].each{|h|rowspec<<['exploratory:cost0',r['cell'],r['cell'],h,h,'cost0']}}
File.open("#{out}/paired.tsv",'w') do |f|
 f.puts %w[comparison before after horizon_before horizon_after after_source d_i_P d_i_M d_j_P d_j_M x_range skill_range profit_range].join("\t")
 rowspec.each do |name,a,b,h1,h2,source|
  x=ctx.fetch([a,h1,'4']);y=(source=='cost0' ? c0 : ctx).fetch([b,h2,'4'])
  dif=%w[delta_i_P delta_i_M delta_j_P delta_j_M].map{|k|rr(y[k])/ds(h2)-rr(x[k])/ds(h1)}
  ranges=%w[all_pure_mean_x skill_per_period profit_per_discounted_period].map{|k|cat(x,y,k)}
  f.puts [name,a,b,h1,h2,source,*dif.map{|v|fmt(v)},*ranges].join("\t")
  key="#{name}/#{h1}->#{h2}";h=(s['matched'][key]||=Hash.new(0));h['pairs']+=1
  %w[d_i_P d_i_M d_j_P d_j_M].zip(dif){|k,v|h[k+'_'+sign(v)]+=1}
  %w[x Z profit].zip(ranges){|k,v|h[k+'_'+v]+=1}
 end
end
# Canonical P=i, M=j; starting j seed may disadvantage P. Preserve MP raw separately.
def features(c,c0)
 deficit=rr(c['initial_P'])<rr(c['initial_M']);cross=deficit&&c['first_cross']!='0'
 {'initial_deficit'=>deficit,'cross'=>cross,'sustained'=>cross&&c['last_three_P_strict']=='1','last_advantage'=>deficit&&rr(c['last_P'])>rr(c['last_M']),'cumulative_enroll_advantage'=>deficit&&rr(c['cum_enrolled_P'])>rr(c['cum_enrolled_M']),'main_discounted_profit_advantage'=>deficit&&rr(c['cum_discounted_profit_P'])>rr(c['cum_discounted_profit_M']),'equal_cost_discounted_profit_advantage'=>deficit&&c0&&rr(c0['cum_profit_P'])>rr(c0['cum_profit_M']),'higher_rate_lower_gross'=>c['higher_rate_lower_gross_periods'].to_i>0}
end
main.each do |r|
 id=r['cell'];v=features(catch[[id,'PM']],catch0[[id,'PM']])
 %W[tech:#{r['tech']} tech:#{r['tech']}/reach:#{r['reach']} tech:#{r['tech']}/seed:#{r['seed']} tech:#{r['tech']}/demand:#{r['demand']} tech:#{r['tech']}/regime:#{r['regime']}].each do |k|
  h=(s['catchup'][k]||=Hash.new(0));h['cases']+=1
  v.each{|name,b|h[name]+=1 if b}
 end
end
File.open("#{out}/catchup-pairs.tsv",'w') do |f|
 f.puts %w[comparison before after deficit_before deficit_after cross_before cross_after sustained_before sustained_after last_advantage_before last_advantage_after cum_enroll_before cum_enroll_after].join("\t")
 pairs.each do |k,a,b|
  x=features(catch[[a,'PM']],catch0[[a,'PM']]);y=features(catch[[b,'PM']],catch0[[b,'PM']])
  names=%w[initial_deficit cross sustained last_advantage cumulative_enroll_advantage]
  f.puts [k,a,b,*names.flat_map{|n|[x[n] ? 1:0,y[n] ? 1:0]}].join("\t")
  h=(s['catchup_pairs'][k]||=Hash.new(0));h['pairs']+=1
  names.each{|n|h["#{n}:#{x[n] ? 1:0}->#{y[n] ? 1:0}"]+=1}
 end
end
# First source-witness rule, not selected equilibrium frequency.
q=main.select{|r|r['tech']=='quality'}
winner=q.find do |r|
 id=r['cell'];v=features(catch[[id,'PM']],catch0[[id,'PM']]);v['sustained']&&v['cumulative_enroll_advantage']&&v['equal_cost_discounted_profit_advantage']
end
rate=q.find{|r|catch[[r['cell'],'PM']]['higher_rate_lower_gross_periods'].to_i>0}
raise 'witness missing' unless winner&&rate
def relation(main,r,axis,value);main.find{|x|x[axis]==value&&x.reject{|k,v|%W[cell #{axis}].include?(k)}==r.reject{|k,v|%W[cell #{axis}].include?(k) }};end
ws={'quality_catchup'=>winner,'matched_no_new'=>relation(main,winner,'tech','off'),'matched_finite_reach'=>relation(main,winner,'reach','12'),'higher_rate_lower_gross'=>rate}
w=ws.transform_values do |r|
 id=r['cell'];{'cell'=>r,'catchup'=>catch[[id,'PM']],'cost0'=>catch0[[id,'PM']],'trajectory'=>[]}
end
ids=w.values.to_h{|v|[v['cell']['cell'],v]}
File.open("#{raw}/ledger.tsv") do |f|
 h=f.gets.chomp.split("\t")
 f.each_line do |l|
  v=l.chomp.split("\t",-1);next unless v[1]=='0'&&v[2]=='4'&&ids.key?(v[0])
  r=h.zip(v).to_h
  keep=%w[cell period D generic unique_total]+%w[i j].flat_map{|s|%w[s b f cancel eligible ref enrolled skill profit gross_positive new_positive end_s end_b end_f].map{|k|"#{s}_#{k}"}}
  ids[v[0]]['trajectory']<<r.select{|k,val|keep.include?(k)}
 end
end
File.write("#{out}/summary.json",JSON.pretty_generate(s)+"\n")
File.write("#{out}/witnesses.json",JSON.pretty_generate(w)+"\n")
puts "ANALYSIS_PASS same-horizon_pairs=#{pairs.size} all_matched_rows=#{rowspec.size} catchup_pairs=#{pairs.size} witnesses=#{w.size}"
