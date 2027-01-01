"""Integer proof obligations tying the gradient cover to the checked netlists.
Run from the parent directory after the terminal and gradient checkers.
"""
import json, sys
from pathlib import Path
from collections import defaultdict
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from check import deck, load, require

# Units for loss and self are hundredths of fF. Check both incidences
# even when they happen to connect the same pair of nodes.
def expand(z):
    loss, count = defaultdict(int), defaultdict(int)
    def stamp(name, cost, m):
        count[name] += m
        loss[name] += cost*m
    def wire(dev,i):
        pol,d,g,s,m = dev
        suffix = lambda w: w+str(i) if w in 'XY' else w
        if s in ['0','V']:
            stamp(suffix(d),125,m)
            stamp(suffix(g),75,m)
        elif g=='W':
            stamp(d,72,m)
            stamp(suffix(s),150,m)
        elif s=='S':
            stamp(d,200,m)
            stamp(g,200,m)
        else:
            raise ValueError('unknown role')
    for i in range(z['rows']):
        for dev in z['cell']: wire(dev,i)
    for dev in z['sense']: wire(dev,None)
    require(len(count)==2*z['rows']+4,'node count')
    kind=lambda n: 'cell' if n[0] in 'XY' else 'line' if n in 'LH' else 'out'
    mins,top={},0
    for name,n in count.items():
        k=kind(name)
        low,high=z['shunts'][k]
        margin=100*low-loss[name]
        require(margin>0 and high+8*n<=512,'no contraction '+name)
        mins[k]=min(mins.get(k,margin),margin)
        top=max(top,high+8*n)
    return mins,top

def paths(tree):
    if tree[0]=='path':
        yield tree[2]
    else:
        for child in tree[2]: yield from paths(child)

def check(tag):
    z=deck(load('cases/'+tag+'.json'))
    bound,kind,clock,proof=load('final/'+tag+'.json')
    require(z==bound and kind==('schedule' if tag in 'ABCDEF' else 'blocked'),'identity')
    Vlo,Vhi=z['supply']
    require(970<=Vlo<=Vhi<=1030 and z['offset'][1]<=25,'supply, shift')
    require(0<=z['temp'][0]<=z['temp'][1]<=85,'temperature')
    require(-160 < -90 and Vhi+90 < 1180,'start')
    require(Vlo-1180>=-220 and Vhi+160<=1200 and
            Vlo-1205>=-250 and Vhi+185<=1230,'reflection')
    # W in [0,V], tail in [0,V], all other gates are dynamic.
    plan=[step for tree in proof
          for path in (paths(tree) if kind=='schedule' else [tree[1]])
          for step in path]
    low=0
    high=0
    for row in plan:
        require(len(row) in (15,39),'step')
        n=(len(row)-3)//3
        g=row[3:3+n]
        low=min(low,-max(g[1::2]))
        high=max(high,max(g[::2]))
    require(-160<low and high<1180 and plan,'strict guard containment')
    m,cap=expand(z)
    # Independent count by row family.
    pd,pu,ax=(z['cell'][i][4] for i in (0,1,4))
    n,p=(z['sense'][i][4] for i in (0,2))
    direct=[100*z['shunts'][k][0]-cost for k,cost in zip(
        ('cell','line','out'),(200*(pd+pu)+150*ax,72*z['rows']*ax+200*n,200*(p+n)))]
    require(direct==[m[k] for k in ('cell','line','out')],'counts')
    print(tag,'steps',len(plan),'mV',low,high,'minima/0.01fF',*direct,'diag<=',cap,'fF')
    return min(direct),cap,len(plan)

if __name__=='__main__':
    result=[check(tag) for tag in 'ABCDEFGH']
    print('min margin /0.01fF',min(a for a,_,_ in result),'max diag fF',
          max(b for _,b,_ in result),'steps',sum(n for _,_,n in result))
    z=deck(load('cases/E.json'))
    z['shunts']['line'][0]=4
    try: expand(z)
    except ValueError as e: print('reduced line shunt, rejected:',e)
    else: raise RuntimeError('did not detect reduced margin')
