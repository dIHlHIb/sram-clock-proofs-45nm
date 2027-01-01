"""Check a column proof from scratch. No generator code, device samples or saved bounds needed."""
import ctypes as C
import json
import os
import sys
from functools import lru_cache
from pathlib import Path

def require(ok, reason):
    if not ok:
        raise ValueError(reason)

def obj(items):
    require(len(dict(items)) == len(items), "duplicate field")
    return dict(items)

def load(path):
    require(Path(path).stat().st_size < 80_000_000, "file size")
    return json.loads(Path(path).read_bytes(), object_pairs_hook=obj)

def integer(x, a, b):
    require(type(x) is int and a <= x <= b, "integer range")
    return x

def vector(row, n):
    require(type(row) is list and len(row) == n, "vector length")
    return row

def ceil(x,d):
    return -((-x)//d)

class Device:
    def __init__(self):
        lib = C.CDLL(str(Path(os.environ["BUILD"]).resolve()/"oracle.so"))
        lib.cold.restype = None
        lib.cold()
        self.f = lib.upper
        self.f.argtypes = [C.POINTER(C.c_int)] + [C.c_int]*5 + [C.POINTER(C.c_int)]
        self.visits = self.queries = 0
        self.call = lru_cache(120000)(self.upper)

    def upper(self,t,T,p,j,s,q,d,D,g,G,b,B,pad):
        require(-2000 <= d <= D <= 2500 and -2000 <= b <= B <= 2500
                and -2000 <= g <= G <= 2500, "device domain")
        val = C.c_int()
        count = self.f((C.c_int*8)(t,T,d,D,g,G,b,B),p,j,s,q,pad,C.byref(val))
        require(count > 0, "interval subdivision")
        self.queries += 1
        self.visits += count
        return val.value


def deck(z):
    require(type(z) is dict and set(z)==set('rows supply temp offset shunts cell sense switches'.split()),'fields')
    integer(z['rows'],2,256)
    def interval(a,l,h):
        x,y=vector(a,2)
        integer(y,integer(x,l,h),h)
    interval(z['supply'],900,1100)
    interval(z['temp'],0,85)
    interval(z['offset'],-60,60)
    require(sum(z['offset'])==0,'symmetric offsets')
    sh=z['shunts']
    require(type(sh) is dict and set(sh)=={'cell','line','out'},'loads')
    for a in sh.values():
        interval(a,4,250)
    for s,name,ports in zip(vector(z['switches'],3),['pre','write','reset'],['LH','LH','AB']):
        role,pair,g=vector(s,3)
        require(role==name and pair==ports,'switch wiring')
        interval(g,1,200)
    for block,pattern,duals in [('cell','nXY0 pXYV nYX0 pYXV nLWX nHWY',[(0,2),(1,3),(4,5)]),
                                ('sense','nAHS nBLS pABV pBAV',[(0,1),(2,3)])]:
        groups=z[block]
        for row,names in zip(vector(groups,len(pattern.split())),pattern.split()):
            require(vector(row,5)[:4]==list(names),'DGS')
            integer(row[4],1,32)
        for j,k in duals:
            require(groups[j][4]==groups[k][4],'paired count')
    return z

def clock(op,t,u,p,v,V):
    # t,u in fs. Every switch boundary must be a cut in the certificate.
    rail,zero=(v,V),(0,0)
    def ramp(a,b):
        def level(x):
            return min(12000,max(0,x-a),max(0,b-x))
        samples=[level(y) for y in [t,u,a+12000,b] if t<=y<=u]
        return v*min(samples)//12000,ceil(V*max(samples),12000)
    if op=='trap':
        return (0,V),rail,'either',True,False
    if op=='read':
        f=p*1000
        require(not any(t<h<u for h in (f,f+44000,f+48000,f+60000)),'read edge')
        w=ramp(0,f+60000)
        # Use the exact complementary ramp, including both endpoint rails.
        def tail(x):
            return 12000-min(12000,max(0,x-f),max(0,f+60000-x))
        values=[tail(x) for x in (t,u,f+12000,f+48000) if t<=x<=u]
        source=v*min(values)//12000,ceil(V*max(values),12000)
        return w,source,'pre' if t>=f+60000 else None, t<f or t>=f+60000, f+44000<=t<f+48000
    if op in ('same','flip'):
        end=36000+1000*p
        require(not t<end<u,'write edge')
        return ramp(12000,end),rail,'pre' if t>=end else 'write',True,False
    return zero,rail,'pre',True,False

def path(z,call,op,region,period,p,proof):
    v,V,t,T=region
    trap,off=op=='trap',op=='off'
    qp,ip=vector(vector(proof,2)[0],2)
    integer(qp,100,40000)
    integer(ip,100,20000)
    steps=proof[1]
    require(type(steps) is list and 0<len(steps)<=5000,'plan size')
    nodes='XY' if off else 'XYLHAB'
    n=2*len(nodes)
    sh=z['shunts']
    caps=sh['cell'],sh['line'],sh['out']
    devices=z['cell']+([] if off else z['sense'])
    conduct={s:g for s,_,g in z['switches']}
    attach={x:[] for x in nodes}
    for group,(typ,D,G,S,mult) in enumerate(devices):
        for j,wire in enumerate([D,G,S]):
            if wire in attach:
                attach[wire].append((int(typ=='p'),j,(D,G,S),mult,group))
    W,S,drive,rst=(0,0),(v,V),'pre',True
    dur=0
    now=0
    def off_limit(start):
        return 164 if start<12000 else 120 if start<24000 else 90
    def stamp(i,b,q,orient=1):
        node=nodes[i//2]
        sign=orient*(1-2*(i%2))
        volt={'0':(0,0),'V':(v,V),'W':W,'S':S}
        for j,name in enumerate(nodes):
            volt[name]=(-b[2*j+1],b[2*j])
        if off:
            volt['L']=volt['H']=(-160,V+230)
        def terminal(pm,j,dgs,group,other=None):
            D,G,B=(volt[x] for x in dgs)
            offsets=z['offset']
            if trap:
                delta=offsets[int(group in (2,3,6,9))]
                offsets=delta,delta
            if other is not None:
                G=(0,0)
                B=other
            if pm:
                D=v-D[1],V-D[0]
                G=v-G[1],V-G[0]
                require(dgs[2]=='V','bulk')
                B=(0,0)
                offsets=-offsets[1],-offsets[0]
            u,w=offsets
            idle=other is not None or (off and j==2)
            tol=(min(qp,1800) if idle else qp) if q else (12 if j==1 else 35 if idle else ip if dur else min(400,ip))
            return call(t,T,pm,j,sign*(1-2*pm),q,*D,G[0]+u,G[1]+w,*B,tol)
        ans=0
        for pm,j,dgs,m,group in attach[node]:
            ans+=m*terminal(pm,j,dgs,group)
            if node in 'LH' and group in (4,5):
                # Same choice need not realize both maxima.
                ans+=m*(z['rows']-1)*max(terminal(pm,j,dgs,group,x)
                        for x in [(-off_limit(now),200),(v-200,V+200)])
        if not q and node in 'LHAB':
            modes=(['reset'] if rst else []) if node in 'AB' else (
                ['pre','write'] if drive=='either' else [drive] if drive else [])
            if modes:
                ans+=1000*max(sign*g*(target-x) for mode in modes for g in conduct[mode]
                    for target in ((0,) if node=='L' and mode=='write' else (v,V))
                    for x in volt[node])
        return ans
    def charge(i,b,orient):
        voltage=b[i] if orient==1 else -b[i^1]
        extra=orient*stamp(i,b,1,orient)
        load=caps[i//4]
        if trap:
            load=load[1],load[1]
        return tuple((1000*c*voltage+extra)*1000 for c in load)
    def idle_box(flip,inner):
        a=[]
        for j in range(len(nodes)):
            low=j==int(flip)
            margin=0 if trap and not inner else (90,75,85)[j//2]
            lo,hi=(0,0) if low else (V,v) if inner else (v,V)
            a.extend([hi+margin,margin-lo])
        return a
    entry=idle_box(op in ('flip','trap'),False)
    k=[charge(i,entry,1) for i in range(n)]
    now=0
    obs=None
    for index,row in enumerate(steps):
        vector(row,3+3*n)
        dur=integer(row[0],0,644000)
        require((dur==0)==(index==len(steps)-1),'last unbounded step')
        require(not trap or dur==0,'trap duration')
        endtime=now+dur
        require(endtime<=period*1000,'clock overflow')
        if dur==0 and not trap:
            require(now>=1000*((p+60 if op=='read' else p+36) if op in ('read','same','flip') else 0),'early stop')
        W,S,drive,rst,sample=clock(op,now,endtime,p,v,V)
        guard,x,cut=(row[3+j*n:3+(j+1)*n] for j in range(3))
        for value in row[1:]:
            integer(value,-1500,1500)
        for i in range(n):
            require(entry[i]<=guard[i] and -guard[i^1]<=cut[i]<=guard[i]
                    and -x[i^1]<=x[i]<=guard[i],'guard inclusion')
        if off:
            require(guard[1]<=off_limit(endtime-1 if dur else 24000) and guard[0]<=200 and guard[2]<=v+200 and guard[3]<=200-V,'off guard')
        else:
            require(max(guard[4],guard[6])<=v+230 and max(guard[5],guard[7])<=160,'line guard')
        if op in ('idle','read','off'):
            require(guard[0]<=300 and guard[3]<=-700,'retention')
        if sample:
            gap=-guard[11]-guard[8]
            require(gap>=500,'sense')
            obs=min(obs,gap) if obs is not None else gap
        nxt=[]
        for i,j,c in [(0,3,row[1]),(3,0,row[2])]:
            require(-guard[j^1]<=c<=guard[j] and (c==guard[j] or op=='flip'),'projection range')
        for i,m in enumerate(cut):
            b=guard.copy()
            b[i^1]=-m
            if i in (0,3):
                b[3-i]=row[1+i//3]
            rate=stamp(i,b,0)
            require(dur or rate<=0,f'indefinite current {op} {now} {i} {rate}')
            change=rate*dur
            cost=[a+change for a in k[i]]
            if m > -guard[i^1]:
                b=guard.copy()
                b[i]=m
                cost=[max(a,r+max(0,change)) for a,r in zip(cost,charge(i,b,1))]
            for value,limits,label in [(guard[i],map(max,k[i],cost),'contact'),(x[i],cost,'exit')]:
                if label=='exit' and value==guard[i]:
                    continue
                b=guard.copy()
                b[i^1]=-value
                for bound,budget in zip(charge(i,b,-1),limits):
                    require(bound>budget,f'{op} {label} at {now} face {i} gap {bound-budget}')
            nxt.append(cost)
        for i,j,c in [(0,3,row[1]),(3,0,row[2])]:
            if c<guard[j]:
                b=guard.copy()
                b[i^1]=-cut[i]
                b[j^1]=-c
                for bound,a,r in zip(charge(j,b,-1),k[j],nxt[j]):
                    require(bound>max(a,r),'projection')
        k,entry,now=nxt,x,endtime
    if trap:
        require(-guard[1]>300,'no obstruction')
        return -guard[1]
    require(op!='read' or obs is not None,'no observation')
    slack=min(a-b for a,b in zip(idle_box(False,True),entry))
    require(slack>=0,'restart')
    return [now,slack,obs]

def verify(z,proof,call):
    deck(z)
    bound,kind,clockdata,claims=vector(proof,4)
    require(deck(bound)==z,'different netlist')
    if kind=='blocked':
        v,t=vector(clockdata,2)
        integer(v,*z['supply'])
        integer(t,*z['temp'])
        quiet,barrier=vector(claims,2)
        point=[v,v,t,t]
        path(z,call,'off',point,644,0,quiet)
        miss=path(z,call,'trap',point,644,0,barrier)
        return dict(result='NO',corner=[v,t],X_min=miss)
    require(kind=='schedule','claim')
    c,f,w=vector(clockdata,3)
    integer(c,4,644)
    integer(f,16,400)
    integer(w,0,400)
    require(c%8==4 and f%8==w%8==0 and max(f+60,w+36)+8<=c,'schedule')
    results={}
    def walk(body,region,op):
        tag,a,b=vector(body,3)
        if tag=='path':
            p=f if op=='read' else w
            results[op].append(path(z,call,op,region,c,p,[a,b]))
            return
        require(tag in ('V','T'),'split')
        k=0 if tag=='V' else 2
        integer(a,region[k]+1,region[k+1]-1)
        left,right=region.copy(),region.copy()
        left[k+1]=right[k]=a
        x,y=vector(b,2)
        walk(x,left,op)
        walk(y,right,op)
    for tree,op in zip(vector(claims,5),['off','idle','read','same','flip']):
        results[op]=[]
        walk(tree,z['supply']+z['temp'],op)
    return dict(result='YES',C=c,F=f,P=w,regions=[len(x) for x in results.values()],
                ready_fs=[max(r[0] for r in x) for x in results.values()],
                slack_mV=[min(r[1] for r in x) for x in results.values()],
                gap_mV=min(r[2] for r in results['read']))

if __name__=='__main__':
    try:
        _,cell,cert=sys.argv
        device=Device()
        print(json.dumps(verify(load(cell),load(cert),device.call)|dict(queries=device.queries)))
    except Exception as e:
        sys.exit('REJECT '+str(e))
