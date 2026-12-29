"""Pure accounting and regime semantics used by the primary optimizer."""
from fractions import Fraction as Q
Z=Q(0)
def cost(price,tier):
    assert price>=Z
    weight=Q(tier['weight']);assert weight>=Z
    return price*weight
def net(gross,c):
    assert c>=Z
    return gross-c
def admitted(z,c):
    return z['firm']>=c and z['joint']>=c
def thresholds(obj,c,target):
    assert obj in ('firm','joint')
    return (target,c) if obj=='firm' else (c,target)
def pieces(tier,model):
    d=Q(tier['radius'])
    if tier['name']=='off':
        assert d==Z and Q(tier['weight'])==Z
        return (('off',Z,Z,(Z,Z),(Z,Z)),)
    return model.pieces(d)
