"""A separate check at the exact active-device obstruction settings."""
from check import load,deck
from challenge import trial
import json
for tag in 'GH':
    z=deck(load('cases/'+tag+'.json'))
    for pair in z['shunts'].values():
        pair[0]=pair[1]
    for d in [1,2]:
        print(tag,json.dumps(trial(z,0,644,16,400,d)),flush=True)
