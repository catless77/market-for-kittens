require_relative 'engine'
def ck(name,v);raise "CHALLENGE_FAIL #{name}" unless v;puts "PASS #{name}";end
base={'rho'=>'0','beta'=>'0','lambda'=>'0','eta'=>'0','D'=>'12','e'=>'8','k'=>'0','mix'=>'delivery'}
flat=Game.new(base.merge('rho'=>'1'))
xs=(0..32).map{|i|Rational(i,32)}
ck('exact all-action tie without monetized promotion under spare capacity',xs.product(xs).all?{|x,y|flat.value(x,flat.primitive(y))==0})
cost=Game.new(base.merge('rho'=>'1','k'=>'2'))
ck('strict P with costly unproductive promotion',xs.product(xs).all?{|x,y|cost.value(x,cost.primitive(y))==-2*x})
g=Game.new(base.merge('rho'=>'1','lambda'=>'1'))
ck('informational content complementarity interior vertex beats pure delivery',g.quality(Rational(3,16))==Rational(233,256)&&g.quality(0)==Rational(7,8)&&g.quality(1)==Rational(1,4))
g0=Game.new(base);g1=Game.new(base.merge('lambda'=>'1','beta'=>'4'))
ck('rho=0 informational mechanisms are exact null',xs.all?{|x|g0.primitive(x)==g1.primitive(x)})
g=Game.new(base.merge('rho'=>'1/2','lambda'=>'1','beta'=>'4','eta'=>'4','D'=>'24','e'=>'24','k'=>'2'))
ck('resource conservation and domain at extreme parameters',xs.all?{|x|a=g.primitive(x);a.take(5).sum==1&&a[5].between?(0,1)&&a[7].between?(0,1)})
g0=Game.new(base.merge('D'=>'24','e'=>'24'));g1=Game.new(base.merge('D'=>'24','e'=>'24','k'=>'2'))
ck('cost-only shift exact for arbitrary rival',xs.product(xs).all?{|x,y|g1.value(x,g1.primitive(y))-g0.value(x,g0.primitive(y))==-2*x})
g=Game.new(base.merge('D'=>'24','e'=>'24'));y=Rational(23,32);v=xs.map{|x|g.value(x,g.primitive(y))};a,b,c,ok,parts=g.certificate(g.primitive(y),xs[v.index(v.max)],v.max)
ck('cap-kink off-grid deviation with strict positive gain',a!=y&&b-g.value(y,g.primitive(y))>Rational(1,10)&&c-b<=Rational(1,100)&&ok==1)
ck('exact full interval cover',parts.first[0]==0&&parts.last[1]==1&&parts.each_cons(2).all?{|p,q|p[1]==q[0]})
ck('enclosure bounds samples and endpoints',parts.all?{|l,r|[l,(l+r)/2,r].all?{|x|g.value(x,g.primitive(y))<=g.upper(l,r,g.primitive(y))}})
ck('capacity and outside leakage active',g.outcome(g.primitive(1),g.primitive(1))[1]>g.outcome(g.primitive(1),g.primitive(1))[2]&&g.outcome(g.primitive(0),g.primitive(0))[0]*2<24)
puts 'CHALLENGE_PASS 10 targeted exact behavioral checks'
