"""Render endpoint summaries of verified files. No interpolation of waveforms."""
from pathlib import Path
import sys
from check import load
def table(labels,rows):
    for row in [labels,['---']*len(labels),*rows]:
        print('|',' | '.join(map(str,row)),'|')
    print()

def leaves(tree,r):
    key,x,b=tree
    if key=='path':
        yield r,b
    else:
        k=0 if key=='V' else 2
        a,c=r.copy(),r.copy()
        a[k+1],c[k]=x,x
        yield from leaves(b[0],a)
        yield from leaves(b[1],c)

def render(folder):
    folder=Path(folder)
    print('# Handoff audit\n')
    print('Each row gives the latest proved return in ps for each obligation. The last step then covers every remaining duration. The cycle includes both clock-grid rounding and the minimum recovery rule.\n')
    cases=[load(folder/(tag+'.result')) for tag in 'ABCDEF']
    obligations=['Off row','Idle','Read','Same write','Flip write']
    table(['Cell',*obligations,'Cycle'],[[x['case'],*(f'{u/1000:g}' for u in x['ready_fs']),x['C']] for x in cases])
    print('The smallest inner margin in mV at return, across both signs of every applicable voltage and all covering leaves, follows. Zero is allowed by closed containment. Each of the charge tests used to prove a tighter exit or exclude contact is strict.\n')
    table(['Cell',*obligations],[[x['case'],*x['slack_mV']] for x in cases])
    print('## How to use A\n')
    z,_,(c,f,p),claims=load(folder/'A.json')
    print(f'For A, release for a read at 0, raise W over 0–12, start sense at {f}, sample anywhere from {f+44} through {f+48}, then lower W and enable over {f+48}–{f+60}. Reapply precharge and reset at {f+60}. For a write, drive data from 0 through {36+p}, raise W over 12–24, hold through {24+p} and lower over {24+p}–{36+p}. Precharge resumes at {36+p}. The next command in either case can start at {c}.\n')
    print('These are the final certified voltage boxes in mV for canonical polarity. All use X low and Y high on exit. Supply ranges from '+str(z['supply'][0])+' to '+str(z['supply'][1])+' mV. Swap each pair for the other polarity. The off-row proof shares the physical lines with the active proof.\n')
    rows=[]
    for label,node in zip(obligations,claims):
        for r,b in leaves(node,z['supply']+z['temp']):
            n=(len(b[-1])-3)//3
            e=b[-1][3+n:3+n*2]
            rows.append([label,*[f'{-e[j+1]}…{e[j]}' for j in range(0,n,2)],*['—']*((12-n)//2)])
    table(['Phase','X','Y','L','H','A','B'],rows)
    print('## Work by cell\n')
    print('The five coverage counts follow the same column order as above. A device query can require many interval subdivisions. Values are from fresh checking in the timed solve.\n')
    table(['Cell','Leaves','Steps','Device queries','Interval boxes','Check s'],[[x['case'],'/'.join(map(str,x['regions'])),sum(len(body) for tree in load(folder/(x['case']+'.json'))[3] for _,body in leaves(tree,[0]*4)),x['queries'],x['boxes'],x['check']] for x in cases])
    print('## Shortest sampled schedules\n')
    print('The test uses implicit trapezoids and five fixed launches per operation. F is the sense start. P is the full-height write plateau. Times are ps.\n')
    table(['Cell','C','F','P'],[[x['case'],*(x['sim'][k] for k in ['C','F','P'])] for x in cases])
if __name__=='__main__':render(sys.argv[1])
