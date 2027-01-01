"""Adversarial modifications of actual certificates. Requires the fresh kernel."""
from pathlib import Path
from copy import deepcopy
import sys
from check import Device,load,verify

def leaf(tree):
    while tree[0]!='path':tree=tree[2][0]
    return tree[2]

def attack(folder):
    device=Device()
    def refuse(label,modify,base):
        cell,proof=deepcopy(base)
        modify(cell,proof)
        try:verify(cell,proof,device.call)
        except ValueError as e:
            print('REJECT',label,'|',str(e),flush=True)
            return
        raise RuntimeError('accepted '+label)
    def pair(s):
        return load('cases/'+s+'.json'),load(Path(folder)/(s+'.json'))
    base=pair('A')
    neg=pair('G')
    for p in [base,neg]:print('CONTROL',verify(*p,device.call),flush=True)
    def path(p,i):return leaf(p[3][i])
    for label,m in [
        ('wrong deck',lambda z,p:z['shunts']['line'].__setitem__(0,5)),
        ('unknown field',lambda z,p:z.update(initialized=True)),
        ('changed cell size',lambda z,p:p[0]['cell'][2].__setitem__(4,1)),
        ('sense rewire',lambda z,p:z['sense'][1].__setitem__(2,'H')),
        ('swapped targets',lambda z,p:z['switches'][1].__setitem__(1,'HL')),
        ('high-impedance driver',lambda z,p:z['switches'][1].__setitem__(2,[0,0])),
        ('claimed shorter cycle',lambda z,p:p[2].__setitem__(0,84)),
        ('fractional strobe',lambda z,p:p[2].__setitem__(1,32.0)),
        ('phase shift',lambda z,p:p[2].__setitem__(1,p[2][1]+8)),
        ('missing off rows',lambda z,p:p[3].pop(0)),
        ('missing recovery',lambda z,p:path(p,2).pop()),
        ('omit idle',lambda z,p:p[3].__setitem__(1,p[3][2])),
        ('old bit confused',lambda z,p:p[3].__setitem__(4,p[3][3])),
        ('old bit confused reverse',lambda z,p:p[3].__setitem__(3,p[3][4])),
        ('half the supply box',lambda z,p:p[3].__setitem__(0,['V',sum(z['supply'])//2,[p[3][0]]])),
        ('impossible projection',lambda z,p:path(p,4)[0].__setitem__(1,-1500)),
        ('empty charge cut',lambda z,p:path(p,0)[0].__setitem__(-1,-1500)),
        ('invented exit',lambda z,p:path(p,0)[0].__setitem__(7,0)),
        ('zero-duration prefix',lambda z,p:path(p,0)[0].__setitem__(0,0)),
        ('increase passive line loading',lambda z,p:[d.update(rows=256) for d in [z,p[0]]]),
        ('change drive after solve',lambda z,p:[d['switches'][1].__setitem__(2,[1,2]) for d in [z,p[0]]]),
        ('omit last part of recovery',lambda z,p:path(p,4).__delitem__(slice(-12,-1))),
    ]:refuse(label,m,base)
    for label,m in [
        ('witness outside box',lambda z,p:p[2].__setitem__(0,1101)),
        ('false infinite duration',lambda z,p:p[3][1][1][0].__setitem__(0,1)),
        ('wrong obstruction',lambda z,p:[d['cell'][j].__setitem__(4,12) for d in [z,p[0]] for j in [4,5]]),
        ('no unselected proof',lambda z,p:p[3].pop(0)),
    ]:refuse(label,m,neg)
    print('PASS')
if __name__=='__main__':attack(sys.argv[1])
