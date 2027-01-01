"""Tabulate checkpointed timings, never infer a NO from a missing plan."""
from pathlib import Path
from fractions import Fraction
import sys,math
from check import load

def ratio(a,b):
    return f'{(10000*a+b-1)//b/10000:.4f}'

def report(folder):
    records=[load(Path(folder,tag+'.result')) for tag in 'ABCDEFGH']
    print('| Case | Decision | C | F | P | Read recovery | Write recovery | Gap mV | Sim C | Ratio ↑ | Solve s | Sim s |')
    print('|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    ratios=[]
    for x in records:
        sim=x.get('sim',{})
        base=sim.get('C',0)
        if x['result']=='YES':
            c,f,w=x['C'],x['F'],x['P']
            r=ratio(c,base) if base else '—'
            if base:ratios.append(Fraction(c,base))
            vals=[c,f,w,c-60-f,c-36-w,x['gap_mV'],base or '—',r]
        else:
            vals=['—']*6+[base or '—','—']
        print('|',' | '.join(map(str,[x['case'],x['result'],*vals,x['seconds'],sim.get('seconds','—')])),'|')
    print()
    print(sum(x['result']!='UNKNOWN' for x in records),'decisions.')
    if ratios:
        r=max(ratios)
        print('Maximum ratio',r,'≤',ratio(r.numerator,r.denominator)+'.')
    print('Total solve time %.5f s.'%sum(x['seconds'] for x in records))
    print()
    for x in records:
        if x['result']=='NO':print('*',x['case'],'blocks at',x['corner'][0],'mV and',x['corner'][1],'°C. X stays above',x['X_min'],'mV.')
        if x['result']=='UNKNOWN':print('*',x['case'],'was unresolved.',x.get('reason',x.get('rejected')))
if __name__=='__main__':report(sys.argv[1])
