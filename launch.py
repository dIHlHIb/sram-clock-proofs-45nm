import os,ctypes as C
from pathlib import Path
from check import deck,load
f=C.CDLL(str(Path(os.environ['BUILD']).resolve()/'launch.so')).edge
for tag in 'ABCDEF':
    z=deck(load('cases/'+tag+'.json'))
    s=load('proofs/'+tag+'.result')['sim']
    u=[z['rows'],*(z['cell'][j][4] for j in (0,1,4)),
        z['sense'][0][4],z['sense'][2][4],*z['supply'],*z['temp'],z['offset'][1],
        *(u for group in ('cell','line','out') for u in z['shunts'][group]),
        *(u for sw in z['switches'] for u in sw[2])]
    for div in (2,4,8):
        out=(C.c_double*2)()
        if not f((C.c_int*23)(*u),s['C'],s['P'],div,out):
            raise ValueError('numerical error')
        print(tag,1/div,'ps',*out)
