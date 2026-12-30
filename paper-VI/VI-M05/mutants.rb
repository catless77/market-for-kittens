# Source-level semantic mutations, each evaluated on one immutable frozen-roster cell
# and rejected by the independently implemented oracle at the expected table.
require 'tmpdir'
require 'fileutils'
require 'open3'
out=File.expand_path(ARGV.fetch(0));source=File.read(File.join(__dir__,'engine.rb'));oracle=File.join(__dir__,'oracle.rb')
cases=[
 ['weighted_not_all_pay','0006',%q{pay[i]=rule=='flat' ? 1 : b[i]},%q{pay[i]=rule=='flat' ? 1 : b[i]*f[i]},'profiles'],
 ['first_tie_full_payment','0010','pay[i]=b[i]*f[i]','pay[i]=b[i]','profiles'],
 ['gsp_own_bid_instead_of_next','0015','pay[i]=f[i]*[reserve,scores[j]/w[i]].max','pay[i]=f[i]*b[i]','profiles'],
 ['gsp_unfilled_slot_not_returned','0014',%q{f[i]=r('2/3');pay[i]=f[i]*reserve},%q{f[i]=r(1);pay[i]=f[i]*reserve},'profiles'],
 ['gsp_tie_own_bid','0015',%q{pay[i]=(r('2/3')*[reserve,scores[1-i]/w[i]].max+r('1/3')*reserve)/2},%q{pay[i]=b[i]*f[i]},'profiles'],
 ['quality_ignored','0008',%q{w=c['rank']=='blind' ? 1 : (c['signal']=='founder' ? qf : mix)},'w=1','profiles'],
 ['double_count_contacts','0004','organic=gen-pc.sum','organic=gen','profiles'],
 ['admin_cost_missing','0004',%q{(s[:b]>0 ? r(c['admin']) : 0)},'0','profiles'],
 ['referral_volume_not_quality','0035',%q{newstock=p['referral']=='quality' ? 2*z : 0},%q{newstock=p['referral']=='quality' ? 2*n : 0},'profiles'],
 ['wrong_start_reference','0581',%q{'start'=>r('27/64')},%q{'start'=>r('9/16')},'profiles'],
 ['omit_asymmetric_equilibrium','0008','z[0][5]==besti[j]&&z[1][5]==bestj[i]','z[0][5]==besti[j]&&z[1][5]==bestj[i]&&i<=j','equilibria']
]
cases.each do |name,cell,old,repl,table|
 Dir.mktmpdir do |tmp|
  %w[physical services].each{|n|FileUtils.cp("#{out}/#{n}.tsv","#{tmp}/#{n}.tsv")}
  %w[cells actions].each do |n|
   File.open("#{tmp}/#{n}.tsv",'w') do |dest|
    File.open("#{out}/#{n}.tsv") do |src|
     dest.write(src.gets);src.each_line{|l|dest.write(l) if l.start_with?(cell+"\t")}
    end
   end
  end
  abort "mutation occurrence #{name}" unless source.scan(old).size==1
  mutant=source.sub(old,repl);script="#{tmp}/mutant.rb";File.write(script,mutant)
  so,se,st=Open3.capture3('ruby',script,tmp)
  abort "mutant primary failed instead of reaching oracle #{name}: #{so} #{se}" unless st.success?
  so,se,st=Open3.capture3('ruby',oracle,tmp)
  abort "mutant not rejected by expected checker #{name}: #{so} #{se}" if st.success?||!se.include?("#{table} row ")
  puts "SOURCE_MUTANT_REJECTED #{name} cell=#{cell} checker=#{table}"
 end
end
