require 'tmpdir'
require 'fileutils'
require 'open3'
out=File.expand_path(ARGV.fetch(0));oracle=File.join(__dir__,'oracle.rb')
# Mutate exactly a single field (or delete one equilibrium row) in otherwise identical table.
# All cases are first-context witnesses so the exhaustive checker rejects quickly.
cases=[
 ['capacity','primitives',1,'cf','9'],
 ['misreported_delivery','ledger',5,'Z','0'],
 ['referral_stock','ledger',2,'stock','1'],
 ['offer_event','ledger',1,'O','0'],
 ['retain_event','ledger',1,'retained','0'],
 ['wrong_due_date','profiles',197,'discounted_receipts','0'],
 ['missing_tail','profiles',197,'receipts_tail','0'],
 ['underfunded','profiles',1,'reserve','0'],
 ['missing_equilibrium','equilibria',1,nil,nil],
 ['selected_comparison','fixed-comparisons',1,'comparisons','69']
]
cases.each do |name,table,n,field,value|
 Dir.mktmpdir do |tmp|
  Dir.glob("#{out}/*.tsv").each{|p|File.symlink(p,"#{tmp}/#{File.basename(p)}") unless File.basename(p)=="#{table}.tsv"}
  File.open("#{tmp}/#{table}.tsv",'w') do |dest|
   File.open("#{out}/#{table}.tsv") do |src|
    h=src.gets;dest.write(h);k=h.chomp.split("\t").index(field)
    src.each_line.with_index(1) do |l,at|
     if at==n
      if field
       cols=l.chomp.split("\t");abort "mutant unchanged #{name}" if cols[k]==value
       cols[k]=value;dest.puts(cols.join("\t"))
      end
     else;dest.write(l);end
    end
   end
  end
  so,se,st=Open3.capture3('ruby',oracle,tmp)
  abort "mutant not rejected at declared target #{name}: #{so} #{se}" if st.success?||!se.include?("#{table} row #{n}:")
  puts "MUTANT_REJECTED #{name} #{table} row #{n}"
 end
end
