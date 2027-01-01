"""Untrusted planner. A scalar trajectory is only a proposal."""
import ctypes as C
import os
from pathlib import Path

OPS = ['off','idle','read','same','flip','trap']
DEFAULT = (2000,4800,2300)
class Planner:
    def __init__(self,z):
        self.z=z
        self.buf=(C.c_int*200001)()
        self.f=C.CDLL(str(Path(os.environ['BUILD']).resolve()/'plan.so')).attempt
        self.f.argtypes=[C.POINTER(C.c_int),C.c_int,C.c_int,C.c_int,C.POINTER(C.c_int)]
        self.calls=0
    def test(self,op,r,par=0,end=644,config=DEFAULT,trace=False):
        self.calls+=1
        z=self.z
        seq=[z['rows'],*(z['cell'][i][-1] for i in (0,1,4)),
             z['sense'][0][-1],z['sense'][2][-1],*r,z['offset'][1],
             *(u for k in ('cell','line','out') for u in z['shunts'][k]),
             *(u for _,_,g in z['switches'] for u in g),*config,int(trace)]
        m=self.f((C.c_int*27)(*seq),OPS.index(op),par,end,self.buf)
        self.stop=self.buf[0]
        if m:
            n=4 if op=='off' else 12
            return [list(config[1:]),[self.buf[i:i+3*n+3] for i in range(1,m+1,3*n+3)]]

def divide(r,k):
    cut=(r[k]+r[k+1])//2
    a,b=r.copy(),r.copy()
    a[k+1]=b[k]=cut
    return cut,a,b

class Synthesis(Planner):
    def __init__(self,z,report=lambda *s:None):
        super().__init__(z)
        self.report=report
        self.reg=z['supply']+z['temp']
        self.rise=z['shunts']['cell'][1]
        self.ax=z['cell'][4][-1]
        self.pu=z['cell'][1][-1]
        self.pd=z['cell'][0][-1]
        self.load=z['shunts']['line'][1]+z['rows']*self.ax//2
        self.main=(2000,4300,1850)
        self.tight=(1500,3200,1300)

    def obstruction(self):
        if self.ax>self.pu:return
        v,V,t,T=self.reg
        for x,y in [(V,t),(v,T)]:
            point=[x,x,y,y]
            path=self.test('trap',point,config=self.main)
            if path:
                off=self.test('off',point,config=self.main)
                if off:
                    return [self.z,'blocked',[x,y],[off,path]]

    def cover(self,op,p,r,end,depth=0):
        v,V,t,T=r
        width=V-v
        # Use cheaper trials on wide boxes before subdividing.
        if width<= (22 if op=='flip' else 32):
            configs=[self.main]
            if op=='flip' and (width<=16 or depth>=1):
                configs=[self.tight] if self.z['offset'][1]>=22 else [self.main,self.tight]
            elif op in ('off','idle') or depth>=1:
                configs.append(self.tight)
            for cfg in configs:
                body=self.test(op,r,p,end,cfg)
                if body:return self.stop,['path',*body]
        if depth>=5 or (width<=16 and T-t<=48) or (op=='read' and width<=20 and self.stop<=(p+48)*1000):
            return
        k=0 if width>20 or width*4>=T-t else 2
        if r[k+1]-r[k]<2:return
        cut,a,b=divide(r,k)
        l=self.cover(op,p,a,end,depth+1)
        if not l:return
        h=self.cover(op,p,b,end,depth+1)
        if not h:return
        return max(l[0],h[0]),['VT'[k//2],cut,[l[1],h[1]]]

    def generate(self):
        bad=self.obstruction()
        if bad:return bad
        trees=[]
        ready=0
        for op in ['off','idle']:
            pair=self.cover(op,0,self.reg,644)
            if not pair:raise ValueError('cannot hold '+op)
            ready=max(ready,pair[0])
            trees.append(pair[1])
            self.report(op,pair[0])
        f=min(352,max(24,8*round(self.load*2/self.ax/8)))
        def pickfire():
            for j in [0,8,16,32,48,72,96,128,160,200,240,-8,-16]:
                if 16<=f+j<=400:
                    b=self.cover('read',f+j,self.reg,min(644,f+j+180))
                    if b:return f+j,b
            raise ValueError('no strobe')
        f,b=pickfire()
        ready=max(ready,b[0],(f+68)*1000)
        trees.append(b[1])
        self.report('read',f,b[0])
        # Strike early enough to finish regeneration during precharge.
        first=8*round((self.rise+1.4*self.pd)*self.pu/self.ax*3/8)
        first=min(296,max(32,first))
        best=None
        for delta in [0,16,32,56,80,112,160,224]:
            w=first+delta
            if w>400:break
            target=min(644,max(220,w+140,round(ready/1000)+32))
            q=self.cover('flip',w,self.reg,target)
            if q:
                best=w,q
                break
        if not best:
            for w in (min(400,first+96),min(400,first+200),400):
                q=self.cover('flip',w,self.reg,644)
                if q:
                    best=w,q
                    break
        if not best:raise ValueError('no write')
        w,q=best
        self.report('flip',w,q[0])
        same=self.cover('same',w,self.reg,644)
        if not same:raise ValueError('no same-bit write')
        ready=max(ready,q[0],same[0],(w+44)*1000)
        trees.extend([same[1],q[1]])
        c=4+8*((ready-4000+7999)//8000)
        if c>644:raise ValueError('period')
        self.report('same',w,same[0],'C',c)
        return [self.z,'schedule',[c,f,w],trees]
