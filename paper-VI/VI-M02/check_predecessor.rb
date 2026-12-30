# The M02 market kernel must match M01's no-referral slice when supplied
# that predecessor's effective attention weights and other primitives.
require 'zlib';require_relative 'engine'
dir=ARGV.fetch(0)
cells={}
Zlib::GzipReader.open("#{dir}/sealed/frozen/cells.tsv.gz") do |f|
 h=f.gets.chomp.split("\t");f.each_line{|l|r=h.zip(l.chomp.split("\t")).to_h;cells[r['cell']]=r}
end
checked=0;players=0;rows=0
Zlib::GzipReader.open("#{dir}/sealed/raw/central/ledger.tsv.gz") do |f|
 h=f.gets.chomp.split("\t")
 f.each_line do |l|
  r=h.zip(l.chomp.split("\t")).to_h;rows+=1
  c=cells.fetch(r['cell']);next unless r['period']=='1'||c['rP']=='0'&&c['rM']=='0'
  d=Rational(c['D1'])*(r['period']=='1' ? 1 : Rational(c['h']))
  g=Game.new({'rho'=>'0','beta'=>'0','lambda'=>'0','eta'=>'0','D'=>d.to_s,'e'=>'8','k'=>'0','mix'=>'delivery'})
  ps=r['profile'].chars.map do |s|
   q=Rational(c["q#{s}"]);a=(s=='P' ? 1 : Rational(c['wM']))*(1+Rational(c['eta'])*q)
   [nil,nil,nil,nil,nil,q,a,Rational(c["c#{s}"]),Rational(c["cap#{s}"]),s=='P' ? 2 : Rational(c['kM'])]
  end
  raise 'predecessor no-ref pool mismatch' unless Rational(r['generic_pool'])==d&&r['requested']=='0'&&r['allocated']=='0'
  %w[i j].each_with_index do |s,i|
   v=g.outcome(ps[i],ps[1-i])
   actual=%w[generic_contact generic_converted enrolled quality profit].map{|k|Rational(r["#{s}_#{k}"])}
   raise "M01 limit mismatch #{r['cell']} #{r['profile']} #{r['period']} #{s}" unless actual==v
   players+=1
  end
  checked+=1
 end
end
raise 'predecessor roster' unless cells.size==46656&&rows==373248&&checked==233280&&players==466560
puts "PREDECESSOR_LIMIT_PASS M01 rows inspected=#{rows} no-referral period rows=#{checked} player evaluations=#{players} exact 5-field M02 market-kernel correspondence"
