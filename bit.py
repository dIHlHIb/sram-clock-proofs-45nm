"""End-to-end clock synthesis with a separate mandatory verifier."""
import json,sys,time,os
from pathlib import Path
from batch import checkpoint,integrity
from check import deck,load
from refine import Short,Linked
from sim import simulate
from solve import run

def prove(src,dest,report=lambda *x:None):
    start=time.monotonic()
    results=[]
    for engine in [Short,Linked]:
        progress=engine.__name__
        report('trying',progress)
        try:
            answer=run(src,dest,report,engine)
        except ValueError as error:
            report('declined',str(error))
            results.append(str(error))
            continue
        return answer|dict(method=progress,rejected=results,seconds=round(time.monotonic()-start,5))
    return dict(result='UNKNOWN',rejected=results,seconds=round(time.monotonic()-start,5))

def batch(folder,tags='GHABDCEF'):
    integrity()
    folder=Path(folder)
    folder.mkdir(exist_ok=True)
    for tag in tags:
        if tag not in 'ABCDEFGH':raise ValueError('case')
        dest=folder/(tag+'.result')
        if dest.exists():continue
        fs=os.statvfs('.')
        if fs.f_bavail*fs.f_frsize<5*1024**3:raise OSError('disk')
        src=Path('cases',tag+'.json')
        checkpoint('start',tag)
        row=dict(case=tag,**prove(src,folder/src.name,checkpoint))
        checkpoint(tag,row)
        if row['result']!='NO':
            row['sim']=simulate(deck(load(src)))
            checkpoint('simulation',tag,row['sim'])
        dest.write_text(json.dumps(row)+'\n')

if __name__=='__main__':
    try:
        if sys.argv[1]=='--batch':batch(*sys.argv[2:])
        else:
            _,src,dst=sys.argv
            ans=prove(src,Path(dst),lambda *x:print(*x,file=sys.stderr,flush=True))
            print(json.dumps(ans))
            if ans['result']=='UNKNOWN':sys.exit(1)
    except Exception as e:sys.exit('UNKNOWN '+str(e))
