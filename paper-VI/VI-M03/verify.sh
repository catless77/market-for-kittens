#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
cd -P -- "$(dirname -- "$0")"
ruby -rdigest -rzlib -rfind <<'RUBY'
def manifest(name)
 h={}
 File.foreach(name) do |l|
  m=/\A([0-9a-f]{64})  ([a-zA-Z0-9_.\/-]+)\n\z/.match(l)
  abort "bad manifest #{name}" unless m
  path=m[2];abort "unsafe/duplicate #{path}" if path.split('/').any?{|v|v=='.'||v=='..'}||path.start_with?('/')||h.key?(path)
  h[path]=m[1]
 end
 h
end
data=manifest('DATA-UNCOMPRESSED.sha256')
paths=['cells.tsv']+%w[primitives ledger profiles best-responses equilibria contexts catchup].map{|s|"raw/#{s}.tsv"}+%w[profiles equilibria contexts catchup].map{|s|"cost0/cost0-#{s}.tsv"}+%w[analysis/paired.tsv analysis/catchup-pairs.tsv analysis/summary.json analysis/witnesses.json]
abort 'data inventory' unless paths.sort==data.keys.sort
sources=%w[DESIGN.json PREDECESSOR.sha256 FREEZE.sha256 EXPLORATORY.json EXPLORATORY-FREEZE.sha256 DATA-UNCOMPRESSED.sha256 RESEARCH-NOTE.md README.md SCHEMA.md roster.rb engine.rb oracle.rb cost0.rb audit_cost0.rb analyze.rb audit_analysis.rb check_challenges.rb check_predecessors.rb mutants.sh verify.sh run.sh]
expected=sources+paths.map{|n|"sealed/#{n}#{n.end_with?('.tsv') ? '.gz' : ''}"}
mf=manifest('SHA256SUMS')
abort 'manifest inventory' unless expected.sort==mf.keys.sort
actual=[];dirs=[]
Find.find('.') do |p|
 next if p=='.'
 n=p.delete_prefix('./');s=File.lstat(p)
 if s.directory?;dirs<<n
 elsif s.file?;actual<<n
 else;abort "invalid entry #{n}"
 end
end
all=expected+['SHA256SUMS'];ed=all.flat_map{|p|a=p.split('/');(1...a.size).map{|i|a.take(i).join('/')}}.uniq
abort 'actual inventory' unless actual.sort==all.sort&&dirs.sort==ed.sort
mf.each{|p,h|abort "SHA mismatch #{p}" unless Digest::SHA256.file(p).hexdigest==h}
freeze=manifest('FREEZE.sha256')
abort 'freeze mismatch' unless freeze=={'DESIGN.json'=>mf.fetch('DESIGN.json'),'cells.tsv'=>data.fetch('cells.tsv')}
abort 'exploratory freeze' unless manifest('EXPLORATORY-FREEZE.sha256')=={'EXPLORATORY.json'=>mf.fetch('EXPLORATORY.json')}
data.each do |p,h|
 if p.end_with?('.tsv')
  dig=Digest::SHA256.new
  f=Zlib::GzipReader.open("sealed/#{p}.gz");while (c=f.read(1024*1024))&&!c.empty?;dig.update(c);end
  abort "trailing compressed data #{p}" unless (f.unused||'').empty?
  f.close
 else;dig=Digest::SHA256.file("sealed/#{p}");end
 abort "decoded SHA mismatch #{p}" unless dig.hexdigest==h
end
puts "SEALED_PASS #{mf.size} exact payload hashes; #{data.size} exact uncompressed data hashes; frozen roster, post-analysis sensitivity freeze and recursive inventory"
RUBY
