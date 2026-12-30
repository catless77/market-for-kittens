require 'json'
out=ARGV.fetch(0)
def rows(out,n)
 f=File.open("#{out}/#{n}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
end
p=rows(out,'physical').to_h{|a|[a['physical'],a]}
c=rows(out,'cells').to_h{|a|[a['cell'],a]}
ctx=rows(out,'contexts').to_h{|a|[a['cell'],a]}
ac=rows(out,'actions').to_h{|a|[[a['cell'],a['player'],a['action']],a]}
main=c.values.select{|v|v['bank']=='main'}
base=main.to_h{|v|[v.values_at('physical','mechanism','rank','budget_i'),v['cell']]}
met=ctx.values.first.keys.grep(/_min$/).map{|k|k.delete_suffix('_min')}
def sign(a,b,m)
 return 'missing' if a['count']=='0'||b['count']=='0'
 al,ah,bl,bh=[a["#{m}_min"],a["#{m}_max"],b["#{m}_min"],b["#{m}_max"]].map{|x|Rational(x)}
 if bl>ah;'up';elsif bh<al;'down';elsif al==ah&&ah==bl&&bl==bh;'equal_singleton';else;'overlap_or_touch';end
end
pairs=[]
add=->(family,from,to){raise "missing #{family} #{from} #{to}" unless from&&to;pairs<<[family,from,to]}
paid=%w[flat weighted first gsp]
main.each do |v|
 pid,m,q,b=v.values_at('physical','mechanism','rank','budget_i');id=v['cell']
 neutral=base[[pid,'neutral','blind','0']]
 if m!='neutral';add.call("main_neutral_to_#{m}_#{q}_B#{b}",neutral,id);end
 if paid.include?(m);add.call("main_rotation_to_#{m}_#{q}_B#{b}",base[[pid,'rotation',q,'0']],id);end
 if m!='neutral'&&q=='quality';add.call("main_score_#{m}_B#{b}",base[[pid,m,'blind',b]],id);end
 if %w[weighted first gsp].include?(m)&&b=='3';add.call("main_budget_#{m}_#{q}",base[[pid,m,q,'1']],id);end
 if %w[first gsp].include?(m);add.call("main_weighted_to_#{m}_#{q}_B#{b}",base[[pid,'weighted',q,b]],id);end
 if m=='gsp';add.call("main_first_to_gsp_#{q}_B#{b}",base[[pid,'first',q,b]],id);end
end
ext=c.values.reject{|v|v['bank']=='main'}
exidx=ext.to_h{|v|[v.values_at('physical','bank','mechanism','rank'),v['cell']]}
ext.each do |v|
 pid,bank,m,q=v.values_at('physical','bank','mechanism','rank');id=v['cell']
 # asym vs main confounds founder and starting stock, so not an intervention; preserve only within-asym controls.
 add.call("extension_#{bank}_vs_control_#{m}_#{q}",v['control'],id) unless bank=='asym'
 if m!='neutral'&&%w[fullmenu cost0 matchlow matchhigh expand skill start asym asym_equal].include?(bank)
  b0=bank=='asym_equal' ? 'asym' : bank
  add.call("extension_#{bank}_neutral_to_#{m}_#{q}",exidx[[pid,b0,'neutral','blind']],id)
 end
 if %w[fine proxy].include?(bank)
  add.call("extension_#{bank}_neutral_to_#{m}_#{q}",base[[pid,'neutral','blind','0']],id)
 end
 if %w[asym asym_equal].include?(bank)&&paid.include?(m)
  add.call("extension_#{bank}_rotation_to_#{m}_#{q}",exidx[[pid,'asym','rotation',q]],id)
 end
end
records=[]
File.open("#{out}/paired.tsv",'w') do |f|
 f.puts ['family','from','to',*met].join("\t")
 pairs.each do |family,from,to|
  a,b=ctx.fetch(from),ctx.fetch(to);s=met.to_h{|m|[m,sign(a,b,m)]}
  records<<{family:family,from:from,to:to,signs:s}
  f.puts [family,from,to,*met.map{|m|s[m]}].join("\t")
 end
end
def stats(rs)
 metrics=rs.first ? rs.first[:signs].keys : []
 s={n:rs.size,metrics:metrics.to_h{|m|[m,rs.each_with_object(Hash.new(0)){|v,h|h[v[:signs][m]]+=1}]}}
 s[:joint]={
  transfer_up_Z_nogain:rs.count{|r|r[:signs]['transfer']=='up'&&%w[down equal_singleton].include?(r[:signs]['Z'])},
  transfer_up_Z_down:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['Z']=='down'},
  transfer_up_Z_up:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['Z']=='up'},
  real_up_Z_nogain:rs.count{|r|r[:signs]['real_cost']=='up'&&%w[down equal_singleton].include?(r[:signs]['Z'])},
  x_up_Z_down:rs.count{|r|r[:signs]['x']=='up'&&r[:signs]['Z']=='down'},
  transfer_up_profit_down:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['profit']=='down'},
  transfer_up_learner_down:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['learner']=='down'},
  transfer_up_surplus_down:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['surplus']=='down'},
  transfer_up_Ni_up:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['N_i']=='up'},
  transfer_up_Ni_down:rs.count{|r|r[:signs]['transfer']=='up'&&r[:signs]['N_i']=='down'}
 }
 s
