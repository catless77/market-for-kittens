require 'zlib'
require 'digest'
out,repo=ARGV
abort 'need output and repo' unless out&&repo
File.foreach(File.join(__dir__,'PREDECESSOR.sha256')) do |l|
 hash,path=l.chomp.split('  ',2);p=File.join(repo,path);abort "predecessor #{path}" unless File.file?(p)&&!File.symlink?(p)&&Digest::SHA256.file(p).hexdigest==hash
end
def eachrow(file)
 f=file.end_with?('.gz') ? Zlib::GzipReader.open(file) : File.open(file)
 h=f.gets.chomp.split("\t");f.each_line{|l|yield h.zip(l.chomp.split("\t")).to_h};f.close
end
m3=File.join(repo,'paper-VI/VI-M03/sealed')
keys=%w[eta e referral demand]
a={}
eachrow(File.join(out,'physical.tsv')) do |r|
 next unless r['bank']=='main'&&r['tech']=='1/4'&&r['ped']=='1/4'&&r['disclosure']=='founder_proxy'
 a[keys.map{|k|r[k]}]=r['physical']
end
m={}
eachrow("#{m3}/cells.tsv.gz") do |r|
 next unless r.values_at('bank','rho','negative','regime','reach','seed','novelty','carry','paid','p_ready_increment')==%w[main 1/2 0 fixed open zero 1 3/4 0 0]
 k=r.values_at('eta','e','tech','demand')
 m[r['cell']]=a.fetch(k) if a.key?(k)
end
abort "M03 roster #{m.size}" unless m.size==16&&m.values.uniq.size==16
idmap={'0'=>'0','2'=>'6','4'=>'12'}
want={}
pay={}
eachrow("#{m3}/raw/ledger.tsv.gz") do |r|
 next unless m[r['cell']]&&idmap.key?(r['x'])&&idmap.key?(r['y'])&&r['period'].to_i<=4
 key=[m.fetch(r['cell']),idmap.fetch(r['x']),idmap.fetch(r['y']),r['period']]
 want[key]=r.values_at('D','generic','outside','i_s','i_ref','i_nonpaid_contact','i_prospective','i_admitted_nonpaid','i_admitted_ref','i_enrolled','i_skill','i_gross_positive','i_end_s')
end
eachrow("#{m3}/raw/profiles.tsv.gz") do |r|
 next unless m[r['cell']]&&r['horizon']=='4'&&idmap.key?(r['x'])&&idmap.key?(r['y'])
 pay[[m.fetch(r['cell']),idmap.fetch(r['x']),idmap.fetch(r['y'])]]=r['payoff_i']
end
abort 'M03 count' unless want.size==576&&pay.size==144
count=0
eachrow(File.join(out,'ledger.tsv')) do |r|
 k=r.values_at('physical','own','rival','period');next unless want.key?(k)
 v=r.values_at('D','generic','outside','stock','referral','contact','prospective','generic_admitted','referral_admitted','N','Z','new_stock','end_stock')
 abort "M03 physical mismatch #{k}" unless v==want.delete(k)
 count+=1
end
abort 'missing M03 rows' unless want.empty?&&count==576
cells={}
eachrow(File.join(out,'economic.tsv')){|r|cells[r['cell']]=r['physical'] if m.value?(r['physical'])&&r.values_at('price_rule','wage','climate','trigger')==%w[matched 1 1 enroll]}
n=0
eachrow(File.join(out,'profiles.tsv')) do |r|
 next unless cells.key?(r['cell'])
 k=[cells.fetch(r['cell']),r['own'],r['rival']];next unless pay.key?(k)
 abort "M03 payoff mismatch #{k}" unless r['payoff']==pay.delete(k)
 n+=1
end
abort 'missing payoffs' unless pay.empty?&&n==144
puts "PREDECESSOR_PASS 16 M03 cells, #{count} period trajectories, #{n} discounted enrollment payoffs; exact M00/M01/M02/M03 file pins"
