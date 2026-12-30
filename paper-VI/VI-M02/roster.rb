require 'json'
d=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')))
keys=d.fetch('axis_order')
axes=keys.map{|k|d['axes'].fetch(k)}
abort 'unexpected support' unless axes.map(&:length).inject(:*)==576
puts (['cell']+keys).join("\t")
axes[0].product(*axes.drop(1)).each_with_index{|v,i|puts ([format('%04d',i+1)]+v).join("\t")}
