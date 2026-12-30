require 'json'
d=JSON.parse(File.read(File.join(__dir__,'DESIGN.json')))
out=ARGV.fetch(0)
def put(f,a);f.puts a.join("\t");end
def file(out,n,h);f=File.open("#{out}/#{n}.tsv",'w');put(f,h);f;end
ps=file(out,'physical',%w[physical eta e tech referral demand])
ac=file(out,'services',%w[service x z mode main])
acts=[]
%w[0 1/2 1].each do |x|
 (x=='1' ? ['0'] : %w[0 1/2]).each do |z|
  (x=='1' ? %w[solo team] : %w[solo team supervised]).each{|m|acts<<[acts.size,x,z,m]}
 end
end
main=[0,3,6,7,8,9,12,13]
acts.each{|v|put(ac,[*v,main.include?(v[0]) ? 1 : 0])};ac.close
keys=d['base_axes'].keys
phys=d['base_axes'].values.first.product(*d['base_axes'].values.drop(1)).each_with_index.map{|v,k|[format('%03d',k+1),*v]}
phys.each{|v|put(ps,v)};ps.close
head=%w[cell physical bank mechanism rank budget_i budget_j grid menu signal admin match expand trigger asym control]
f=file(out,'cells',head)
n=0;cells=[]
add=->(pid,bank,mechanism,rank,bi,bj,grid='coarse',menu='main',signal='mix',admin='1/4',match='1',expand=0,trigger='enroll',asym=0,control='-') {
 n+=1;v=[format('%04d',n),pid,bank,mechanism,rank,bi,bj,grid,menu,signal,admin,match,expand,trigger,asym,control];cells<<v;v[0]
}
def settings
 [%w[neutral blind 0],%w[rotation blind 0],%w[rotation quality 0],%w[flat blind 1],%w[flat quality 1]]+
 %w[weighted first gsp].product(%w[blind quality],%w[1 3])
end
base={}
phys.each do |v|
 pid=v[0]
 settings.each{|m,q,b|base[[pid,m,q,b]]=add.call(pid,'main',m,q,b,b)}
end
focal=phys.select{|v|v[2]==8&&v[4]=='quality'&&v[5]=='constant'}
raise "focal #{focal.size}" unless focal.size==4
focal.each do |v|
 pid=v[0]
 %w[weighted first gsp].product(%w[blind quality]).each do |m,q|
  par=base[[pid,m,q,'3']]
  add.call(pid,'fine',m,q,3,3,'fine','main','mix','1/4','1',0,'enroll',0,par)
  add.call(pid,'proxy',m,q,3,3,'coarse','main','founder','1/4','1',0,'enroll',0,par) if q=='quality'
  add.call(pid,'fullmenu',m,q,3,3,'coarse','full','mix','1/4','1',0,'enroll',0,par)
 end
 add.call(pid,'fullmenu','neutral','blind',0,0,'coarse','full','mix','1/4','1',0,'enroll',0,base[[pid,'neutral','blind','0']])
 [['cost0','0','1',0,'enroll'],['matchlow','1/4','3/4',0,'enroll'],['matchhigh','1/4','5/4',0,'enroll'],['expand','1/4','1',1,'enroll'],['skill','1/4','1',0,'skill'],['start','1/4','1',0,'start']].each do |bank,k,match,g,tr|
  [%w[neutral blind 0],%w[weighted blind 3],%w[gsp blind 3],%w[gsp quality 3]].each do |m,q,b|
   add.call(pid,bank,m,q,b,b,'coarse','main','mix',k,match,g,tr,0,base[[pid,m,q,b]])
  end
 end
 asy={}
 settings.reject{|m,q,b|b=='1'&&%w[weighted first gsp].include?(m)}.each do |m,q,b|
  bi=b=='3' ? 1 : b;bj=b
  asy[[m,q]]=add.call(pid,'asym',m,q,bi,bj,'coarse','main','mix','1/4','1',0,'enroll',1,base[[pid,m,q,b]])
 end
 %w[weighted first gsp].product(%w[blind quality]).each do |m,q|
  add.call(pid,'asym_equal',m,q,3,3,'coarse','main','mix','1/4','1',0,'enroll',1,asy[[m,q]])
 end
end
cells.each{|v|put(f,v)};f.close
raise "counts #{n}" unless phys.size==32&&acts.size==14&&n==32*17+4*(6+3+7+24+11+6)
# all actions in each player menu; no duplicate neutral/rotation bids. ID = service*10+bid index.
af=file(out,'actions',%w[cell player action service bid])
count=0;profiles=0
cells.each do |v|
 h=head.zip(v).to_h;sz=[]
 [1,2].each do |i|
  b=h[i==1 ? 'budget_i' : 'budget_j'].to_i
  bs=case h['mechanism'];when 'neutral','rotation';%w[0];when 'flat';%w[0 1];else;h['grid']=='fine' ? %w[0 1/2 1 3/2 2 5/2 3] : %w[0 1/2 1 3];end
  bs=bs.select{|x|Rational(x)<=b};ids=h['menu']=='full' ? (0..13).to_a : main
  ids.each{|s|bs.each_with_index{|bid,k|put(af,[v[0],i,s*10+k,s,bid]);count+=1}}
  sz<<ids.size*bs.size
 end
 profiles+=sz[0]*sz[1]
end
af.close
puts "ROSTER_PASS #{phys.size} physical, #{n} cells, #{count} action records, #{profiles} ordered profiles"
