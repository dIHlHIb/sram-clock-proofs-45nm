"""Build an arithmetic replay with fresh enclosures, or replay it offline."""
import hashlib,struct,sys,time
from pathlib import Path
from functools import lru_cache
import json
from check import Device,verify,load,require

def replay(folder,tag,build=False):
    cell=load('cases/'+tag+'.json')
    proof=load(folder/(tag+'.json'))
    path=folder/(tag+'.bounds')
    if build:
        dev=Device()
        packed=bytearray()
    else:
        raw=path.read_bytes()
        packed=raw[32:]
    pos=0
    digest=hashlib.sha256()
    @lru_cache(maxsize=120000)
    def upper(*args):
        nonlocal pos
        digest.update(struct.pack('>13i',*args))
        if build:
            x=dev.upper(*args)
            packed.extend(struct.pack('>i',x))
        else:
            x,=struct.unpack_from('>i',packed,pos)
        pos+=4
        return x
    try:
        answer=verify(cell,proof,upper)
        digest.update(packed)
        if build:path.write_bytes(digest.digest()+packed)
        else:require(pos==len(packed) and digest.digest()==raw[:32],'archive identity')
        require(all(load(folder/(tag+'.result'))[k]==v for k,v in answer.items()),'result differs')
        return answer|dict(queries=pos//4)
    finally:upper.cache_clear()

def all_cases(folder,build=False):
    for tag in 'ABCDEFGH':
        start=time.monotonic()
        answer=replay(Path(folder),tag,build)
        print(tag,json.dumps(answer|dict(seconds=round(time.monotonic()-start,5))),flush=True)
if __name__=='__main__':
    if len(sys.argv)>3 or len(sys.argv)==3 and sys.argv[2]!='--build':
        sys.exit('archive.py proofs [--build]')
    all_cases(sys.argv[1] if len(sys.argv)>1 else 'proofs',len(sys.argv)==3)
