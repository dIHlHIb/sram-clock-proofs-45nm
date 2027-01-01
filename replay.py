"""One-command serial proof replay from this directory. No downloads."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parent
TAGS = 'ABCDEFGH'

def need(ok, message):
    if not ok:
        raise ValueError(message)

def manifests():
    for name in ('SHA256SUMS','FROZEN.sha256','FIRST.sha256','SECOND.sha256'):
        files = set()
        for line in Path(name).read_text().splitlines():
            digest, filename = line.split('  ',1)
            p=Path(filename)
            need(not p.is_absolute() and '..' not in p.parts and not p.is_symlink(),filename)
            need(hashlib.sha256(p.read_bytes()).hexdigest()==digest, 'identity failed '+filename)
            files.add(filename)
        if name=='SHA256SUMS':
            need(files=={str(p) for p in Path('.').rglob('*') if p.is_file() and
                         p.name!='SHA256SUMS' and '__pycache__' not in p.parts},
                 'manifest coverage (use a clean distribution)')
        print(name,len(files),'files OK',flush=True)

def run(*args):
    print('Step',Path(args[0]).name,*[Path(s).name for s in args[1:3]],flush=True)
    subprocess.run(args,check=True)

def py(file,*args):
    run(sys.executable,'-B',file,*args)

def fresh():
    # Compute and check first. Compare to saved answers only afterwards.
    from check import Device,load,verify
    from functools import lru_cache
    import struct
    total=0
    for tag in TAGS:
        t=time.monotonic()
        dev=Device()
        digest=hashlib.sha256()
        packed=bytearray()
        @lru_cache(120000)
        def pin(*args):
            v=dev.upper(*args)
            digest.update(struct.pack('>13i',*args))
            packed.extend(struct.pack('>i',v))
            return v
        z=load('cases/'+tag+'.json')
        proof=load('final/'+tag+'.json')
        answer=verify(z,proof,pin)
        pin.cache_clear()
        digest.update(packed)
        expected=load('final/'+tag+'.result')
        need(all(expected[k]==v for k,v in answer.items()),'wrong result '+tag)
        need(digest.digest()+packed==Path('final',tag+'.bounds').read_bytes(),
             'fresh answer stream differs '+tag)
        total+=dev.queries
        print('fresh',tag,answer,'queries',dev.queries,'archive identical, seconds',
              round(time.monotonic()-t,2),flush=True)
    need(total==598308,'query count')
    print('All',total,'requests recomputed',flush=True)

def verify_all(out,archive_only):
    os.environ.update(BUILD=str(out),TMPDIR=str(out),PYTHONDONTWRITEBYTECODE='1')
    py('existence/kernel.py')
    py('errors.py')
    py('existence/stamps.py')
    py('existence/ledger.py')
    if archive_only:
        py('archive.py','final')
        print('ARCHIVE ONLY | arithmetic and generic Lean passed. Device answers and full-box logs trusted.')
        return
    py('prepare.py')
    py('identity.py')
    py('existence/dual.py')
    py('existence/joints.py')
    for mode in ('joints','faces','rows','cover','dual'):
        src=out/'dual.cpp' if mode=='dual' else Path('existence',mode+'.cpp')
        run(os.getenv('CXX','c++'),'-std=c++17','-O3','-fno-fast-math','-ffp-contract=off',
            '-I'+str(out),'-I.','-Iexistence',src,'-o',out/mode)
        run(out/mode)
    run('sh','build.sh','oracle')
    fresh()
    py('negative.py','final')
    py('archive.py','final')
    print('PASS | Lean, full-box checks, fresh A-H, negative tests and archived replay',flush=True)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--archive-only',action='store_true',help='skip ALL card-dependent calculations')
    args=parser.parse_args()
    need(not sys.flags.optimize,'do not use -O')
    sys.dont_write_bytecode=True
    for key in (['M'] if args.archive_only else ['M','CARD']):
        need(os.getenv(key), 'set '+key+' as in REPRODUCE.md')
        os.environ[key]=str(Path(os.environ[key]).resolve(strict=True))
    base=Path(os.environ.get('BUILD',tempfile.gettempdir())).resolve()
    need(ROOT!=base and ROOT not in base.parents,'private build parent outside package required')
    base.mkdir(parents=True,exist_ok=True)
    os.chdir(ROOT)
    manifests()
    with tempfile.TemporaryDirectory(dir=base,prefix='column-') as tmp:
        verify_all(Path(tmp),args.archive_only)

if __name__=='__main__':
    main()
