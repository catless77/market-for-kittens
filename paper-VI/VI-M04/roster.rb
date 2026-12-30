require 'json'
d=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')))
out=ARGV.fetch(0)
keys=d['physical_axes'].keys
main=[];phys=[];n=0
d['physical_axes'].values.first.product(*d['physical_axes'].values.drop(1)).each do |v|
 n+=1;id=format('%04d',n);main<<[id,v];phys<<[id,'main','-',*v,1,4,'proportional']
end
raise 'main count' unless n==128
main.each do |id,v|
 r=keys.zip(v).to_h
 next unless r['referral']=='quality'&&r['demand']=='constant'
 [['founder','3/4',4,'proportional'],['supervision',1,0,'proportional'],['assignment',1,4,'founder_first']].each do |b,*t|
  n+=1;phys<<[format('%04d',n),b,id,*v,*t]
 end
end
raise 'physical count' unless n==224
File.open("#{out}/physical.tsv",'w'){|f|f.puts (['physical','bank','parent']+keys+%w[founder_tech supervision_efficacy assignment]).join("\t");phys.each{|v|f.puts v.join("\t")}}
acts=[]
%w[0 1/2 1].each do |x|
 (x=='1' ? ['0'] : %w[0 1/2]).each do |z|
  (x=='1' ? %w[solo team] : %w[solo team supervised]).each{|m|acts<<[acts.size,x,z,m]}
 end
end
raise 'menus' unless acts.size==14&&d['menus']['solo']==acts.select{|v|v[3]=='solo'}.map(&:first)&&d['menus']['noplace']==acts.select{|v|v[2]=='0'}.map(&:first)
File.open("#{out}/actions.tsv",'w'){|f|f.puts "action\tx\tz\tmode";acts.each{|v|f.puts v.join("\t")}}
n=0
File.open("#{out}/economic.tsv",'w') do |f|
 f.puts %w[cell physical price_rule wage climate trigger].join("\t")
 phys.each do |v|
  d['economic_axes'].values.first.product(*d['economic_axes'].values.drop(1)).each do |w,c,t|
   n+=1;f.puts [format('%04d',n),v[0],'matched',w,c,t].join("\t")
  end
 end
 phys.take(128).each do |v|
  r=keys.zip(v[3,keys.size]).to_h
  next unless r['referral']=='quality'&&r['demand']=='constant'
  d['economic_axes']['climate'].product(d['economic_axes']['trigger']).each do |c,t|
   n+=1;f.puts [format('%04d',n),v[0],'headline',1,c,t].join("\t")
  end
 end
end
raise 'economic count' unless n==4800