end
groups=records.group_by{|r|r[:family]}.transform_values{|rs|stats(rs)}
primary=records.select{|r|r[:family].match?(/\Amain_neutral_to_(flat|weighted|first|gsp)_/)}
groups['main_paid_vs_neutral_all']=stats(primary)
paid.each{|m|groups["main_#{m}_vs_neutral_all"]=stats(primary.select{|r|c[r[:to]]['mechanism']==m})}
%w[blind quality].each{|q|groups["main_paid_vs_neutral_#{q}"]=stats(primary.select{|r|c[r[:to]]['rank']==q})}
rot=records.select{|r|r[:family].start_with?('main_rotation_to_')}
groups['main_paid_vs_rotation_all']=stats(rot)
quality=records.select{|r|r[:family].start_with?('main_score_')&&paid.include?(c[r[:to]]['mechanism'])}
groups['main_score_paid_all']=stats(quality)
bud=records.select{|r|r[:family].start_with?('main_budget_')}
groups['main_budget_paid_all']=stats(bud)
f=rows(out,'fixed-bid')
fixed={}
f.group_by{|r|c[r['cell']]['mechanism']}.merge('all'=>f).each do |m,rs|
 fixed[m]=rs.first.keys.drop(2).to_h{|k|[k,rs.sum{|r|r[k].to_i}]}
end
no_pure=c.values.group_by{|v|v['bank']}.transform_values{|vs|vs.select{|v|ctx[v['cell']]['count']=='0'}.map{|v|v['cell']}}
# deterministic witness with complete range and settings
wrap=->(r){r&&{pair:r,baseline:c[r[:from]],alternative:c[r[:to]],physical:p[c[r[:to]]['physical']],before:ctx[r[:from]],after:ctx[r[:to]]}}
examples={}
examples['transfer_up_Z_down']=wrap.call(primary.find{|r|r[:signs]['transfer']=='up'&&r[:signs]['Z']=='down'})
examples['transfer_up_same_Z']=wrap.call(primary.find{|r|r[:signs]['transfer']=='up'&&r[:signs]['Z']=='equal_singleton'})
examples['benign_transfer_up_Z_up']=wrap.call(primary.find{|r|r[:signs]['transfer']=='up'&&r[:signs]['Z']=='up'})
examples['more_marketing_less_skill']=wrap.call(primary.find{|r|r[:signs]['x']=='up'&&r[:signs]['Z']=='down'})
examples['less_marketing_more_skill']=wrap.call(primary.find{|r|r[:signs]['x']=='down'&&r[:signs]['Z']=='up'})
examples['score_recovers_skill']=wrap.call(quality.find{|r|r[:signs]['Z']=='up'})
examples['score_reduces_skill']=wrap.call(quality.find{|r|r[:signs]['Z']=='down'})
examples["rotation_equal_skill_more_payments"]=wrap.call(rot.find{|r|r[:signs]["transfer"]=="up"&&r[:signs]["Z"]=="equal_singleton"&&r[:signs]["profit"]=="down"})
examples["rotation_more_marketing_less_skill"]=wrap.call(rot.find{|r|r[:signs]["transfer"]=="up"&&r[:signs]["Z"]=="down"&&r[:signs]["x"]=="up"})
examples["budget_more_payments_less_skill"]=wrap.call(bud.find{|r|r[:signs]["transfer"]=="up"&&r[:signs]["Z"]=="down"})
examples["neutral_skill_gain_surplus_loss"]=wrap.call(primary.find{|r|r[:signs]["Z"]=="up"&&r[:signs]["surplus"]=="down"})

