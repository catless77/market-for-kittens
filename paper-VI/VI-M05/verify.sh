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
paths=%w[physical services cells actions profiles equilibria contexts eq-ledger fixed-bid paired].map{|s|"#{s}.tsv"}+%w[summary.json revenue-choice.json]
abort 'data inventory' unless paths.sort==data.keys.sort
sources=%w[DESIGN.json PREDECESSOR.sha256 FREEZE.sha256 EXPLORATORY.json EXPLORATORY-FREEZE.sha256 DATA-UNCOMPRESSED.sha256 RESEARCH-NOTE.md README.md SCHEMA.md roster.rb engine.rb oracle.rb analyze.rb challenges.rb mutants.rb check_predecessors.rb verify.sh run.sh]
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
abort 'freeze mismatch' unless freeze=={'DESIGN.json'=>mf.fetch('DESIGN.json')}.merge(%w[physical services cells actions].to_h{|n|["#{n}.tsv",data.fetch("#{n}.tsv")]})
abort 'exploratory freeze' unless manifest('EXPLORATORY-FREEZE.sha256')=={'EXPLORATORY.json'=>mf.fetch('EXPLORATORY.json')}
data.each do |p,h|
 if p.end_with?('.tsv')
  dig=Digest::SHA256.new;f=Zlib::GzipReader.open("sealed/#{p}.gz")
  while (c=f.read(1024*1024))&&!c.empty?;dig.update(c);end
  abort "trailing compressed data #{p}" unless (f.unused||'').empty?
  f.close;got=dig.hexdigest
 else;got=Digest::SHA256.file("sealed/#{p}").hexdigest;end
 abort "decoded SHA mismatch #{p}" unless got==h
end
puts "SEALED_PASS #{mf.size} exact payload hashes; #{data.size} exact uncompressed data hashes; prospective and exploratory freezes, recursive inventory"
RUBY
