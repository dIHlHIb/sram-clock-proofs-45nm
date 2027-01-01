"""Numerical baseline only. No imported proof times or voltage envelopes."""
import ctypes as C
from pathlib import Path
import os,sys,json,time
from check import deck,load

def simulate(z,div=1):
    u = [z['rows'],z['cell'][0][4],z['cell'][1][4],z['cell'][4][4],
         z['sense'][0][4],z['sense'][2][4],*z['supply'],*z['temp'],z['offset'][1]]
    for group in ['cell','line','out']:
        u.extend(z['shunts'][group])
    for s in z['switches']:
        u.extend(s[-1])
    out=(C.c_int*4)()
    f=C.CDLL(str(Path(os.environ['BUILD']).resolve()/'sim.so')).minimum
    t=time.monotonic()
    status=f((C.c_int*23)(*u),div,out)
    return dict(status=['none','pass','error'][status],C=out[0],F=out[1],P=out[2],
                ps=out[3],seconds=round(time.monotonic()-t,5))
if __name__=='__main__':
    print(json.dumps(simulate(deck(load(sys.argv[1])),int(sys.argv[2]) if len(sys.argv)>2 else 1)))
