require 'json'
d=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')))
keys=d['main_axes'].keys
h=%w[cell bank parent]+keys+%w[novelty carry paid p_ready_increment]
puts h.join("\t")
axes=keys.map{|k|d['main_axes'][k]}
main=[];n=0
axes.first.product(*axes.drop(1)).each do |v|
 n+=1;id=format('%04d',n);main<<[id,v]
 puts ([id,'main','-']+v+['1','3/4',0,0]).join("\t")
end
raise 'main count' unless n==1024
main.each do |id,v|
 r=keys.zip(v).to_h
 next unless r['reach']=='open'&&r['seed']=='zero'
 [%w[novelty 1/2 3/4 0 0],%w[carry 1 0 0 0],%w[paid 1 3/4 2 0]].each do |b,*t|
  n+=1;puts ([format('%04d',n),b,id]+v+t).join("\t")
 end
end
raise 'extension count' unless n==1792
main.each do |id,v|
 r=keys.zip(v).to_h
 next unless r['tech']=='volume'&&r['negative']=='0'&&r['reach']=='open'&&r['seed']=='zero'
 n+=1;puts ([format('%04d',n),'isolated',id]+v+['1','3/4',0,1]).join("\t")
end
raise 'total count' unless n==1824
