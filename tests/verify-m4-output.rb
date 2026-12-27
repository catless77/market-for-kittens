require 'csv'
d=ARGV.fetch(0,'results-m4')
def read(d,f);CSV.read("#{d}/#{f}.csv",headers:true,converters: :numeric);end
def ck(x);raise 'assertion failed' unless x;end
r=read(d,'m4_runs'); stress=read(d,'m4_stress_runs')
ck(r.size==2304);ck(stress.size==96)
ck(r.group_by{|x|x['cell_id']}.size==384)
ck(r.group_by{|x|x['cell_id']}.values.all?{|g|g.map{|x|x['seed']}.sort==(270401..270406).to_a})
ts=r.headers.grep(/^enroll_B_/)
[r,stress].each do |tab|
 tab.each do |x|
  ck(x['enrolled']==x['completed']+x['dropouts'])
  ck(x['enrolled']==ts.sum{|t|x[t]})
  ck(x['offers']>=x['starts'] && x['starts']>=0)
  ck((x['postpay_booked']-x['postpay_collected']-x['postpay_unpaid']-x['postpay_cancelled']).abs<1e-5)
  ck((x['terminal_cash']-x['capital_in']-x['mentor_net']).abs<1e-5)
  ck(x['entries']<=6 && x['exits']<=2+x['entries'])
  ck(x['enrollment_hhi']>=0 && x['enrollment_hhi']<=1)
 end
end
ck(r.select{|x|x['paid_weight']==0}.all?{|x|x['total_bids']==0})
ck(ts.all?{|t|r.sum{|x|x[t]}>0})
metrics=read(d,'m4_cell_summary').map{|x|x['metric']}.uniq
ck(metrics.size==18)
ck(read(d,'m4_cell_summary').size==6912);ck(read(d,'m4_sensitivity').size==144);ck(read(d,'m4_stress_summary').size==288)
factors=%w[world_id policy_id paid_weight adaptive capital start_lag collection entry_open]
%w[adaptive delay entry paid].zip(%w[adaptive start_lag entry_open paid_weight]).each do |file,factor|
 others=factors-[factor];groups=r.group_by{|x|others.map{|k|x[k]}}
 p=read(d,"m4_paired_#{file}");ck(p.size==3456)
 p.each do |x|
  k=others.map{|a|x[a]}; g=groups[k];ck(g.size==12)
  a,b=g.group_by{|y|y[factor]}.sort.map{|_,v|v.sort_by{|y|y['seed']}}
  delta=a.zip(b).map{|lo,hi|hi[x['metric']]-lo[x['metric']]}
  m=delta.sum/6.0;se=Math.sqrt(delta.sum{|v|(v-m)**2}/5.0/6.0)
  ck((m-x['mean']).abs<1e-5 && (se-x['mcse']).abs<1e-5)
  ck(m==0) if file=='adaptive' && x['paid_weight']==0
 end
 puts "#{file}: verified #{p.size} means/MCSE"
 %w[mentor_net light_minus_intensive_net entries exits funding_gap postpay_collected cash_denied].each do |metric|
  v=p.select{|x|x['metric']==metric}.map{|x|x['mean']}
  puts "  #{metric}: min=#{v.min.round(2)} max=#{v.max.round(2)} positive=#{v.count{|x|x>1e-8}} negative=#{v.count{|x|x < -1e-8}}"
 end
end
%w[enrolled offers starts entries exits funding_gap mentor_net postpay_collected postpay_unpaid postpay_cancelled late_postpay enrollment_hhi cash_denied].each do |k|
 a=r.map{|x|x[k]}; puts "#{k}: #{a.min.round(2)} .. #{a.max.round(2)}"
end
s=read(d,'m4_sensitivity')
%w[mentor_net cash_denied exits entries enrollment_hhi funding_gap postpay_collected].each do |k|
 x=s.select{|y|y['outcome']==k}.max_by{|y|y['total_order']};p [k,x['factor'],x['total_order']]
end
puts 'PASS: independent raw panel and paired contrast arithmetic'
