#!/usr/bin/env bash
# Verify complete sealed payload inventory, bytes, and decoded data.
set -euo pipefail
export LC_ALL=C LANG=C
cd -P -- "$(dirname -- "$0")"
ruby -rdigest -rzlib -rfind <<'RUBY'
def read_manifest(name)
  h={}
  File.foreach(name) do |line|
    m=/\A([0-9a-f]{64})  ([a-zA-Z0-9_.\/-]+)\n\z/.match(line)
    abort "invalid manifest line: #{name}" unless m
    path=m[2]; abort "unsafe path #{path}" if path.split('/').any?{|v|v=='.'||v=='..'} || path.start_with?('/') || h.key?(path)
    h[path]=m[1]
  end
  h
end
data=read_manifest('DATA-UNCOMPRESSED.sha256')
paths=%w[frozen/cells.tsv frozen/challenges.tsv frozen/isolated-cells.tsv]
%w[central isolated challenge].each{|b|%w[ledger profiles matrix].each{|n|paths<<"raw/#{b}/#{n}.tsv"}}
paths+=%w[analysis/H1-signal.tsv analysis/H2-family.tsv analysis/H2-isolated.tsv analysis/summary.json analysis/witnesses.json]
abort 'data inventory mismatch' unless paths.sort==data.keys.sort
sources=%w[M00-DESIGN.json PREDECESSOR.sha256 RESEARCH-NOTE.md README.md SCHEMA.md roster.rb verify_roster.rb engine.nim oracle.rb check_challenges.rb mutants.sh analyze.rb audit_analysis.rb run.sh verify.sh DATA-UNCOMPRESSED.sha256 ROSTER-FREEZE.sha256]
sealed=paths.map{|n|"sealed/#{n}#{n.end_with?('.tsv') ? '.gz' : ''}"}
manifest=read_manifest('SHA256SUMS')
abort 'payload manifest inventory mismatch' unless manifest.keys.sort == (sources+sealed).sort
actual=[]; dirs=[]
Find.find('.') do |p|
  next if p=='.'
  n=p.delete_prefix('./'); s=File.lstat(p)
  if s.directory?; dirs<<n
  elsif s.file?; actual<<n
  else; abort "unexpected non-regular file #{n}"
  end
end
expected_dirs=(manifest.keys+['SHA256SUMS']).flat_map{|p|a=p.split('/'); (1...a.size).map{|i|a.take(i).join('/')}}.uniq
abort 'actual payload inventory differs' unless actual.sort==(manifest.keys+['SHA256SUMS']).sort && dirs.sort==expected_dirs.sort
manifest.each{|p,h|abort "SHA mismatch #{p}" unless Digest::SHA256.file(p).hexdigest==h}
freeze=read_manifest('ROSTER-FREEZE.sha256')
abort 'freeze mismatch' unless freeze==data.select{|p,h|p.start_with?('frozen/')}.merge('M00-DESIGN.json'=>manifest.fetch('M00-DESIGN.json'))
data.each do |p,h|
  digest=Digest::SHA256.new
  if p.end_with?('.tsv')
    f=Zlib::GzipReader.open("sealed/#{p}.gz")
    while (chunk=f.read(1024*1024)) && !chunk.empty?; digest.update(chunk); end
    abort "trailing compressed data #{p}" unless (f.unused || '').empty?
    f.close
  else
    digest=Digest::SHA256.file("sealed/#{p}")
  end
  abort "decoded data SHA mismatch #{p}" unless digest.hexdigest==h
end
puts "SEALED_PASS #{manifest.size} payload hashes; #{data.size} exact uncompressed data hashes; roster freeze and recursive inventory"
RUBY
