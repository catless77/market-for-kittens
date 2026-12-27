# Independent reproduction from M5 raw records and configuration, without importing R.
# Enumerates feasible vertices of separate parameter blocks; their extrema add.
require 'csv'
require 'digest'
OUT=ARGV.fetch(0,'results-m6')
M5=ARGV.fetch(1,'results-m5')
MARK='CONDITIONAL_SYNTHETIC_BOUNDS_NOT_EMPIRICAL_IDENTIFICATION'
SEEDS=(270501..270506).to_a.freeze
PAIRS={'G_W'=>[1,0],'B_W'=>[2,0],'B_G'=>[2,1]}.freeze
CLASSES=%w[W G B].freeze
AXES=%w[fixed post cost loss reference].freeze
M5_AXES=%w[missing salary_scale demand payment evidence activity].freeze
EPS=1e-7
$count=0
def check(ok,label)
  $count+=1
  abort "FAIL M6 independent: #{label}" unless ok
end
def read(name,root=OUT)
  CSV.read(File.join(root,name),headers:true).map(&:to_h)
end
def n(row,key)
  val=row.fetch(key); return nil if val.nil? || val==''
  return Float::INFINITY if val=='Inf'
  return -Float::INFINITY if val=='-Inf'
  Float(val)
end
def close(a,b)
  return true if a==b
  return false if a.nil? || b.nil? || !a.finite? || !b.finite?
  (a-b).abs<=1e-8*[1.0,a.abs,b.abs].max
end
def sign(lo,hi,valid,total)
  return 'undefined' if valid==0 || lo.nil? || hi.nil?
  return 'incomplete' if valid<total
  return 'strict_positive' if lo>EPS
  return 'strict_negative' if hi< -EPS
  return 'tie' if lo.abs<=EPS && hi.abs<=EPS
  return 'weak_positive' if lo>= -EPS
  return 'weak_negative' if hi<=EPS
  'ambiguous'
end
def key(r,fields)
  r.values_at(*fields)
end
def average(xs)
  xs.sum.fdiv(xs.size)
end
def variance(xs)
  return 0.0 if xs.max-xs.min<=1e-12*[1.0,xs.map(&:abs).max].max
  mu=average(xs); xs.sum{|v|(v-mu)**2}.fdiv(xs.size)
end
def vertices(bounds)
  bounds[0].uniq.product(*bounds.drop(1).map(&:uniq))
end
# Enumerate extrema for all pairs and three absolute payoffs for a single parameter block.
def ranges(vs)
  pa=PAIRS.transform_values{|i,j|vs.map{|v|v[i]-v[j]}.minmax}
  ab=(0..2).map{|i|vs.map{|v|v[i]}.minmax}
  [pa,ab]
end
def scaled(range,c)
  a=range[0]*c;b=range[1]*c; a<=b ? [a,b] : [b,a]
end
def combine(*ranges)
  [ranges.sum{|r|r[0]},ranges.sum{|r|r[1]}]
end
# Each M6 world row has already been checked directly against M5 raw.
def box_params(a,g)
  tabs=AXES.to_h{|k|[k,a.fetch(k).fetch(g.fetch(k))]}
  p=tabs.fetch('post'); c=tabs.fetch('cost'); h=tabs.fetch('reference')
  f=ranges(vertices(%w[w g b].map{|k|%w[lo hi].map{|j|n(tabs['fixed'],"#{k}_#{j}")}}))
  loss=ranges(vertices(%w[w g b].map{|k|%w[lo hi].map{|j|n(tabs['loss'],"#{k}_#{j}")}}))
  w=[n(h,'w_cost_lo'),n(h,'w_cost_hi')]
  cost=if c['relation']=='coupled'
    ranges(w.map{|v|[v,v,v]})
  else
    ranges(vertices([w,[n(c,'g_lo'),n(c,'g_hi')],[n(c,'b_lo'),n(c,'b_hi')]]))
  end
  [f,loss,cost,p['relation'],n(p,'local_width'),n(h,'q_width')]
