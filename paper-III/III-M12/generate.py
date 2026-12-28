"""Generate manuscript tables from exact admitted predecessor CSVs, no empirical estimation."""
import csv, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent
def read(m,n):
    return list(csv.DictReader((ROOT/'evidence'/f'III-M{m:02d}'/'generated'/n).open()))
def fmt(x, factor=100, digits=2):
    return f'{float(x)*factor:.{digits}f}'
def rowsfile(out,name,rows):
    (out/name).write_text(''.join(' & '.join(map(str,row))+r' \\'+'\n' for row in rows))
def main(out):
    out.mkdir(parents=True,exist_ok=True)
    rowsfile(out,'witness.tex',[[r['world'],r['N'],r['published'],fmt(r['public_adverse_fraction']),fmt(r['cohort_adverse_fraction']),fmt(r['cohort_start_fraction'])] for r in read(1,'publication-witnesses.csv')])
    rowsfile(out,'opening.tex',[[label,*(fmt(r[k]) for k in ('J','E','K','FRESH'))] for label,r in zip(('Deadline witness','Ever-entry witness'),read(2,'II-M38-opening-metrics.csv'))])
    caps={r['unseen_cap']:r for r in read(3,'coverage-sensitivity.csv')}
    rowsfile(out,'coverage.tex',[[cap,fmt(caps[cap]['lower']),fmt(caps[cap]['upper'])] for cap in ('0','20','50','100','Inf')])
    margins={r['scenario']:r for r in read(3,'aggregate-margin-sensitivity.csv')}
    rowsfile(out,'margins.tex',[[label,fmt(margins[key]['lower']),fmt(margins[key]['upper'])] for key,label in [('size_only','Size only'),('group_bound','Group interval'),('public_bound','Visibility interval'),('both_bounds','Both intervals'),('both_exact','Both exact')]])
    names={'neutral':'Neutral visibility; loss 4','linked':'Linked visibility; loss 4','linked_L3':'Linked visibility; loss 3','partial_resolution':'Partial resolution','resolution_independent':'Independent resolution','quality_retention':'Retention improves quality','quality_both':'Both improve quality','outcome_correlated_evaluation':'Outcome-correlated evaluations','reversed_resolution':'Reversed resolution mapping','low_effort_effect':'Smaller effort effects','high_effort_cost':'Higher effort costs'}
    pub=read(5,'publication-summary.csv')
    rowsfile(out,'publication.tex',[[names[r['scenario']],r['uniform_unique'].replace('NONE','No uniform choice'),r['vertex_choices'].replace(';',', ')] for r in pub])
    split=sorted([r for r in read(5,'split-fee-summary.csv') if float(r['placement_cost'])==float(r['retention_cost'])==.04],key=lambda r:float(r['fee_first_stay']))
    rowsfile(out,'split.tex',[[f"{100*float(r['fee_first_stay']):.0f}",dict(x.split(':') for x in r['vertex_choices'].split(';')).get('placement','0'),dict(x.split(':') for x in r['vertex_choices'].split(';')).get('both','0')] for r in split])
    rebate={tuple(float(r[k]) for k in ('initial_cash','deposit','rebate','fee_work','fee_stay')):r for r in read(5,'rebate-timing-summary.csv')}
    rowsfile(out,'rebate.tex',[[f'{c:g}, {d:g}, {g:g}',f'{fw:g}/{fs:g}',fmt(rebate[c,d,g,fw,fs]['min_delta_E'])+' to '+fmt(rebate[c,d,g,fw,fs]['max_delta_E']),fmt(rebate[c,d,g,fw,fs]['min_delta_B'])+' to '+fmt(rebate[c,d,g,fw,fs]['max_delta_B'])] for c,d,g,fw,fs in [(3,1,1,1,0),(3,1.5,.5,1,0),(5,1,1,.5,.5)]])
    bp=[float(r['reputation_loss_tie']) for r in read(5,'publication-breakpoints.csv')]
    (out/'numbers.tex').write_text(r'\newcommand{\minTie}{'+f'{min(bp):.5f}'+'}\n'+r'\newcommand{\maxTie}{'+f'{max(bp):.5f}'+'}\n')
    left=(out/'coverage.tex').read_text().splitlines(); right=(out/'margins.tex').read_text().splitlines()
    (out/'coverage-margins.tex').write_text(''.join(a[:-2]+' & '+b+'\n' for a,b in zip(left,right)))
    with (out/'M08-benefit-and-thresholds.csv').open() as f:
        gains={r['metric']:r for r in csv.DictReader(f)}
    with (out/'numbers.tex').open('a') as f:
        f.write(r'\newcommand{\minExit}{'+f"{float(gains['exit_tie']['minimum']):.5f}"+'}\n')
        f.write(r'\newcommand{\maxExit}{'+f"{float(gains['exit_tie']['maximum']):.5f}"+'}\n')
    rowsfile(out,'new-gains.tex',[[label,fmt(gains[key]['minimum']),fmt(gains[key]['maximum'])] for key,label in [('delta_J','Ever entry'),('delta_E','Deadline employment'),('delta_K','Final stay'),('delta_work','First paid work')]])
    with (out/'M08-isolated-sensitivity.csv').open() as f:
        quality=[r for r in csv.DictReader(f) if r['case'].startswith('quality_')]
    rowsfile(out,'new-quality.tex',[[fmt(r['rho'],digits=0),r['none'],r['placement']] for r in quality])
    names = ('new-gains','new-quality','witness','opening','coverage','margins','publication','split','rebate','coverage-margins')
    fragments = [(out/(name+'.tex')).read_text() for name in names]
    (out/'table-macros.tex').write_text(''.join('\\newcommand{\\'+name.title().replace('-', '')+'Rows}{%\n'+fragment+'}\n' for name,fragment in zip(names,fragments)))
if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'generated')
