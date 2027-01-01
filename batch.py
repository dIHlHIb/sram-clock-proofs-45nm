import sys,json,time,hashlib,os
from pathlib import Path
from check import load,deck
from solve import run
from sim import simulate

def integrity():
    for line in Path('FROZEN.sha256').read_text().splitlines():
        key,name=line.split()
        if hashlib.sha256(Path(name).read_bytes()).hexdigest()!=key: raise ValueError('freeze '+name)

def checkpoint(*args):
    print(time.strftime('%FT%TZ',time.gmtime()),*args,flush=True)

def batch(folder,cases,engine=None):
    integrity()
    folder=Path(folder)
    folder.mkdir(exist_ok=True)
    for tag in cases:
        if not tag in 'ABCDEFGH':raise ValueError(tag)
        if (folder/(tag+'.result')).exists():continue
        if os.statvfs('.').f_bavail*os.statvfs('.').f_frsize<5*1024**3:raise OSError('disk')
        src=Path('cases',tag+'.json')
        checkpoint('start',tag)
        t=time.monotonic()
        try:
            result=run(src,folder/src.name,checkpoint,*([engine] if engine else []))
        except Exception as e:
            result=dict(result='UNKNOWN',reason=str(e),seconds=round(time.monotonic()-t,5))
        checkpoint(tag,result)
        record={'case':tag,**result}
        if record['result']!='NO':
            record['sim']=simulate(deck(load(src)))
            checkpoint('sim',tag,record['sim'])
        (folder/(tag+'.result')).write_text(json.dumps(record)+'\n')

if __name__=='__main__':
    batch(sys.argv[1],sys.argv[2] if len(sys.argv)>2 else 'GHABCDEF')
