"""Instrument the second solver to locate restart misses at the simulated clocks.
This supplemental test does not change the frozen score or check any certificate.
"""
import ctypes as C
import json,os,sys
from pathlib import Path
from check import load
import challenge

root=Path(os.environ['BUILD']).resolve()
def instrument():
    # Only append diagnostics to the output. No integration changes.
    source=Path('second.cpp').read_text()
    point='restart=min(restart,(j<L?.09:j<A?.075:.085)-abs(x[j]-target));'
    if source.count(point)!=1:raise ValueError('source')
    source=source.replace('for(auto pair:cmd){','int ordinal=0;for(auto pair:cmd){ordinal++;')
    source=source.replace(point,'''double prior=restart;
                '''+point+'''
                if(restart<prior){
                    out[7]=ordinal; out[8]=j; out[9]=x[j]; out[10]=target;
                }
                if(ordinal==1)out[11]=restart;''')
    (root/'probe.cpp').write_text(source)

def measure(label,div):
    z=load('cases/'+label+'.json')
    sched=load('proofs/'+label+'.result')['sim']
    a=[z['rows'],*(z['cell'][j][4] for j in (0,1,4)),
       z['sense'][0][4],z['sense'][2][4],*z['supply'],*z['temp'],z['offset'][1],
       *(u for group in ('cell','line','out') for u in z['shunts'][group]),
       *(u for sw in z['switches'] for u in sw[2])]
    call=C.CDLL(str(root/'probe.so')).challenge
    out=(C.c_double*12)()
    if not call(bytes(root/'equivalent.pm'),(C.c_int*23)(*a),1,
                sched['C'],sched['F'],sched['P'],div,out):raise ValueError('integration failed')
    i=int(out[8])
    k=i-2*z['rows']
    name='XY'[i%2]+str(i//2) if k<0 else 'LHAB'[k]
    print(label,json.dumps(dict(dt_ps=1/div,minGap=out[0],keep=out[1],
          slack=out[2],command=int(out[7]),node=name,volts=out[9],
          target=out[10],first_command_slack=out[11])),flush=True)

if __name__=='__main__':
    if sys.argv[1]=='instrument':instrument()
    else:
        for label in sys.argv[1]:measure(label,int(sys.argv[2]))