end
def endpoints(z,params)
  return nil unless z[:defined]
  f,loss,cost,relation,width,w_width=params
  q0=z[:q] || 0.0
  wh=[[0.0,q0-w_width].max,[1.0,q0+w_width].min]
  ah=[[0.0,q0-width].max,[1.0,q0+width].min]
  vs=relation=='ordered' ? wh.uniq.flat_map{|w|[[w,0,0],[w,w,0],[w,0,w],[w,w,w]]} : vertices([wh,ah,ah])
  qr=ranges(vs)
  fc=(1-z[:r])*z[:f]; ac=(1-z[:r])*z[:a]
  pc=PAIRS.keys.to_h do |name|
    pre=combine(scaled(f[0][name],fc),scaled(qr[0][name],ac),scaled(cost[0][name],-z[:d]))
    bound=combine(pre,scaled(loss[0][name],-z[:v]))
    need=[0.0,pre[1]].max
    frac=z[:v]>0 ? need/z[:v] : (need>EPS ? Float::INFINITY : 0.0)
    [name,[*bound,need,frac]]
  end
  abs=CLASSES.each_with_index.to_h do |k,i|
    [k,combine(scaled(f[1][i],fc),scaled(qr[1][i],ac),scaled(cost[1][i],-z[:d]),scaled(loss[1][i],-z[:v]))]
  end
  [pc,abs]
end
# Verify provenance, feature ratios, scenario coverage.
receipt=read('m5_input_receipt.csv')
receipt.each do |r|
  file=File.join(M5,r.fetch('file'))
  check(File.size(file)==n(r,'bytes') && Digest::MD5.file(file).hexdigest==r['md5'],'M5 byte receipt')
end
check(receipt.size==11,'receipt count')
grid5=read('m5_factorial_grid.csv').to_h{|r|[r['cell'].to_i,r]}
sg5=read('m5_stress_grid.csv').to_h{|r|[r['cell'].to_i,r]}
check(grid5.size==96 && sg5.size==10,'M5 grid counts')
check(read('m5_factorial_grid.csv')==read('factorial_grid.csv',M5) &&
      read('m5_stress_grid.csv')==read('stress_grid.csv',M5),'M5 grid correspondence')
raw={}
%w[main stress].zip(%w[factorial_raw.csv stress_raw.csv]).each do |scope,file|
  read(file,M5).each{|r|raw[[scope,r['cell'].to_i,r['market'],r['seed'].to_i]]=r}
end
features=read('m5_world_features.csv').map do |r|
  k=[r['scope'],r['cell'].to_i,r['market'],r['seed'].to_i]
  a=raw.delete(k);check(!a.nil?,'M5 world key')
  g=(k[0]=='main' ? grid5 : sg5).fetch(k[1]); den=n(a,'enrolled')
  valid=den>0; stored=r['defined']=='TRUE'
  check(valid==stored&&n(r,'enrolled')==den&&close(n(r,'royalty'),n(g,'royalty'))&&r['interpretation']==MARK,'feature flags')
  values=if valid
    [ (n(a,'upfront')+n(a,'recurring'))/den,n(a,'assessed_post')/den,n(a,'collected_post')/den,n(a,'delivery')/den,n(a,'gross')/den,n(a,'contribution')/den ]
  else Array.new(6)
  end
  %w[F A C D V reference_contribution].zip(values).each{|name,v|check(close(n(r,name),v),'M5 feature arithmetic')}
  q=valid&&values[1]>0 ? values[2]/values[1] : nil
  check(close(n(r,'q0'),q),'reference collection fraction')
  {key:k,defined:valid,f:values[0],a:values[1],c:values[2],d:values[3],v:values[4],r:n(g,'royalty'),q:q}
