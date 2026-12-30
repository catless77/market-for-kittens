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
m4=File.join(repo,'paper-VI/VI-M04/sealed')
keys=%w[eta e tech referral demand];m={}
eachrow("#{out}/physical.tsv"){|r|m[r.values_at(*keys)]=r['physical']}
phys={}
eachrow("#{m4}/physical.tsv.gz") do |r|
 next unless r.values_at('bank','ped','disclosure','founder_tech','supervision_efficacy','assignment')==%w[main 1/4 founder_proxy 1 4 proportional]
 k=r.values_at(*keys);phys[r['physical']]=m.fetch(k) if m.key?(k)
end
abort "M04 physical roster #{phys.size}" unless phys.size==32&&phys.values.uniq.size==32
ec={}
eachrow("#{m4}/economic.tsv.gz"){|r|ec[r['cell']]=phys.fetch(r['physical']) if phys.key?(r['physical'])&&r.values_at('price_rule','wage','climate','trigger')==%w[matched 1 1 enroll]}
abort 'M04 economic cell count' unless ec.size==32
profile={}
eachrow("#{m4}/profiles.tsv.gz") do |r|
 next unless ec.key?(r['cell'])
 profile[[ec[r['cell']],r['own'],r['rival']]]=r.values_at('discounted_receipts','payoff').map{|v|Rational(v)}
end
stat={};d=Rational(9,10)
eachrow("#{m4}/ledger.tsv.gz") do |r|
 next unless phys.key?(r['physical'])
 k=[phys[r['physical']],r['own'],r['rival']];stat[k]||=[0,0,0,0]
 n,z,ref=r.values_at('N','Z','referral_admitted').map{|v|Rational(v)}
 stat[k]=stat[k].zip([n,z,z*d**(r['period'].to_i-1),ref]).map{|a,b|a+b}
end
neu={}
eachrow("#{out}/cells.tsv"){|r|neu[r['cell']]=r['physical'] if %w[main fullmenu].include?(r['bank'])&&r['mechanism']=='neutral'}
abort 'neutral contexts' unless neu.size==36
n=0
eachrow("#{out}/profiles.tsv") do |r|
 next unless neu.key?(r['cell'])
 i,j=r.values_at('i','j').map{|v|(v.to_i/10).to_s}
 [['i',i,j],['j',j,i]].each do |prefix,k,l|
  key=[neu[r['cell']],k,l]
  fee,profit=profile.fetch(key);nn,z,pvz,ref=stat.fetch(key)
  actual=r.values_at(*%w[N Z PVZ fee transfer profit paid_contacts paid_admitted ref_admitted].map{|x|"#{prefix}_#{x}"}).map{|v|Rational(v)}
  abort "M04 limit mismatch #{r['cell']} #{key}" unless actual==[nn,z,pvz,fee,0,profit,0,0,ref]
  n+=1
 end
end
abort "neutral profile count #{n}" unless n==5664
puts "PREDECESSOR_PASS 32 M04 main physical/economic cells, 36 VI-M05 neutral settings, 2832 ordered profiles and #{n} player correspondences (N,Z,PVZ,fee,profit,referrals,zero transfer)"
