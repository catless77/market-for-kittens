# Optional independent, non-R verifier of all nominal scenario rows.
require 'csv'
path=ARGV.fetch(0,'results-m4-wave2')
def read(path,name)
  CSV.read(File.join(path,name+'.csv'),headers:true,converters: :numeric, nil_value: nil).map(&:to_h)
end
def ck(ok)
  raise 'wave2 independent verification failed' unless ok
end
def num(row,key)
  v=row.fetch(key)
  v=='NA' ? nil : v
end
tariffs=read(path,'m4-wave2-tariffs')
scenarios=read(path,'nominal_scenarios')
excluded=read(path,'excluded_tariffs')
ck(tariffs.size==69 && scenarios.size==188 && excluded.size==8)
expected=tariffs.select{|t|%w[advertised dated_offer].include?(t['status'])}
ck(expected.size==61)
ck(excluded.map{|t|t['tariff_id']}.sort==(tariffs-expected).map{|t|t['tariff_id']}.sort)
groups=scenarios.group_by{|r|r.fetch('tariff_id')}
ck(groups.keys.sort==expected.map{|r|r['tariff_id']}.sort)
expected.each do |t|
  id=t['tariff_id'];kind=t['postpay_kind'];cur=t['fee_currency']
  salaries=kind=='none' ? [nil] : cur=='RUB' ? [200000,300000,400000] : [4000,6000,8000]
  prior=kind=='salary_delta_multiple' ? [100000,200000,300000] : [nil]
  months=num(t,'recurring_months') || [3,6]
  months=[months] unless months.is_a?(Array)
  keys=groups[id].map{|s|%w[salary_base prior_salary fee_months].map{|k|num(s,k)}}
  want=salaries.product(prior,months); ck(keys.size==want.size && keys.size==keys.uniq.size && keys.all?{|k|want.any?{|w|w==k}})
  groups[id].each do |r|
    # Compare R output against original tariff fields, not just self-consistency.
    t.each{|k,v|ck(num(t,k)==num(r,k))}
    salary=num(r,'salary_base');old=num(r,'prior_salary')
    base=case kind
         when 'none' then 0
         when 'salary_delta_multiple' then [0,salary-old].max
         else salary
         end
    upfront=t['upfront']+t['recurring_fee']*r['fee_months']
    postpay=base*t['total_multiple']
    ck((r['nominal_noncontingent']-upfront).abs<1e-6)
    ck((r['nominal_contingent']-postpay).abs<1e-6)
    ck((r['nominal_total']-upfront-postpay).abs<1e-6)
  end
end
# Independent transcription witness for all 20 Go/systems analysis offer rows.
opt=[2,1.65,1.35,1,0.9,0.8,0.7,0.6,0.5]
ind=[1.5,1.4,1.3,1.2,1.1,1,0.9,0.8,0.7,0.6,0.5]
[[opt,70000,'W2-NO'],[ind,150000,'W2-NI']].each do |vals,first,prefix|
  r=tariffs.select{|t|t['tariff_id'].start_with?(prefix)}.sort_by{|t|t['upfront']}
  ck(r.map{|t|t['upfront']}==vals.each_index.map{|i|first+10000*i})
  ck(r.map{|t|t['total_multiple']}==vals)
  r.zip(vals).each do |t,m|
    remaining=(m*100).round
    rates=[]
    while remaining>0
      rates << [remaining,50].min/100.0
      remaining-=50
    end
    ck(t['rate_schedule'].to_s.split(';').map(&:to_f)==rates)
  end
end
puts 'PASS: independently verified 188 nominal scenarios, all 8 exclusions, and all 20 dated salary schedules.'
