require 'json'
out=ARGV.fetch(0)
def table(out,n)
 f=File.open("#{out}/#{n}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
end
p=table(out,'physical').to_h{|a|[a['physical'],a]}
e=table(out,'economic').to_h{|a|[a['cell'],a]}
c=table(out,'contexts').to_h{|a|[[a['cell'],a['menu']],a]}
f=table(out,'fixed-comparisons').to_h{|a|[[a['cell'],a['family']],a]}
w=table(out,'fixed-witnesses')
main=e.values.select{|a|p[a['physical']]['bank']=='main'&&a['price_rule']=='matched'}
def compare(a,b,metric)
 return 'missing' if a['count']=='0'||b['count']=='0'
 al,ah,bl,bh=[a["#{metric}_min"],a["#{metric}_max"],b["#{metric}_min"],b["#{metric}_max"]].map{|x|Rational(x)}
 return 'up' if bl>ah
 return 'down' if bh<al
 return 'equal_singleton' if al==ah&&ah==bl&&bl==bh
 'overlap_or_touch'
end
metrics=%w[placement delegation N Z skill_rate O A retained owner_used team_used profit reserve]
def paired(pairs,metrics)
 {n:pairs.size,metrics:metrics.to_h{|m|[m,pairs.map{|a,b|compare(a,b,m)}.tally]},joint:{placement_up_Z_down:pairs.count{|a,b|compare(a,b,"placement")=="up"&&compare(a,b,"Z")=="down"},placement_up_rate_down:pairs.count{|a,b|compare(a,b,"placement")=="up"&&compare(a,b,"skill_rate")=="down"},profit_up_Z_down:pairs.count{|a,b|compare(a,b,"profit")=="up"&&compare(a,b,"Z")=="down"}}}
end
# Ruby 2.6 has no Enumerable#tally, use local implementation
unless [].respond_to?(:tally)
 module Enumerable
  def tally;each_with_object(Hash.new(0)){|v,h|h[v]+=1};end
 end
end
groups={}
groups['full_vs_solo_main']=paired(main.map{|a|[c[[a['cell'],'solo']],c[[a['cell'],'full']]]},metrics)
groups['full_vs_noplace_main']=paired(main.map{|a|[c[[a['cell'],'noplace']],c[[a['cell'],'full']]]},metrics)
index=e.values.to_h{|a|[[a['physical'],a['price_rule'],a['wage'],a['climate'],a['trigger']],a['cell']]}
def pair_context(c,idx,a,other,menu='full')
 [c[[a['cell'],menu]],c[[idx.fetch(other),menu]]]
end
%w[matched headline].each do |rule|
 bank=e.values.select{|a|a['price_rule']==rule&&p[a['physical']]['bank']=='main'}
 %w[1/2 1].each do |cl|
  %w[offer start retain skill].each do |tr|
   es=bank.select{|a|a['climate']==cl&&a['trigger']=='enroll'}
   ps=es.map{|a|pair_context(c,index,a,[a['physical'],rule,a['wage'],cl,tr])}
   groups["enroll_to_#{tr}_#{rule}_climate_#{cl}"]=paired(ps,metrics)
  end
 end
end
# exogenous changes, same trigger, climate, price, all other axes
pkeys=%w[eta e tech ped disclosure referral demand founder_tech supervision_efficacy assignment]
pin=p.values.select{|a|a['bank']=='main'}.to_h{|a|[pkeys.map{|k|a[k]},a['physical']]}
{'tech'=>%w[1/4 1],'ped'=>%w[1/4 3/4],'disclosure'=>%w[founder_proxy mix_visible]}.each do |k,(lo,hi)|
 es=main.select{|a|p[a['physical']][k]==lo}
 ps=es.map do |a|
  v=p[a['physical']].merge(k=>hi);pid=pin.fetch(pkeys.map{|j|v[j]})
  pair_context(c,index,a,[pid,'matched',a['wage'],a['climate'],a['trigger']])
 end
 groups["#{k}_#{lo}_to_#{hi}"]=paired(ps,metrics)
end
groups['wage_1_to_4']=paired(main.select{|a|a['wage']=='1'}.map{|a|pair_context(c,index,a,[a['physical'],'matched','4',a['climate'],a['trigger']])},metrics)
groups['climate_1_to_half']=paired(main.select{|a|a['climate']=='1'}.map{|a|pair_context(c,index,a,[a['physical'],'matched',a['wage'],'1/2',a['trigger']])},metrics)
%w[founder supervision assignment].each do |bn|
 es=e.values.select{|a|p[a['physical']]['bank']==bn}
 ps=es.map{|a|[c[[index.fetch([p[a['physical']]['parent'],'matched',a['wage'],a['climate'],a['trigger']]),'full']],c[[a['cell'],'full']]]}
 groups["parent_to_#{bn}"]=paired(ps,metrics)
end
fixed={}
%w[delegate supervise placement].each do |fam|
 main.group_by{|a|[p[a['physical']]['tech'],p[a['physical']]['ped'],a['trigger']]}.each do |g,es|
  files=es.map{|a|f[[a['cell'],fam]]}
  fixed[[fam,*g].join('|')]=files.first.keys.drop(2).to_h{|k|[k,files.sum{|r|r[k].to_i}]}
 end
 files=main.map{|a|f[[a['cell'],fam]]}
 fixed["#{fam}|all_main"]=files.first.keys.drop(2).to_h{|k|[k,files.sum{|r|r[k].to_i}]}
end
funding={}
main.group_by{|a|a['trigger']}.each do |tr,es|
 rs=es.map{|a|c[[a['cell'],'full']]}
 funding[tr]={cells:rs.size,no_pure:rs.count{|r|r['count']=='0'},profiles:rs.sum{|r|r['count'].to_i},
 all8:rs.count{|r|r['count']!='0'&&r['count']==r['funded8']},any8:rs.count{|r|r['funded8'].to_i>0},all24:rs.count{|r|r['count']!='0'&&r['count']==r['funded24']},any24:rs.count{|r|r['funded24'].to_i>0},reserve_max:rs.reject{|r|r['count']=='0'}.map{|r|Rational(r['reserve_max'])}.max.to_s}
end
# Witnesses selected deterministically after observing outcomes; full fixed-sign ledger remains available.
def rat(a,k);Rational(a.fetch(k));end
def with_context(row,e,p)
 row&&{row:row,economic:e[row['cell']],physical:p[e[row['cell']]['physical']]}
end
examples={}
main_ids=main.map{|a|a['cell']}.to_h{|i|[i,true]}
eligible=w.select{|r|main_ids[r['cell']]}
{'low_team_both_harm'=>->(r){r['family']=='delegate'&&e[r['cell']]['trigger']=='enroll'&&p[e[r['cell']]['physical']]['tech']=='1/4'&&rat(r,'payoff_after')>rat(r,'payoff_before')&&rat(r,'payoff_after')>0&&rat(r,'Z_after')<rat(r,'Z_before')&&rat(r,'rate_after')<rat(r,'rate_before')},
 'high_team_both_gain'=>->(r){r['family']=='delegate'&&e[r['cell']]['trigger']=='enroll'&&p[e[r['cell']]['physical']]['tech']=='1'&&rat(r,'payoff_after')>rat(r,'payoff_before')&&rat(r,'payoff_after')>0&&rat(r,'Z_after')>rat(r,'Z_before')&&rat(r,'rate_after')>rat(r,'rate_before')},
 'placement_tradeoff'=>->(r){r['family']=='placement'&&e[r['cell']]['trigger']=='offer'&&rat(r,'payoff_after')>rat(r,'payoff_before')&&rat(r,'payoff_after')>0&&rat(r,'Z_after')<rat(r,'Z_before')&&rat(r,'O_after')>rat(r,'O_before')},
 'supervise_both_gain'=>->(r){r['family']=='supervise'&&rat(r,'payoff_after')>rat(r,'payoff_before')&&rat(r,'Z_after')>rat(r,'Z_before')&&rat(r,'rate_after')>rat(r,'rate_before')}
}.each{|k,fn|examples[k]=with_context(eligible.find(&fn),e,p)}
# Full-equilibrium strict placement gain with total skill loss vs enrollment, if present.
%w[offer start retain skill].each do |tr|
 a=main.select{|v|v['trigger']=='enroll'}.find do |v|
  aa,bb=pair_context(c,index,v,[v['physical'],'matched',v['wage'],v['climate'],tr])
  compare(aa,bb,'placement')=='up'&&compare(aa,bb,'Z')=='down'
 end
 examples["enroll_to_#{tr}_tradeoff"]=a&&{economic:a,physical:p[a['physical']],baseline:c[[a['cell'],'full']],alternative:c[[index.fetch([a['physical'],'matched',a['wage'],a['climate'],tr]),'full']]}
end
outdata={primary_main_matched_cells:main.size,paired:groups,fixed:fixed,funding:funding,examples:examples}
File.write("#{out}/summary.json",JSON.pretty_generate(outdata)+"\n")
puts "ANALYSIS_PASS #{groups.size} paired families; #{fixed.size} fixed strata; #{examples.values.compact.size} witnesses"
