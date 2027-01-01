"""Separate exact row and guard accounting, assuming the full role and
face checks. No imports from the original stamp or verification programs."""
from collections import Counter
from fractions import Fraction as Q
from math import factorial
from pathlib import Path
from copy import deepcopy
import json

def need(x,why):
    if not x: raise ValueError(why)

def rows(z):
    # Expand actual individual fingers, including both opposite gates.
    n=z['rows']
    family={'L':'line','H':'line','A':'out','B':'out'}
    for i in range(n):
        family.update({(i,w):'cell' for w in 'XY'})
    loss=Counter()
    pins=Counter()
    line=Counter()
    for i in range(n+1):
        for p,d,g,s,count in z['cell' if i<n else 'sense']:
            code=(p,s if s in ('0','V','S') else 'access')
            weight={('n','0'):(125,75,None),('p','V'):(125,75,None),
                    ('n','access'):(72,None,150),('n','S'):(200,200,None)}[code]
            for _ in range(count):
                for j,(label,amount) in enumerate(zip((d,g,s),weight)):
                    node=(i,label) if label in 'XY' else label
                    if amount is None:
                        need(node not in family,'eliminated state')
                        continue
                    need(node in family,'unknown pin')
                    loss[node]+=Q(amount,100)
                    pins[node]+=1
                    if family[node]=='line':
                        # Units 1e-10 mA, inward at high voltage.
                        line[node]+={('access',0):2,('S',1):-1}[code[1],j]
    need(set(family)==set(pins),'missing row')
    need(min(line['L'],line['H'])>0,'upper line face')
    need(all(0<a<=b<=200 for _,_,(a,b) in z['switches']),'switch sign')
    sh=z['shunts']
    margin={j:sh[f][0]-loss[j] for j,f in family.items()}
    diag={j:sh[f][1]+8*pins[j] for j,f in family.items()}
    need(min(margin.values())>0,'no contraction')
    need(max(pins.values())<100 and max(diag.values())<=443,'pin or diagonal cap')
    return min(margin.values()),max(diag.values()),len(family),line['L']

def bounds(z):
    l,h=z['supply']
    a,b=z['offset']
    t,u=z['temp']
    need(970<=l<=h<=1030 and -25<=a<=b<=25 and 0<=t<=u<=85,'bias box')
    need(-160 < -90 and h+90 < 1180,'non-interior launch')
    need(l-1180>=-220 and h+160<=1200 and l-1180-b>=-250 and h+160-a<=1230,'p bias')

def leaves(y,v,t):
    tag,h,q=y
    if tag=='path':
        yield q
        return
    need(tag in ('V','T') and len(q)==2,'tree')
    a,b=v if tag=='V' else t
    need(a<h<b,'empty region')
    for branch,span in zip(q,[(a,h),(h,b)]):
        yield from leaves(branch,span if tag=='V' else v,span if tag=='T' else t)

def guardproof(tag,z,claim):
    bounds(z)
    stamp,kind,clock,body=claim
    need(stamp==z,'wrong circuit')
    count=0
    low,high=1180,-160
    if tag in 'GH':
        need(kind=='blocked' and len(body)==2,'missing trap')
        paths=[('off',body[0][1]),('trap',body[1][1])]
        need(len(paths[1][1])==1,'time-dependent trap')
        need(-paths[1][1][0][4]=={'G':856,'H':928}[tag],'wrong barrier')
        cycle=84 # minimum legal frame
    else:
        need(kind=='schedule' and len(body)==5,'missing command')
        paths=[(op,steps) for op,tree in zip(['off','idle','read','same','flip'],body)
               for steps in leaves(tree,z['supply'],z['temp'])]
        cycle=clock[0]
    for op,steps in paths:
        n=2 if op=='off' else 6
        need(steps and steps[-1][0]==0 and all(r[0]>0 for r in steps[:-1]),'dwell')
        elapsed=0
        for r in steps:
            need(len(r)==3+6*n,'malformed guard')
            for j in range(n):
                u,l=r[3+2*j:5+2*j]
                need(-160 < -l <= u < 1180,'guard reaches clamp')
                low,high=min(low,-l),max(high,u)
            elapsed+=r[0]
            count+=1
        need(elapsed<=cycle*1000,'incomplete coverage')
    return count,low,high

def main():
    z0=Q(21,100)
    need(2*Q(1,8)**15/factorial(15)<Q(1,10**23),'exp remainder')
    need(z0**26/(27*(1-z0*z0))<Q(1,10**19),'log remainder')
    a,b,n,nodes=1180,-160,0,0
    results=[]
    for tag in 'ABCDEFGH':
        z=json.loads(Path('cases',tag+'.json').read_bytes())
        p=json.loads(Path('final',tag+'.json').read_bytes())
        margin,top,num,pay=rows(z)
        count,l,h=guardproof(tag,z,p)
        a,b,n,nodes=min(a,l),max(b,h),n+count,nodes+num
        results.append((margin,tag,top))
        print(tag,'rows',num,'min fF',margin,'diag cap',top,'line high >',pay,'x 1e-10 mA')
        if tag=='E':
            bad=deepcopy(z)
            bad['shunts']['line'][0]=38
            try: rows(bad)
            except ValueError as e: need(str(e)=='no contraction','wrong refusal')
            else: raise ValueError('accepted lost row margin')
        if tag=='G':
            bad=deepcopy(p)
            bad[3][1][1][0][3]=1180
            try: guardproof(tag,z,bad)
            except ValueError as e: need(str(e)=='guard reaches clamp','wrong refusal')
            else: raise ValueError('accepted clamp contact')
    need((a,b,n)==(-137,1166,4936),'guard census')
    need(min(results)==(Q(36,25),'E',443),'minimum row')
    print(nodes,'nodes,',2*nodes,'faces,',n,'guards in',a,b,'mV')
    print('Contraction factor',1-min(results)[0]/512,'| rejected E 38 fF and G clamp contact')
if __name__=='__main__': main()
