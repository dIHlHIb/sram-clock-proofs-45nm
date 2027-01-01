"""Publish a local certificate only after a fresh from-deck check."""
import json,sys,time,gc,os
from pathlib import Path
from check import load,deck,verify,Device
from search import Synthesis

def run(cell,dest,report=lambda *x:None,engine=Synthesis):
    if dest.exists():raise FileExistsError(dest)
    start=time.monotonic()
    search=engine(deck(load(cell)),report)
    body=search.generate()
    pending=dest.with_suffix('.pending')
    pending.write_text(json.dumps(body,separators=(',',':'))+'\n')
    tick=time.monotonic()
    report('checking',search.calls,round(tick-start,3))
    device=Device()
    try:
        ans=verify(load(cell),load(pending),device.call)
        os.replace(pending,dest)
        end=time.monotonic()
        return ans|dict(calls=search.calls,queries=device.queries,boxes=device.visits,
               generate=round(tick-start,5),check=round(end-tick,5),seconds=round(end-start,5))
    finally:
        device.call.cache_clear()

if __name__=='__main__':
    try:
        print(json.dumps(run(sys.argv[1],Path(sys.argv[2]),lambda *x:print(*x,file=sys.stderr,flush=True))))
    except Exception as e:
        sys.exit('UNKNOWN '+str(e))
