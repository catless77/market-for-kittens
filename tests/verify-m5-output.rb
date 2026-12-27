# Independent output arithmetic. No R/model code imported.
require 'csv'
dir = ARGV.fetch(0, 'results-m5')
read = ->(name) { CSV.read(File.join(dir,name), headers: true).map(&:to_h) }
count=0
chk = ->(ok,label) { count+=1; abort("FAIL M5 output: #{label}") unless ok }
n = ->(row,key) { Float(row.fetch(key)) }
near = ->(a,b) { (a-b).abs <= 1e-7 * [1.0,a.abs,b.abs].max }
grid=read.call('factorial_grid.csv'); stress=read.call('stress_grid.csv')
raw=read.call('factorial_raw.csv'); sr=read.call('stress_raw.csv')
cov=read.call('coverage.csv'); obs=read.call('m5-roster-observed.csv')
reg=read.call('tariff_register.csv'); nom=read.call('nominal_all_tariffs.csv')
source=read.call('source_coverage.csv')
chk.call(grid.size==96 && stress.size==10,'scenario counts')
chk.call(reg.size==117 && reg.map{|r|r['tariff_id']}.uniq.size==117,'tariff register')
chk.call(reg.map{|r|r['tariff_id']}.sort==nom.map{|r|r['tariff_id']}.uniq.sort,'nominal coverage')
chk.call(source.size==25 && source.sum{|r|n.call(r,'tariff_rows')}==117,'source coverage')
chk.call(obs.size==171 && obs.count{|r|r['external_link_displayed']=='yes'}==29,'observed roster')
chk.call(raw.size==5760 && sr.size==600,'complete replay')
chk.call(raw.map{|r|r.values_at('cell','seed','market')}.uniq.size==raw.size,'raw unique keys')
chk.call(sr.map{|r|r.values_at('cell','seed','market')}.uniq.size==sr.size,'stress unique keys')
check_raw = ->(rs,gs) {
  by=gs.to_h{|g|[g['cell'],g]}
  coverage=cov.to_h{|c|[c.values_at('market','evidence'),c]}
  rs.each do |r|
    g=by.fetch(r['cell']); c=coverage.fetch([r['market'],g['evidence']]); v=->(k){n.call(r,k)}
    chk.call(r['currency']=='RUB' && r['interpretation']=='SYNTHETIC_CONDITIONAL_NOT_PLATFORM_ESTIMATE','monetary scope')
    chk.call(v.call('roster_slots')==n.call(c,'roster_count') && v.call('known_slots')==n.call(c,'known_menu_slots'),'denominator join')
    chk.call(v.call('active_slots')==[(v.call('roster_slots')*n.call(g,'activity')).floor,1].max,'active roster')
    chk.call(v.call('leads')==v.call('active_slots')*n.call(g,'intake')*2,'lead conservation')
    chk.call(v.call('placed')<=v.call('completed') && v.call('completed')<=v.call('enrolled') && v.call('enrolled')<=v.call('leads'),'funnel')
    chk.call(v.call('offers')<=v.call('monthly_offer_cap')*24 && v.call('placed')<=v.call('offers'),'offers')
    chk.call(v.call('enrolled_imputed')<=v.call('enrolled') && v.call('placed_imputed')<=v.call('placed'),'imputed subset')
    chk.call(v.call('collected_post')<=v.call('assessed_post')+1e-6,'collection')
    chk.call(near.call(v.call('gross'),v.call('upfront')+v.call('recurring')+v.call('collected_post')),'cash')
    chk.call(near.call(v.call('collected_post'),v.call('post_collected_intake')+v.call('post_collected_tail')),'timing')
    chk.call(near.call(v.call('royalty_cash'),v.call('gross')*n.call(g,'royalty')),'royalty')
    chk.call(near.call(v.call('contribution'),v.call('gross')-v.call('royalty_cash')-v.call('delivery')),'contribution')
    chk.call(v.call('total_scheduled')==v.call('attempted_installments')+v.call('pending_installments')+v.call('cancelled_installments'),'schedule conservation')
  end
}
check_raw.call(raw,grid); check_raw.call(sr,stress)
metric=->(r,key) do
  v=->(k){n.call(r,k)}
  case key
  when 'placement_fraction' then v.call('enrolled').zero? ? nil : v.call('placed')/v.call('enrolled')
  when 'gross_per_enrolled' then v.call('enrolled').zero? ? nil : v.call('gross')/v.call('enrolled')
  when 'post_per_enrolled' then v.call('enrolled').zero? ? nil : v.call('collected_post')/v.call('enrolled')
  when 'contribution_per_active' then v.call('contribution')/v.call('active_slots')
  else v.call(key)
  end