end
check(raw.empty?&&features.size==6360,'M5 exact coverage')
worlds=features.group_by{|z|z[:key].take(3)}
check(worlds.size==1060&&worlds.values.all?{|a|a.map{|z|z[:key][3]}==SEEDS},'six seeds per M5 cell')
config=AXES.to_h{|a|[a,read("m6-#{a}.csv").to_h{|r|[r['level'],r]}]}
regimes=read('m6_grid.csv')
main=regimes.select{|g|g['design']=='factorial'}
want=config.values.map{|a|a.values.select{|r|r['main']=='yes'}.map{|r|r['level']}}
check(main.size==96&&main.map{|g|key(g,AXES)}.sort==want[0].product(*want.drop(1)).sort,'M6 Cartesian assumptions')
check(regimes.size==99 && regimes.map{|g|g['regime']}.uniq.size==99,'all assumption boxes')
check(regimes.reject{|g|g['design']=='factorial'}.map{|g|[g['label'],*key(g,AXES)]}.sort==
      read('m6-oat.csv').map{|g|[g['label'],*key(g,AXES)]}.sort,'M6 stress assumptions')
# Aggregate finite world extrema. Keep actual attaining-world keys for validating witnesses.
def cell_hull(e,idx)
  good=e.each_index.select{|i|e[i]}
  return {n:0,lo:nil,hi:nil,lo_mean:nil,hi_mean:nil,ids:[],lo_seed:nil,hi_seed:nil,rub:nil,frac:nil,status:'undefined'} if good.empty?
  lo=good.map{|i|e[i][0]};hi=good.map{|i|e[i][1]}
  {n:good.size,lo:lo.min,hi:hi.max,lo_mean:average(lo),hi_mean:average(hi),
   lo_seed:SEEDS[good[lo.index(lo.min)]],hi_seed:SEEDS[good[hi.index(hi.max)]],
   rub:idx ? good.map{|i|e[i][2]}.max : nil,frac:idx ? good.map{|i|e[i][3]}.max : nil,
   status:sign(lo.min,hi.max,good.size,6),values:e}
end
# Roll cells into separate market/scope hulls, retain all attaining candidate seed witnesses.
def record(roll,key,h,cell,scope)
  [scope,'all'].each do |sc|
    kk=[*key,sc]; (roll[kk]||=[])<<h.merge(cell:cell)
  end
end
def compare_roll(roll,rows,governance)
  seen={}
  rows.each do |r|
    k=[r['regime'].to_i,r['market'],r['contrast'],r['scope']]
    a=roll.fetch(k);seen[k]=true
    good=a.reject{|h|h[:lo].nil?}
    lo=good.map{|h|h[:lo]}.min;hi=good.map{|h|h[:hi]}.max
    defined=a.sum{|h|h[:n]};expected=a.size*6
    check(n(r,'cells')==a.size&&n(r,'defined_worlds')==defined&&n(r,'total_worlds')==expected,'market coverage')
    check(close(n(r,'lower'),lo)&&close(n(r,'upper'),hi)&&r['status']==sign(lo,hi,defined,expected),'market hull')
    if defined>0
      low=good.find{|h|h[:cell]==n(r,'lower_cell')}
      high=good.find{|h|h[:cell]==n(r,'upper_cell')}
      check(low&&high&&close(low[:lo],lo)&&close(high[:hi],hi),'market attaining cells')
      check(low[:values][SEEDS.index(n(r,'lower_seed').to_i)]&&close(low[:values][SEEDS.index(n(r,'lower_seed').to_i)][0],lo),'market lower witness')
      check(high[:values][SEEDS.index(n(r,'upper_seed').to_i)]&&close(high[:values][SEEDS.index(n(r,'upper_seed').to_i)][1],hi),'market upper witness')
    end
    %w[strict_positive strict_negative weak_positive weak_negative tie ambiguous].each{|s|check(n(r,s+'_cells')==a.count{|h|h[:status]==s},'cell status counts')}
    check(n(r,'incomplete_cells')==a.count{|h|%w[incomplete undefined].include?(h[:status])},'missing cell count')
    if governance
      rub=a.map{|h|h[:rub]}.compact.max;fr=a.map{|h|h[:frac]}.compact.max
      check(close(n(r,'governance_floor_rub'),rub)&&close(n(r,'governance_floor_fraction'),fr),'market policy bound')
      status=k[2]=='B_G' ? 'not_applicable' : defined<expected ? 'incomplete' : fr.infinite? ? 'no_finite_fraction_suffices' : 'conditional_minimum_for_weak_dominance'
      check(r['governance_status']==status,'governance status')
    end
    check(r['interpretation']==MARK,'scope label')
  end
  check(seen.size==roll.size,'market exact output keys')
