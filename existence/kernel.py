"""Serial Lean replay. Support prebuilt Mathlib or the four missing
modules of a partial build without writing to its source or cache."""
from pathlib import Path
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
LEAN = os.getenv('LEAN','lean')
OUT = Path(os.environ['BUILD']).resolve() / 'lean'
M = Path(os.environ['M']).resolve()
BASE = M / '.lake/build/lib/lean'
DEPS = sorted((M / '.lake/packages').glob('*/.lake/build/lib/lean'))

def overlay():
    allowed = {'Mathlib.Order.Monotone.Extension','Mathlib.Analysis.Calculus.Monotone',
               'Mathlib.Topology.EMetricSpace.BoundedVariation','Mathlib.Analysis.BoundedVariation'}
    order = []
    def visit(k):
        src = Path(*k.split('.'))
        if src in order or not k.startswith('Mathlib.') or (BASE/src.with_suffix('.olean')).is_file():
            return
        if k not in allowed:
            raise ValueError('Prebuild missing module '+k)
        for dep in re.findall(r'^import\s+([\w.]+)', (M/src.with_suffix('.lean')).read_text(), re.M):
            visit(dep)
        order.append(src)
    visit('Mathlib.Analysis.BoundedVariation')
    for src in order:
        (OUT/src.parent).mkdir(parents=True,exist_ok=True)
    # Every output parent is local. Link only siblings, never the output paths.
    for parent in {d for k in order for d in k.parents if d != Path('.')}:
        for original in (BASE/parent).iterdir():
            sibling = OUT/parent/original.name
            if (original.is_dir() or original.suffix=='.olean') and not sibling.exists():
                sibling.symlink_to(original)
    for src in order:
        print('Support',src,flush=True)
        subprocess.run([LEAN,'-j1','--root='+str(M),'-o',OUT/src.with_suffix('.olean'),
                        M/src.with_suffix('.lean')],check=True)

def main():
    if (M/'lean-toolchain').read_text().strip()!='leanprover/lean4:v4.19.0':
        raise ValueError('Expected Mathlib for Lean 4.19.0')
    ver = subprocess.check_output([LEAN,'--version'],text=True).strip()
    print(ver,flush=True)
    if not re.search(r'version 4\.19\.0[, )]',ver):
        raise ValueError('Expected Lean 4.19.0')
    OUT.mkdir(parents=True,exist_ok=False)
    os.environ['LEAN_PATH']=os.pathsep.join(map(str,[OUT,BASE,*DEPS]))
    overlay()
    expected={'Comparison':'Window.guards Window.deadline','Charge':'Charge.step',
              'Duty':'Duty.memory Duty.read_after Duty.blocked',
              'Exclusion':'Exclusion.noSuccess',
              'Exist':'Circuit.constantCapacitance Circuit.inclusion Circuit.chargeExist Circuit.boxInverse '
                      'Circuit.Controls.blowup Circuit.Controls.discontinuous Circuit.Controls.singular',
              'Completion':'Circuit.slabUpper Circuit.FrameData.complete Window.realCrossings Duty.realized Duty.witnessed'}
    for module,theorems in expected.items():
        print('Lean',module,flush=True)
        base = ROOT/'existence' if module in ('Exist','Completion') else ROOT
        args = [LEAN,'-j1','-o',OUT/(module+'.olean'),module+'.lean']
        proc = subprocess.run(args,cwd=base,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        print(proc.stdout,end='',flush=True)
        proc.check_returncode()
        for theorem in theorems.split():
            if ("'"+theorem+"' depends on axioms: [propext, Classical.choice, Quot.sound]") not in proc.stdout.splitlines():
                raise ValueError('Unexpected or missing dependencies of '+theorem)
        if 'sorry' in proc.stdout:
            raise ValueError('Admitted proof')
if __name__=='__main__':
    main()
