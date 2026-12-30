require 'json'
out=ARGV.fetch(0)
def rows(out,n)
 f=File.open("#{out}/#{n}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
end
c=rows(out,'cells').to_h{|a|[a['cell'],a]};ctx=rows(out,'contexts').to_h{|a|[a['cell'],a]}
a=rows(out,'actions').to_h{|v|[[v['cell'],v['player'],v['action']],v]}
s=rows(out,'services').to_h{|v|[v['service'],v]}
summary=JSON.parse(File.read("#{out}/summary.json"))
pairs=rows(out,'paired');fixed=rows(out,'fixed-bid')
# all range classifications from raw exact extrema using independent interval inequalities
def sign(a,b,m)
 return 'missing' if a['count']=='0'||b['count']=='0'
 x,y=[a,b].map{|v|v.values_at("#{m}_min","#{m}_max").map{|q|Rational(q)}}
 return 'up' if y.min>x.max
 return 'down' if y.max<x.min
 return 'equal_singleton' if (x+y).uniq.size==1
 'overlap_or_touch'
end
pairs.each do |v|
 aa,bb=ctx.fetch(v['from']),ctx.fetch(v['to'])
 v.keys.drop(3).each{|k|abort "pair sign #{v['family']} #{k}" unless sign(aa,bb,k)==v[k]}
end
# verify denominator and each grouped primary sign/joint count using independently classified paired rows
fams={
 'main_paid_vs_neutral_all'=>pairs.select{|v|v['family'].match?(/\Amain_neutral_to_(flat|weighted|first|gsp)_/)},
 'main_paid_vs_rotation_all'=>pairs.select{|v|v['family'].start_with?('main_rotation_to_')},
 'main_score_paid_all'=>pairs.select{|v|v['family'].match?(/\Amain_score_(flat|weighted|first|gsp)_/)},
 'main_budget_paid_all'=>pairs.select{|v|v['family'].start_with?('main_budget_')},
 'asym_paid_vs_neutral_all'=>pairs.select{|v|v['family'].match?(/\Aextension_asym_neutral_to_(flat|weighted|first|gsp)/)},
 'asym_equal_vs_limited_all'=>pairs.select{|v|v['family'].start_with?('extension_asym_equal_vs_control')}
}
fams.each do |k,v|
 g=summary['groups'].fetch(k);abort 'group count' unless g['n']==v.size
 v.first.keys.drop(3).each do |m|
  votes=v.group_by{|r|r[m]}.transform_values(&:size)
  abort "group #{k} #{m}" unless votes==g['metrics'][m]
 end
 j=g['joint'];up=v.select{|r|r['transfer']=='up'}
 abort 'joint' unless j['transfer_up_Z_nogain']==up.count{|r|%w[down equal_singleton].include?(r['Z'])}&&j['transfer_up_Z_down']==up.count{|r|r['Z']=='down'}&&j['transfer_up_Z_up']==up.count{|r|r['Z']=='up'}
end
abort 'primary denominator' unless fams.values.map(&:size)==[448,448,224,192,32,24]
fixed.group_by{|r|c[r['cell']]['mechanism']}.merge('all'=>fixed).each do |m,rs|
 t=rs.first.keys.drop(2).to_h{|k|[k,rs.sum{|v|v[k].to_i}]}
 abort 'fixed aggregate' unless t==summary['fixed'][m]
 %w[profit ownZ marketZ transfer].each{|k|abort 'fixed mass' unless %w[down tie up].sum{|v|t["#{k}_#{v}"]}==t['count']}
end
# complete all-zero-bid equivalence to matching neutral profiles, and per-profile proof of payment cap and real cost.
# main and extension neutral controls matched on physics, service menu, asymmetry, trigger, and stress factors.
neus=c.values.select{|v|v['mechanism']=='neutral'}.to_h{|v|[v.values_at('physical','bank'),v['cell']]}
def neutral(neus,v)
 bank=case v['bank'];when 'fine','proxy';'main';when 'asym_equal';'asym';else;v['bank'];end
 neus[[v['physical'],bank]]
end
zero={};n=0;n0=0;ds=(0..3).sum{|t|Rational(9,10)**t}
# The roster always emits neutral before dependent variants, except full-menu and stress within focal after main;
# use two passes to avoid order dependence.
profile_path="#{out}/profiles.tsv"
File.open(profile_path) do |f|
 h=f.gets.chomp.split("\t")
 f.each_line do |l|
  r=h.zip(l.chomp.split("\t")).to_h;v=c.fetch(r['cell']);next unless v['mechanism']=='neutral'
  zero[[r['cell'],r['i'],r['j']]]=r.values_at(*h.drop(3))
 end
end
File.open(profile_path) do |f|
 h=f.gets.chomp.split("\t")
 f.each_line do |l|
  r=h.zip(l.chomp.split("\t")).to_h;v=c.fetch(r['cell']);i,j=r.values_at('i','j')
  v1=a.fetch([r['cell'],'1',i]);v2=a.fetch([r['cell'],'2',j])
  [v1,v2].each_with_index do |av,k|
   pr=k==0 ? 'i' : 'j';b=Rational(av['bid'])
   fee,tr,profit=r.values_at("#{pr}_fee","#{pr}_transfer","#{pr}_profit").map{|x|Rational(x)}
   service=s.fetch(av['service']);x,z=service.values_at('x','z').map{|q|Rational(q)}
   h1=service['mode']=='supervised' ? (1-x)*(1-z)/4 : 0;team=service['mode']=='solo' ? 0 : 1
   real=(2+team+h1+2*x+(b>0 ? Rational(v['admin']) : 0))*ds
   abort 'real cost/payment cap' unless fee-tr-profit==real&&tr>=0&&tr<=b*ds&&tr<=Rational(v[k==0 ? 'budget_i' : 'budget_j'])*ds
   n+=1
  end
  if !%w[neutral rotation].include?(v['mechanism'])&&v1['bid']=='0'&&v2['bid']=='0'
   base=neutral(neus,v);abort 'missing neutral for zero bid' unless base
   abort "zero bid limit #{r['cell']} #{i} #{j}" unless zero.fetch([base,i,j])==r.values_at(*h.drop(3))
   n0+=1
  end
 end
end
abort 'profile count' unless n==1228832
# Independent revenue-choice exploratory check, every candidate pair, no hidden selection.
rv=JSON.parse(File.read("#{out}/revenue-choice.json"))
main=c.values.select{|v|v['bank']=='main'}.to_h{|v|[v.values_at('physical','mechanism','rank','budget_i'),v['cell']]}
rv.each do |v|
 pid,q,b=v.values_at('physical','rank','budget')
 ids=[main[[pid,'neutral','blind','0']],main[[pid,'rotation',q,'0']],main[[pid,'flat',q,'1']],*%w[weighted first gsp].map{|m|main[[pid,m,q,b]]}]
 if ids.any?{|i|ctx[i]['count']=='0'}
  abort 'revenue missing' unless v['status']=='missing'
 else
  wins=ids.select{|i|(ids-[i]).all?{|j|Rational(ctx[i]['transfer_min'])>Rational(ctx[j]['transfer_max'])}}
  abort 'revenue selection' unless wins.size<=1&&v['winner']==wins.first&&v['status']==(wins.empty? ? 'unresolved' : 'strict_winner')
  abort 'revenue skill sign' if v['winner']&&v['Z_vs_neutral']!=sign(ctx[ids[0]],ctx[v['winner']],'Z')
 end
end
puts "CHALLENGE_PASS #{pairs.size} paired rows x26 exact range signs, 6 main/asym group aggregates, 5 fixed aggregates, #{n} individual resource/budget identities, #{n0} all-zero bid exact neutral profiles, #{rv.size} exploratory gross-receipt choices"