end
# Per-regime independent replay; release seed endpoint arrays after checking its rollups.
market=read('market_bounds.csv').group_by{|r|r['regime'].to_i}
absolute=read('absolute_contribution_bounds.csv').group_by{|r|r['regime'].to_i}
sensitivity_cells=Hash.new{|h,k|h[k]=[]}
CSV.open(File.join(OUT,'cell_bounds.csv'),headers:true) do |csv|
  regimes.each do |g|
    id=g['regime'].to_i;params=box_params(config,g); pr={};ar={}
    prepared=worlds.map do |k,zs|
      ee=zs.map{|z|endpoints(z,params)}
      [k,ee]
    end
    PAIRS.each_key do |pair|
      prepared.each do |k,ee|
        scope,cell,m=k;e=ee.map{|v|v&&v[0][pair]};h=cell_hull(e,pair!='B_G')
        row=csv.shift;check(row&&row.values_at('regime','scope','cell','market','contrast')==[id.to_s,scope,cell.to_s,m,pair],'cell key correspondence')
        check(n(row,'defined_seeds')==h[:n]&&row['status']==h[:status],'cell defined/sign')
        %w[lower upper mean_seed_lower mean_seed_upper governance_floor_rub governance_floor_fraction].zip(%i[lo hi lo_mean hi_mean rub frac]).each{|s,t|check(close(n(row,s),h[t]),"cell #{s}")}
        if h[:n]>0
          li=SEEDS.index(n(row,'lower_seed').to_i);ui=SEEDS.index(n(row,'upper_seed').to_i)
          check(li&&ui&&e[li]&&e[ui]&&close(e[li][0],h[:lo])&&close(e[ui][1],h[:hi]),'cell attained seed witnesses')
        end
        check(row['interpretation']==MARK,'cell scope label')
        record(pr,[id,m,pair],h,cell,scope)
        if scope=='main'&&g['design']=='factorial'
          sensitivity_cells[[m,pair]]<<[cell,id,n(row,'lower'),n(row,'upper'),h[:n]]
        end
      end
    end
    CLASSES.each do |k|
      prepared.each do |world,ee|
        scope,cell,m=world;h=cell_hull(ee.map{|v|v&&v[1][k]},false)
        record(ar,[id,m,k],h,cell,scope)
      end
    end
    compare_roll(pr,market.fetch(id),true);compare_roll(ar,absolute.fetch(id),false)
  end
  check(csv.shift.nil?,'no extra cell rows')
end
# Recompute the uniform preference and robust regret from paired market intervals.
market_rows=market.values.flatten
p_rows=read('uniform_preference.csv')
p_idx=p_rows.to_h{|r|[[r['regime'],r['market'],r['scope'],r['practice']],r]}
market_rows.group_by{|r|key(r,%w[regime market scope])}.each do |k,rows|
  x=rows.to_h{|r|[r['contrast'],r]}
  good=rows.all?{|r|n(r,'defined_worlds')==n(r,'total_worlds')}
  margins=if good
    {'W'=>[-n(x['G_W'],'upper'),-n(x['B_W'],'upper')].min,
     'G'=>[n(x['G_W'],'lower'),-n(x['B_G'],'upper')].min,
     'B'=>[n(x['B_W'],'lower'),n(x['B_G'],'lower')].min}
  else CLASSES.to_h{|c|[c,nil]} end
  margins.each do |c,marg|
    r=p_idx.delete([*k,c]);check(!r.nil?,'preference key')
    check(close(n(r,'worst_pairwise_margin'),marg) && close(n(r,'max_regret'),good ? [0,-marg].max : nil),'preference regret')
    check(r['uniform_weak_best']==(good ? (marg>= -EPS).to_s.upcase : nil)&&r['uniform_strict_best']==(good ? (marg>EPS).to_s.upcase : nil),'preference signs')
  end
