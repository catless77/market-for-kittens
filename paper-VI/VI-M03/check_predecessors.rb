require 'zlib';require_relative 'engine'
def gzrows(path)
 Zlib::GzipReader.open(path){|f|h=f.gets.chomp.split("\t");f.each_line{|l|yield h.zip(l.chomp.split("\t",-1)).to_h}}
end
repo=ARGV.fetch(0);m1="#{repo}/paper-VI/VI-M01";m2="#{repo}/paper-VI/VI-M02"
base={'rho'=>'0','eta'=>'0','e'=>'8','tech'=>'off','negative'=>'0','regime'=>'fixed','demand'=>'constant','reach'=>'open','seed'=>'zero','novelty'=>'1','carry'=>'0','paid'=>'0','p_ready_increment'=>'0'}
cells={};gzrows("#{m1}/sealed/frozen/cells.tsv.gz"){|r|cells[r['cell']]=r}
nc=np=players=0;g=nil;ps=nil;st=nil;last=nil
gzrows("#{m1}/sealed/raw/central/ledger.tsv.gz") do |r|
 c=cells.fetch(r['cell']);key=[r['cell'],r['profile']]
 if r['period']=='1'
  g=Game.new(base.merge('regime'=>c['regime']=='FIXED_TOTAL' ? 'fixed':'additional'),nil)
  ps=r['profile'].chars.map do |s|
   q=rat(c["q#{s}"]);a=(s=='P' ? 1 : rat(c['wM']))*(1+rat(c['eta'])*q)
   rate=rat(c["r#{s}"]);[nil,nil,nil,nil,nil,q,a,0,a,rat(c["c#{s}"]),rat(c["cap#{s}"]),s=='P' ? 2 : rat(c['kM']),0,rate,rate]
  end
  st=g.state;np+=1;last=key
 else
  raise 'M01 row sequence' unless last==key
 end
 t=r['period'].to_i;d=rat(c['D1'])*(t==1 ? 1 : rat(c['h']))
 gen,out,uniq,v,st=g.period(ps,st,d)
 raise "M01 market #{key}" unless [gen,out,uniq]==%w[generic_pool generic_outside unique_total].map{|k|rat(r[k])}&&v.sum{|a|a[0]}==rat(r['requested'])&&v.sum{|a|a[5]}==rat(r['allocated'])
 %w[i j].each_with_index do |s,i|
  a=v[i];p=ps[i];expected=[a[0],a[5],a[6]+a[7],a[8],a[9],a[10],a[11]+a[12],a[13],a[14],a[6]+a[7]-a[8],a[5]-a[9],a[10]-a[14],a[0]-a[5],a[15],p[11],a[16]]
  names=%w[request allocated_ref generic_contact generic_converted referral_converted prospective admitted_generic admitted_referral enrolled unconverted_generic unconverted_referral capacity_lost unallocated_referral quality fixed_cost profit]
  raise "M01 limit #{key} #{t} #{s}" unless expected==names.map{|k|rat(r["#{s}_#{k}"])}
  players+=1
 end
 nc+=1
end
raise 'M01 cardinality' unless cells.size==46656&&nc==373248&&np==186624&&players==746496
puts "M01_LIMIT_PASS #{nc} two-period rows, #{players} exact player/channel/accounting correspondences including proportional fixed-total rationing"
contexts={};gzrows("#{m2}/sealed/cells.tsv.gz"){|r|contexts[r['cell']]=r}
pr={};effort=0
gzrows("#{m2}/sealed/raw/primitives.tsv.gz") do |r|
 next unless r['x'].to_i%8==0
 id=r['cell'];p=%w[p i t u g q a c cap cost].map{|k|rat(r[k])}
 pr[[id,r['x']]]=[*p.take(7),0,p[6],p[7],p[8],p[9],0,0,0]
 c=contexts.fetch(id)
 if %w[0 1/2].include?(c['rho'])&&%w[0 4].include?(c['eta'])&&c['beta']=='4'&&c['lambda']=='1'&&c['D']=='24'&&c['k']=='2'&&c['mix']=='delivery'
  g=Game.new(base.merge('rho'=>c['rho'],'eta'=>c['eta'],'e'=>c['e']))
  raise "M02 primitive #{id}" unless g.primitive(rat(r['x'])/32)==pr[[id,r['x']]]
  effort+=1
 end
end
checked=0;read=0;g=Game.new(base)
gzrows("#{m2}/sealed/raw/profiles.tsv.gz") do |r|
 read+=1;next unless r['x'].to_i%8==0&&r['y'].to_i%8==0
 c=contexts.fetch(r['cell']);p=[pr.fetch([r['cell'],r['x']]),pr.fetch([r['cell'],r['y']])]
 gen,out,uniq,v,s=g.period(p,g.state,rat(c['D']))
 a=v[0];raise "M02 limit #{r['cell']}/#{r['x']}/#{r['y']}" unless [a[6]+a[7],a[10],a[14],a[15],a[16]]==%w[contact prospective enrolled skill profit].map{|k|rat(r[k])}&&a[5]==0&&gen==rat(c['D'])
 checked+=1
end
raise 'M02 cardinality' unless contexts.size==576&&read==627264&&checked==14400&&effort==40
puts "M02_LIMIT_PASS #{checked} five-action ordered profiles across all 576 contexts (#{read} predecessor rows inspected), #{effort} exact effort-map primitives in 8 main service contexts"