asym=records.select{|r|r[:family].match?(/\Aextension_asym_neutral_to_(flat|weighted|first|gsp)/)}
examples['newcomer_benefits']=wrap.call(asym.find{|r|r[:signs]['N_i']=='up'&&r[:signs]['profit_i']=='up'})
examples['newcomer_loses']=wrap.call(asym.find{|r|r[:signs]['N_i']=='down'})
equal=records.select{|r|r[:family].start_with?('extension_asym_equal_vs_control')}
examples['budget_access_newcomer']=wrap.call(equal.find{|r|r[:signs]['N_i']=='up'&&r[:signs]['profit_i']=='up'})
groups['asym_paid_vs_neutral_all']=stats(asym)
groups['asym_equal_vs_limited_all']=stats(equal)
# Exploratory platform gross-receipt choice, not profit or selected equilibrium.
revenue=[]
p.each_key do |pid|
 %w[blind quality].product(%w[1 3]).each do |q,b|
  ids=[base[[pid,'neutral','blind','0']],base[[pid,'rotation',q,'0']],base[[pid,'flat',q,'1']],*%w[weighted first gsp].map{|m|base[[pid,m,q,b]]}]
  if ids.any?{|i|ctx[i]['count']=='0'}
   revenue<<{physical:pid,rank:q,budget:b,status:'missing',winner:nil};next
  end
  winner=ids.find{|i|(ids-[i]).all?{|j|sign(ctx[j],ctx[i],'transfer')=='up'}}
  if winner
   revenue<<{physical:pid,rank:q,budget:b,status:'strict_winner',winner:winner,mechanism:c[winner]['mechanism'],Z_vs_neutral:sign(ctx[ids[0]],ctx[winner],'Z'),Z_vs_other: (ids-[winner]).map{|j|[j,sign(ctx[j],ctx[winner],'Z')]}}
  else
   revenue<<{physical:pid,rank:q,budget:b,status:'unresolved',winner:nil}
  end
 end
end
rev_summary={n:revenue.size,status:revenue.group_by{|v|v[:status]}.transform_values(&:size),strict_winners:revenue.select{|v|v[:winner]}.group_by{|v|v[:mechanism]}.transform_values(&:size),Z_vs_neutral:revenue.select{|v|v[:winner]}.group_by{|v|v[:Z_vs_neutral]}.transform_values(&:size)}
rev=revenue.find{|v|v[:winner]&&v[:Z_vs_neutral]=='down'}
examples['revenue_winner_less_skill']=rev&&{record:rev,winner:c[rev[:winner]],context:ctx[rev[:winner]],neutral:ctx[base[[rev[:physical],'neutral','blind','0']]]}
File.write("#{out}/revenue-choice.json",JSON.pretty_generate(revenue)+"\n")
# direct best-response style witness (not assumed equilibrium) from exact fixed profile rows
wanted=main.select{|v|paid.include?(v['mechanism'])}.to_h{|v|[v['cell'],true]}
direct={}
last=nil;cache={}
File.open("#{out}/profiles.tsv") do |io|
 h=io.gets.chomp.split("\t")
 io.each_line do |line|
  r=h.zip(line.chomp.split("\t")).to_h;cell=r['cell'];next unless wanted[cell]
  if last!=cell;last=cell;cache={};end
  i,j=r.values_at('i','j');cache[[i,j]]=r
  a=ac[[cell,'1',i]];next if a['bid']=='0'
  before=cache[[(i.to_i/10*10).to_s,j]];raise 'abstain row missing' unless before
  gain=Rational(r['i_profit'])>Rational(before['i_profit'])
  z0=Rational(before['i_Z'])+Rational(before['j_Z']);z1=Rational(r['i_Z'])+Rational(r['j_Z'])
  if gain
   key=z1<z0 ? 'bid_profit_up_marketZ_down' : (z1>z0 ? 'bid_profit_up_marketZ_up' : 'bid_profit_up_marketZ_equal')
   direct[key]||={cell:c[cell],physical:p[c[cell]['physical']],baseline:before,alternative:r,action:a}
  end
 end
end
summary={counts:{physical:p.size,cells:c.size,main:main.size,paired:records.size,ordered_equilibria:ctx.values.sum{|v|v['count'].to_i}},no_pure:no_pure,groups:groups,fixed:fixed,revenue_exploratory:rev_summary,examples:examples,direct:direct}
File.write("#{out}/summary.json",JSON.pretty_generate(summary)+"\n")
puts "ANALYSIS_PASS #{records.size} paired comparisons, #{groups.size} groups, #{examples.values.compact.size} equilibrium witnesses, #{direct.size} fixed witnesses, #{revenue.size} exploratory settings"