end
check(p_idx.empty?,'preference exact coverage')
univ=read('universal_preference.csv').to_h{|r|[key(r,%w[regime scope practice]),r]}
p_rows.group_by{|r|key(r,%w[regime scope practice])}.each do |k,a|
  r=univ.delete(k);check(!r.nil?,'universal key')
  defd=a.count{|z|!z['uniform_weak_best'].nil?}
  w=a.count{|z|z['uniform_weak_best']=='TRUE'};s=a.count{|z|z['uniform_strict_best']=='TRUE'}
  check(n(r,'specialties')==10&&n(r,'defined_specialties')==defd&&n(r,'weak_best_specialties')==w&&n(r,'strict_best_specialties')==s,'universal counts')
  check(r['all_specialties_weak_best']==(defd==10 ? (w==10).to_s.upcase : nil)&&r['all_specialties_strict_best']==(defd==10 ? (s==10).to_s.upcase : nil),'universal flags')
end
check(univ.empty?,'universal exact coverage')
# Independent weighted finite-design group means, use CSV cells already checked against vertex oracle.
g6=main.to_h{|g|[g['regime'].to_i,g]}
factors=M5_AXES.map{|x|"M5_#{x}"}+AXES.map{|x|"M6_#{x}"}
sens=read('finite_design_sensitivity.csv').to_h{|r|[key(r,%w[market contrast endpoint factor]),r]}
def groups_var(vs,keys,mu)
  st={}
  vs.zip(keys).each do |v,k|
    s=st[k]||=[0.0,0];s[0]+=v;s[1]+=1
  end
  st.values.sum{|s,n|n*(s/n-mu)**2}.fdiv(vs.size)
end
sensitivity_cells.each do |(m,c),a|
  check(a.size==9216&&a.map{|r|r.take(2)}.uniq.size==9216,'sensitivity Cartesian coverage')
  k=a.map{|cell,id,*_|M5_AXES.map{|x|grid5[cell][x]}+AXES.map{|x|g6[id][x]}}
  codes=(0...factors.size).map do |i|
    one=k.map{|z|z[i]};rest=k.map{|z|z.each_with_index.reject{|_,j|j==i}.map(&:first)}
    [one,rest]
  end
  %w[lower upper width].each_with_index do |endpoint,j|
    valid=a.all?{|r|r[4]==6&&!r[2].nil?&&!r[3].nil?}
    vs=valid ? a.map{|r|j==2 ? r[3]-r[2] : r[2+j]} : nil
    v=valid ? variance(vs) : nil
    mu=valid ? average(vs) : nil
    factors.each_with_index do |factor,i|
      row=sens.delete([m,c,endpoint,factor]);check(!row.nil?,'sensitivity key')
      check(n(row,'cells')==9216&&close(n(row,'design_variance'),v),'design variance')
      st=!valid ? 'undefined_incomplete' : v==0 ? 'undefined_constant' : 'finite_design_not_probability'
      check(row['status']==st,'sensitivity status')
      if valid&&v>0
        check(close(n(row,'first_order'),groups_var(vs,codes[i][0],mu)/v)&&close(n(row,'total_order'),1-groups_var(vs,codes[i][1],mu)/v),'finite-design first/total order')
      else
        check(n(row,'first_order').nil?&&n(row,'total_order').nil?,'undefined sensitivity')
      end
    end
  end
end
check(sens.empty?,'sensitivity exact coverage')
check(read('empirical_identification.csv').all?{|r|r['status']=='NOT_IDENTIFIED'},'empirical boundary')
puts "PASS: #{$count} independent M6 vertex, financial, hull, preference, and sensitivity checks"