end
check_summary=->(rs,name) do
  groups=rs.group_by{|r|r.values_at('cell','market')}
  summary=read.call(name)
  chk.call(summary.size==groups.size*8,'summary coverage')
  summary.each do |r|
    vs=groups.fetch(r.values_at('cell','market')).map{|z|metric.call(z,r['metric'])}.compact
    chk.call(vs.size==n.call(r,'n'),'metric n')
    if vs.empty?
      chk.call(r['mean'].nil? && r['mcse'].nil?,'undefined denominator')
    else
      mean=vs.sum/vs.size
      chk.call(near.call(mean,n.call(r,'mean')),'mean')
      if vs.size>1
        mcse=Math.sqrt(vs.sum{|v|(v-mean)**2}/(vs.size-1)/vs.size)
        chk.call(near.call(mcse,n.call(r,'mcse')),'MCSE')
      end
    end
  end
  summary
end
sm=check_summary.call(raw,'factorial_summary.csv')
check_summary.call(sr,'stress_summary.csv')
env=read.call('finite_grid_envelope.csv'); groups=sm.group_by{|r|r.values_at('market','metric')}
chk.call(env.size==groups.size,'envelope coverage')
env.each do |r|
  a=groups.fetch(r.values_at('market','metric')).reject{|z|z['mean'].nil?}
  vals=a.map{|z|n.call(z,'mean')}
  chk.call(near.call(vals.min,n.call(r,'min')) && near.call(vals.max,n.call(r,'max')),'finite grid bounds')
  chk.call(n.call(r,'cells')==a.size,'cell count')
  chk.call(near.call(n.call(a.find{|z|z['cell']==r['min_cell']},'mean'),vals.min),'min witness')
  chk.call(near.call(n.call(a.find{|z|z['cell']==r['max_cell']},'mean'),vals.max),'max witness')
end
pairs=read.call('missingness_paired_contrasts.csv')
by=raw.to_h{|r|[r.values_at('cell','seed','market'),r]}
chk.call(pairs.size==1920,'paired contrast coverage')
pairs.each do |p|
  a=by.fetch(p.values_at('cell_cheap','seed','market'))
  b=by.fetch(p.values_at('cell_expensive','seed','market'))
  ['enrolled','placed','gross','contribution','collected_post'].each do |v|
    chk.call(near.call(n.call(b,v)-n.call(a,v),n.call(p,'delta_'+v)),'paired delta')
  end
end
factors=%w[missing salary_scale demand payment evidence activity]
variance=->(vs) { mu=vs.sum/vs.size; vs.sum{|v|(v-mu)**2}/vs.size }
si=read.call('finite_design_sensitivity.csv')
chk.call(si.size==480,'sensitivity coverage')
si.each do |r|
  a=groups.fetch(r.values_at('market','metric'))
  factor=r.fetch('factor')
  if a.any?{|z|z['mean'].nil?}
    chk.call(r['status']=='undefined_incomplete' && r['first_order'].nil?,'incomplete sensitivity')
    next
  end
  vals=a.map{|z|n.call(z,'mean')}
  var=variance.call(vals)
  chk.call(near.call(var,n.call(r,'design_variance')),'design variance')
  if var.zero?
    chk.call(r['status']=='undefined_constant' && r['total_order'].nil?,'constant sensitivity')
    next
  end
  component=->(keys) do
    means=a.group_by{|z|z.values_at(*keys)}.values.map{|zs|zs.sum{|z|n.call(z,'mean')}/zs.size}
    variance.call(means)/var
  end
  chk.call(near.call(component.call([factor]),n.call(r,'first_order')),'first order')
  chk.call(near.call(1-component.call(factors-[factor]),n.call(r,'total_order')),'total order')
end
cs=read.call('missingness_contrast_summary.csv')
pg=pairs.group_by{|p|p.values_at('market','cell_cheap','cell_expensive')}
chk.call(cs.size==pg.size*5,'contrast summary coverage')
cs.each do |r|
  a=pg.fetch(r.values_at('market','cell_cheap','cell_expensive'))
  vals=a.map{|z|n.call(z,r['metric'])}
  avg=vals.sum/vals.size
  mce=Math.sqrt(vals.sum{|v|(v-avg)**2}/(vals.size-1)/vals.size)
  chk.call(n.call(r,'n')==vals.size && near.call(avg,n.call(r,'mean')) && near.call(mce,n.call(r,'mcse')),'contrast mean and MCSE')
end
puts "PASS: #{count} independent M5 output arithmetic and coverage assertions"
