"""Check the exact header emitted by prepare.py before compiling."""
import hashlib,os
from pathlib import Path
p=Path(os.environ['BUILD'])/'input.hpp'
if hashlib.sha256(p.read_bytes()).hexdigest()!='b278e415519385fd195495ae1054b9be3f23843f82bef58d5d2fe901124c6c69':
    raise ValueError('input.hpp does not match reference reader output')
