"""Serial second pass. Checkpoint each stage and each rebuilt archive."""
from pathlib import Path
import json,time,sys
import archive,negative,challenge
from batch import integrity,checkpoint
from check import load,deck
from sim import simulate

def main(folder):
    integrity()
    for tag in 'GHABCDEF':
        a=Path(folder,tag+'.json')
        if not a.is_file():continue
        t=time.monotonic()
        answer=archive.replay(Path(folder),tag,build=True)
        checkpoint('fresh',tag,json.dumps(answer),round(time.monotonic()-t,5))
    for tag in 'GHABCDEF':
        if not Path(folder,tag+'.bounds').exists():continue
        result=archive.replay(Path(folder),tag)
        checkpoint('replay',tag,json.dumps(result))
    for tag in 'ABCDEF':
        try:
            z=deck(load('cases/'+tag+'.json'))
            sim=simulate(z,2)
            checkpoint('half step',tag,sim)
        except Exception as e:checkpoint('ERROR',e)
    if all(Path(folder,tag+'.json').exists() for tag in 'ABCDEFGH'):
        challenge.all_cases(folder)
    else:checkpoint('incomplete set')
    if all(Path(folder,tag+'.json').exists() for tag in 'AG'):
        negative.attack(folder)
    checkpoint('end')
if __name__=='__main__':main(sys.argv[1])
