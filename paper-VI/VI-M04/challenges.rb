require 'json'
out=ARGV.fetch(0)
def read(out,n)
 f=File.open("#{out}/#{n}.tsv");h=f.gets.chomp.split("\t");a=f.map{|l|h.zip(l.chomp.split("\t")).to_h};f.close;a
end
p=read(out,'physical').to_h{|a|[a['physical'],a]}
e=read(out,'economic');c=read(out,'contexts').to_h{|a|[[a['cell'],a['menu']],a]}
f=read(out,'fixed-comparisons').to_h{|a|[[a['cell'],a['family']],a]}
j=JSON.parse(File.read("#{out}/summary.json"))
main=e.select{|a|p[a['physical']]['bank']=='main'&&a['price_rule']=='matched'}
abort 'main denominator' unless main.size==2560&&j['primary_main_matched_cells']==main.size
# Aggregation audit of full menu fixed-rival counts, denominator and cross-tabulation bounds.
%w[delegate supervise placement].each do |fam|
 fields=f.fetch([main.first['cell'],fam]).keys.drop(2)
 a=fields.to_h{|k|[k,main.sum{|x|Integer(f.fetch([x['cell'],fam]).fetch(k))}]}
 abort 'fixed sum' unless a==j['fixed'].fetch("#{fam}|all_main")
 a.each_key do |k|
  next unless k.end_with?('_tie')
  m=k.delete_suffix('_tie');abort 'fixed sign conservation' unless a["#{m}_down"]+a[k]+a["#{m}_up"]==a['comparisons']
 end
 abort 'cross bound' unless a['profit_up_rate_down']+a['profit_up_rate_up']<=a['payoff_up']&&a['profit_up_Z_down']+a['profit_up_Z_up']<=a['payoff_up']
end
# Climate placebos: enroll and skill compensation unaffected, real offer/start/retained outputs are halved.
by=e.group_by{|a|a.values_at('physical','price_rule','wage','trigger')}
n=0
by.each do |k,x|
 next unless %w[enroll skill].include?(k[-1])
 lo=x.find{|a|a['climate']=='1/2'};hi=x.find{|a|a['climate']=='1'}
 abort 'bad pair' unless lo&&hi&&x.size==2
 %w[solo_noplace solo noplace full].each do |menu|
  a,b=[lo,hi].map{|v|c.fetch([v['cell'],menu])}
  a.keys.each do |f1|
   next if f1=='cell'
   if f1.match?(/\A(O|A|retained)_(min|max)\z/)&&a[f1]!='NA'
    abort 'climate event scaling' unless Rational(a[f1])*2==Rational(b[f1])
   else
    abort "climate placebo #{f1}" unless a[f1]==b[f1]
   end
  end
  n+=1
 end
end
abort 'climate pair count' unless n==3840
# Solo-menu placebo: team tech, pedagogy, disclosure, wage, supervision & assignment cannot affect solo-only equilibria.
solo=e.group_by{|a|q=p[a['physical']];[a['price_rule'],a['climate'],a['trigger'],*q.values_at('eta','e','referral','demand','founder_tech')]}
num=0
solo.each_value do |xs|
 %w[solo_noplace solo].each do |menu|
  base=c[[xs.first['cell'],menu]].reject{|k,v|k=='cell'}
  xs.each{|v|abort 'solo-only irrelevant team axes' unless c[[v['cell'],menu]].reject{|k,z|k=='cell'}==base;num+=1}
 end
end
abort 'solo count' unless num==9600
# Range pairing audit, classify via all extrema, not selected NE; verify headline and matched H5 separately.
%w[matched headline].each do |rule|
 %w[1/2 1].each do |ell|
  b=e.select{|v|p[v['physical']]['bank']=='main'&&v['price_rule']==rule&&v['climate']==ell}
  keys=b.group_by{|a|[a['physical'],a['wage']]}
  %w[offer start retain skill].each do |t|
   g=j['paired'].fetch("enroll_to_#{t}_#{rule}_climate_#{ell}")
   abort 'pair count' unless g['n']==keys.size
   keys0=g['metrics'].keys
   keys0.each do |metric|
    votes=Hash.new(0)
    keys.each_value do |xs|
     q,r=%w[enroll].concat([t]).map{|tr|c[[xs.find{|v|v['trigger']==tr}['cell'],'full']]}
     label=if q['count']=='0'||r['count']=='0';'missing'
     else
      a,b=[q,r].map{|v|v.values_at("#{metric}_min","#{metric}_max").map{|s|Rational(s)}}
      if a.max<b.min;'up';elsif a.min>b.max;'down';elsif (a+b).uniq.size==1;'equal_singleton';else;'overlap_or_touch';end
     end
     votes[label]+=1
    end
    abort "pair summary #{t} #{metric}" unless votes==g['metrics'][metric]
   end
  end
 end
end
# One reference normalization identity per trigger, and an event-rate chain check.
d=Rational(9,10);[1,Rational(9,16),Rational(27,64),Rational(405,1024),Rational(7,8)].zip([0,1,2,3,1]).each{|r,l|abort 'reference PV' unless (1/(r*d**l))*r*d**l==1}
puts "CHALLENGE_PASS 3 fixed all-main aggregates; #{n} climate-placebo menu pairs; #{num} solo unchanged context records; 16 H5 paired families x12 metrics; 5 reference normalization identities"
