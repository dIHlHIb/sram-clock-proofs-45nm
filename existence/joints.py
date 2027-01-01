"""Instrument the current comparisons in the original code. All edits are
in a generated header, outside the package. No fitted thresholds."""
from pathlib import Path
import hashlib, os
s = Path('finger.hpp').read_bytes()
if hashlib.sha256(s).hexdigest()!='5ca969c32f5d8c80cf5fc1cf9562822caa3f6d891c4e111d9d7934a441cd7a35':
    raise ValueError('unrecognized evaluator')
s=s.decode()
def edit(a,b,count=1):
    global s
    if s.count(a)!=count: raise ValueError(a)
    s=s.replace(a,b)
edit('if(lo(extra)<=','watch("extra",extra-c(1e-10)); if(lo(extra)<=')
edit('N arg,N floor','const char* name,N arg,N floor')
edit('N threshold=arg/34;', 'N threshold=arg/34; watch(name,extra-threshold);')
edit('tail(p.pscbe1','tail("tail1",p.pscbe1')
edit('tail(p.beta0','tail("tail2",p.beta0')
edit('N x,N pref','const char* name,N x,N pref')
edit('return clip(pref*(a-b*x)*(1+k*x));','return clip(level(name,pref*(a-b*x)*(1+k*x)));')
edit('clip((g-vth)/v)','clip(level("overdrive",(g-vth)/v))')
for old,new in [('tox,ba','"channel",tox,ba'),('e,ba','name,e,ba'),
                ('acc,bg','"accbar",acc,bg'),('tox,bg','"invbar",tox,bg')]:
    edit('barrier('+old,'barrier('+new)
edit('edgeI=[&](N x)','edgeI=[&](const char* name,N x)')
for a in 'ds':
    edit('edgeI(g'+a+')','edgeI("edge'+a.upper()+'",g'+a+')',2)
edit('leak=[&](N j','leak=[&](const char* name,N j')
edit('N tail=c(3.', 'watch(name,x-cross); N tail=c(3.')
for a in 'DS':
    edit('leak('+a+',','leak("leak'+a+'",'+a+',')
edit('return baseline*(1-clip(-j/v));','''if(lo(baseline)<=0)throw Split{};
            return baseline*(1-clip(level(src?"diodeS":"diodeD",-j/v)));''')
edit('soften=[&](N a','soften=[&](const char* name,N a')
edit('N x=a/(v*b);','N x=level(name,a/(v*b));')
edit('soften(-norm','soften("softAcc",-norm')
edit('soften(tox','soften("softInv",tox')
(Path(os.environ['BUILD'])/'observe.hpp').write_text(s)
