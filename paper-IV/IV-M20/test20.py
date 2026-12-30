"""Non-vacuous checks against mutations of the exact threshold evidence."""
from audit20 import inputs,validation
def main():
    data=inputs()
    cases=[
        ('claimed lower endpoint shifted',0,0,'certified_lower_cost','1'),
        ('invalid upper endpoint',0,0,'certified_upper_cost','0'),
        ('flipped adoption classification',1,0,'status','BROKEN'),
        ('wrong decision locator',1,0,'best_witness_row','-1'),
        ('gate summary count',2,0,'CERTIFIED_ADOPT','0'),
        ('nominal delivery accounting',3,next(i for i,r in enumerate(data[3]) if r['radius']=='0'),'floor_pass','0'),
    ]
    n=0
    for name,i,j,key,val in cases:
        row=data[i][j];old=row[key]
        assert old!=val,(name,'inoperative mutant')
        row[key]=val
        try:validation(*data)
        except ValueError as ex:print('KILLED',name, str(ex)[:100],flush=True);n+=1
        else:raise AssertionError(('SURVIVED',name))
        finally:row[key]=old
    assert n==len(cases)
    print(f'PASS {n}/{len(cases)} evidence mutants rejected')
if __name__=='__main__':main()
