"""Verify actual PGFplots PDF vector geometry against exact class thresholds.
Not a general PDF renderer or adversarial document security guarantee.
For the sealed figure layout, require the intended clip frame, both strokes and marker.
"""
from pathlib import Path
from fractions import Fraction
import csv,math
from pypdf import PdfReader
from pypdf.generic import ContentStream
ROOT=Path(__file__).resolve().parent
def check(path):
    def require(ok,label):
        if not ok:raise ValueError('figure geometry: '+label)
    reader=PdfReader(path,strict=True)
    pages=[page for page in reader.pages if 'Figure 1:' in page.extract_text()]
    require(len(pages)==1,'unique chart page')
    ops=ContentStream(pages[0].get_contents(),reader).operations
    color=None;path=[];ctm=[];stack=[];clip=None;frames=[];strokes=[];markers=[]
    colors=[(.03137,.49805,.50980),(.73724,.48235,.15686)]
    def is_color(c,d):return c is not None and len(c)==3 and max(abs(x-y) for x,y in zip(c,d))<.00003
    for vals,op in ops:
        v=tuple(map(float,vals)) if op in (b'cm',b'RG',b'm',b'l',b'c',b're') else ()
        if op==b'q':stack.append((color,ctm.copy(),clip))
        elif op==b'Q':color,ctm,clip=stack.pop()
        elif op==b'cm':ctm.append(v)
        elif op==b'RG':color=v
        elif op in (b'G',b'K'):color=None
        elif op in (b'm',b'l',b'c',b're',b'h'):path.append((op,v))
        elif op in (b'W',b'W*'):
            clip=(tuple(path),tuple(ctm));frames.append(clip)
        elif op in (b'S',b's',b'f',b'f*',b'B',b'B*',b'b',b'b*',b'n'):
            for idx,c in enumerate(colors):
                if is_color(color,c) and len(path)>10:
                    strokes.append((idx,op,tuple(path),tuple(ctm),clip))
            if is_color(color,(.09413,.2,.28235)) and op==b'B' and sum(o==b'c' for o,_ in path)==4:
                markers.append((tuple(path),tuple(ctm)))
            path=[]
    require(len(frames)==1 and len(strokes)==2 and len(markers)==1,'clip, curve and marker cardinalities')
    shape,transform=frames[0]
    require(tuple(o for o,_ in shape)==(b'm',b'l',b'l',b'l',b'h'),'rectangular plot clip')
    pts=[p for _,p in shape[:-1]]
    (x0,y0),(x1,y1),(x2,y2),(x3,y3)=pts
    require(abs(x0)<.0001 and abs(y0)<.0001 and abs(y1)<.0001 and abs(x3)<.0001 and x1==x2 and y2==y3,'origin and frame orientation')
    width,height=x1,y2
    require(359<width<360 and 96<height<98,'expected physical plot extent')
    require(all(t[:4]==(1.,0.,0.,1.) for t in transform),'plot has translation-only CTM')
    with (ROOT/'editorial/parameter-region.csv').open() as f:
        values=[Fraction(r['lambda_star_exact']) for r in csv.DictReader(f)]
    require(len(values)==800,'exact boundary data cardinality')
    bounds=(min(values),max(values));seen=set()
    for idx,op,curve,ct,cl in strokes:
        require(idx not in seen and op==b'S' and ct==transform and cl==frames[0],'curve stroke identity, local frame and clipping')
        seen.add(idx)
        require(len(curve)==90 and curve[0][0]==b'm' and all(o==b'l' for o,_ in curve[1:]),'90 straight-line samples each')
        for i,(_,point) in enumerate(curve):
            x=.65*i/89
            ex=width*x/.65;ey=height*(4*float(bounds[idx])/(1-x))/7
            # TeX fixed-point arithmetic and sampled PGF math introduce small rounding.
            require(abs(point[0]-ex)<.025 and abs(point[1]-ey)<.025,f'curve {idx+1}, sample {i+1}: observed {point}, expected {(ex,ey)}')
    shape,ct=markers[0]
    require(ct==transform,'baseline marker frame')
    coords=[p for o,p in shape if o in (b'm',b'c')]
    xs=[v for p in coords for v in p[::2]];ys=[v for p in coords for v in p[1::2]]
    require(abs((max(xs)+min(xs))/2-width*.25/.65)<.025 and abs((max(ys)+min(ys))/2-height*4/7)<.025,'baseline marker location')
    print('PASS Figure 1 vector geometry: 180 samples against exact boundary data, plot clip and baseline marker')
if __name__=='__main__':
    import sys
    check(Path(sys.argv[1]))
