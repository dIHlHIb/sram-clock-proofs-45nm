"""Additional tests of compositions without resetting any dynamic node."""
import ctypes as C
from pathlib import Path
import json,os,sys
from check import deck,load

def trial(z,seed,c,f,w,div):
    root=Path(os.environ['BUILD']).resolve()
    assert z['rows']<=16
    inp=[z['rows'],*(z['cell'][i][4] for i in (0,1,4)),z['sense'][0][4],z['sense'][2][4],
         *z['supply'],*z['temp'],z['offset'][1],
         *(u for g in ('cell','line','out') for u in z['shunts'][g]),
         *(u for sw in z['switches'] for u in sw[-1])]
    out=(C.c_double*7)()
    call=C.CDLL(str(root/'second.so')).challenge
    if not call(bytes(root/'equivalent.pm'),(C.c_int*23)(*inp),seed,c,f,w,div,out):
        raise ValueError('second solver failure')
    gap,keep,restart,old,x,y,count=out
    if seed:
        if min(gap-.5,keep,restart)<0:raise ValueError(('violation',out[:]))
        val=dict(gap=gap,keep=keep,restart=restart)
    else:
        if old<=.3:raise ValueError(('no trap',out[:]))
        val=dict(old_min=old,final_X=x,final_Y=y)
    return dict(seed=seed,ops=int(count),steps_per_ps=div,**val)

def all_cases(folder):
    for tag in 'ABCDEFGH':
        z=deck(load('cases/'+tag+'.json'))
        proof=load(Path(folder)/(tag+'.json'))
        if proof[0]!=z:raise ValueError(tag)
        tests=[(1,*proof[2],1),(2,*proof[2],1)] if proof[1]=='schedule' else [(0,644,16,400,1)]
        for test in tests:
            print(tag,json.dumps(trial(z,*test)),flush=True)

if __name__=='__main__':all_cases(sys.argv[1])
