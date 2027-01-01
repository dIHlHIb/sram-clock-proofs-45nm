"""Compile a second proof of the loss tests by operator overloading.
Only the charge branch of the frozen evaluator is used. Output in BUILD.
"""
import hashlib, os
from pathlib import Path
out=Path(os.environ['BUILD']).resolve()
def pinned(file,digest):
    raw=Path(file).read_bytes()
    if hashlib.sha256(raw).hexdigest()!=digest: raise ValueError(file)
    return raw.decode()
src=pinned('finger.hpp','5ca969c32f5d8c80cf5fc1cf9562822caa3f6d891c4e111d9d7934a441cd7a35')
pinned('ranges.hpp','813c0b2c517a5ab39f9f4fdc056e2913e980876ca726e4e8782db7c6f35e3211')
def edit(text,a,b):
    if text.count(a)!=1: raise ValueError(a)
    return text.replace(a,b)
src=src[:src.index('        N u=drive(m,p.voff)')]+'''        return r;
    }
};
'''
# All boxes are split at zero on D and S before evaluation. Both
# derivatives at zero equal the zero-bias capacitance.
src=edit(src,'if(lo(u)<=0)','if(hi(u)<=0)')
src=edit(src,'#include "ranges.hpp"','#include "dual.hpp"')
body=Path('existence/cover.cpp').read_text()
body=body[:body.index('struct Law:')]+body[body.index('struct Test {'):]
body=edit(body,'#include "finger.hpp"',src)
body=edit(body,'Law f(role==1,b[3]);','''Finger<Jet> f(role==1,b[3]);''')
body=edit(body,'auto pin=f.eval(b[0],b[1],b[2],rev);','''Jet D(b[0],1,0),G(b[1],0,role==2?0:1),S(b[2],0,role==2?1:0);
            auto pin=f.eval(D,G,S,rev);''')
body=body[:body.index('            auto d=f.grad')]+'''            Jet d=pin.q[0],v=pin.q[role==2?2:1];
            R self0=d.x,cross0=d.y,self1=v.y,cross1=v.x;
'''+body[body.index('            l0=hi'):]
body=edit(body,'        int why=0;', '''        for (int axis : {0,2}) if (b[axis].a<0 && b[axis].b>0) {
            Box other=b;
            b[axis].b=other[axis].a=0;
            cover(b,level+1);cover(other,level+1);return;
        }
        int why=0;''')
body=edit(body,'                for(auto x:pin.i)maxI=max(maxI,mag(x));','')
body=edit(body,'mag(x));','mag(x.u));')
body=edit(body,' |I|=%.17g','')
body=edit(body,'test.diag,test.maxI,test.maxQ','test.diag,test.maxQ')
(out/'dual.cpp').write_text(body.replace('#pragma once',''))
