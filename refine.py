"""Untrusted second search. Use the same verifier, netlists, model and clocks."""
from search import Synthesis

def link(tree,scale=100):
    if tree[0]!='path':
        for child in tree[2]: link(child,scale)
        return
    tree[1]=[max(100,x*scale//100) for x in tree[1]]
    steps=tree[2]
    for row,nxt in zip(steps,steps[1:]):
        d=(len(row)-3)//3
        for i in range(d):
            row[3+d+i]=min(row[3+i],nxt[3+i])

class Linked(Synthesis):
    def cover(self,op,p,r,end,depth=0):
        b=super().cover(op,p,r,end,depth)
        if not b and op=='same':
            for dt in [1500,1000]:
                path=self.test(op,r,p,end,(dt,*self.main[1:]))
                if path:return self.stop,['path',*path]
        return b

    def generate(self):
        answer=super().generate()
        if answer[1]=='schedule':
            for tree in answer[3]:link(tree)
        return answer

class Short(Linked):
    """Seek an earlier common return. Reuse a hard ceiling across trials."""
    def generate(self):
        answer=super().generate()
        if answer[1]=='blocked':return answer
        (c,f,w),trees=answer[2:]
        def ready(node):
            if node[0]=='path':return sum(step[0] for step in node[2])
            return max(map(ready,node[2]))
        base=max((f+68)*1000,*(ready(b) for b in trees[:3]))
        # Fixed search budget. Independent of all numerical simulations.
        for k,d in enumerate([0,16,-16,8,-8]):
            p=w+d
            limit=c-8
            if not (0<=p<=400 and p+44<=limit and base<=limit*1000):continue
            dt=1200 if not k else 1500
            self.main=self.tight=(dt,3000,1200)
            candidate=self.cover('flip',p,self.reg,limit)
            if not candidate:continue
            same=(ready(trees[3]),trees[3]) if p==answer[2][2] else self.cover('same',p,self.reg,limit)
            if not same or same[0]>limit*1000:continue
            ready_at=max(base,(p+44)*1000,same[0],candidate[0])
            c=4+8*((ready_at-4000+7999)//8000)
            self.report('shorter',c,f,p)
            answer[2]=[c,f,p]
            trees[3:]=[same[1],candidate[1]]
            for tree in trees[3:]: link(tree)
        return answer

if __name__=='__main__':
    import sys
    from batch import batch
    from solve import run
    from pathlib import Path
    import json
    _,mode,source,destination=sys.argv
    solver={'linked':Linked,'short':Short}[mode]
    if source.endswith('.json'):
        print(json.dumps(run(source,Path(destination),engine=solver)))
    else:batch(destination,source,solver)
