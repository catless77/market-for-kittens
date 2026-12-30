require_relative 'engine'
def ck(name,v);raise "CHALLENGE_FAIL #{name}" unless v;puts "PASS #{name}";end
base={'rho'=>'0','eta'=>'0','e'=>'8','tech'=>'quality','negative'=>'0','regime'=>'fixed','demand'=>'constant','reach'=>'open','seed'=>'zero','novelty'=>'1','carry'=>'3/4','paid'=>'0','p_ready_increment'=>'0'}
g=Game.new(base.merge('tech'=>'off'));p=[g.primitive(rat(0)),g.primitive(rat(1))];s=g.state;h=[]
8.times{gen,leak,uniq,v,s=g.period(p,s,rat(24));h<<[gen,leak,uniq,v]}
ck('zero-referral repeated period is stationary with zero state',h.uniq.size==1&&s.all?{|a|a==[0,0,nil]})
g=Game.new(base,nil);p=[g.primitive(rat(0)),g.primitive(rat(1))]
gen,out,uniq,v,s=g.period(p,[[rat(9),rat(0),nil],[rat(3),rat(0),nil]],rat(6))
ck('fixed-total proportional rationing and conservation',gen==0&&out==0&&uniq==6&&v[0][5]==rat('9/2')&&v[1][5]==rat('3/2'))
g=Game.new(base.merge('negative'=>'1/2'));p=[g.primitive(rat(0)),g.primitive(rat(1))]
gen,leak,uniq,v,s=g.period(p,[[rat(3),rat(5),nil],[0,0,nil]],rat(0))
ck('negative cancellation consumed in both stocks, exact regression',v[0][3]==3&&v[0][4]==0&&v[0][5]==0&&v[0][22]==rat('1/2')&&s[0]==[0,rat('3/2'),nil])
g=Game.new(base.merge('reach'=>'12','novelty'=>'1/2'));p=[g.primitive(rat(0)),g.primitive(rat(1))]
gen,leak,uniq,v,s=g.period(p,[[0,0,rat(1)],[0,0,rat(0)]],rat(24))
ck('finite reach consumes at most remaining distinct contacts',v[0][18]>1&&v[0][19]==1&&v[1][19]==0&&s[0][2]==0&&s[1][2]==0)
g=Game.new(base.merge('paid'=>'2'));p=[g.primitive(rat(0)),g.primitive(rat(1))]
gen,leak,uniq,v,s=g.period(p,g.state,rat(0))
ck('paid acquisition charged even with zero enrollments',v[1][14]==0&&v[1][16]==-5&&v[1][17]==0)
g=Game.new(base.merge('regime'=>'additional'));p=[g.primitive(rat(0)),g.primitive(rat(1))]
gen,leak,uniq,v,s=g.period(p,[[rat(10),0,nil],[0,0,nil]],rat(0))
ck('additional referrals create contacts at zero generic demand',gen==0&&uniq==4&&v[0][5]==4&&v[0][14]==3&&v[0][21]==rat('3/2')&&v[0][23]==rat('39/4'))
g=Game.new(base);p=[g.primitive(rat(0)),g.primitive(rat(1))]
gen,leak,uniq,v,s=g.period(p,g.state,rat(24))
ck('recommendations from admitted cohorts not raw or uncapped leads',v[1][11]+v[1][12]+v[1][13]==v[1][14]&&v[1][17]==2*v[1][15]&&v[1][5]==0&&v[1][19]==s[1][0])
g1=Game.new(base.merge('carry'=>'0'));g2=Game.new(base)
p=[g1.primitive(rat(0)),g1.primitive(rat(1))];start=[[rat(10),rat(0),nil],[0,0,nil]]
a=g1.period(p,start,rat(24));b=g2.period(p,start,rat(24))
ck('only pending undelivered contacts receive carryover',a[3][0][14]==b[3][0][14]&&b[4][0][0]-a[4][0][0]==rat('9/2'))
g=Game.new(base.merge('paid'=>'2','negative'=>'1/2','reach'=>'12'));p=[g.primitive(rat('1/4')),g.primitive(rat('3/4'))];st=[[rat(4),rat(1),rat(8)],[rat(2),rat(3),rat(10)]]
a=g.period(p,st,rat(12));b=g.period(p.reverse,st.reverse,rat(12))
ck('label permutation with full state transposed',a.take(3)==b.take(3)&&a[3]==b[3].reverse&&a[4]==b[4].reverse)
g=Game.new(base.merge('tech'=>'volume','p_ready_increment'=>'1'));p=[g.primitive(rat(0)),g.primitive(rat(1))]
ck('isolated intervention changes P ready rate only',p[0][13..14]==[2,1]&&p[1][13..14]==[1,1])
g=Game.new(base.merge('regime'=>'fixed'));p=[g.primitive(rat(0)),g.primitive(rat(1))]
a=g.period(p,[[rat(6),0,nil],[rat(2),0,nil]],rat(0))
ck('fixed zero demand defers undispatched requests',a[0]==0&&a[2]==0&&a[3].sum{|v|v[14]}==0&&a[4][0][0]==rat('9/2'))
puts 'CHALLENGE_PASS 11 targeted exact behavioral checks'
