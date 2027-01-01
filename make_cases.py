"""Generate the input netlists, never called by the solver or verifier."""
import json
from pathlib import Path
# rows,pd,pu,ax, storage,line,output fF, n input, p feedback, driver mS,
# precharge mS, supply mV, Celsius, shift radius mV
cases = [
 (2, 6,1,2, 26,30,12, 2,2, 26,12, [995,1005],[20,40],12),
 (4, 8,2,3, 32,36,14, 2,2, 32,14, [980,1000],[10,50],15),
 (8, 6,1,2, 24,42,12, 2,2, 24,10, [1000,1020],[25,65],20),
 (4,10,2,4, 38,48,15, 3,3, 36,16, [990,1010],[0,50],18),
 (16,8,2,3, 34,40,14, 2,2, 32,12, [985,1015],[20,70],20),
 (8, 9,2,3, 36,56,16, 3,3, 34,14, [970,1030],[0,85],25),
 (4, 7,4,1, 36,46,14, 2,2, 26,12, [980,1020],[10,70],20),
 (16,9,6,1, 42,50,15, 3,3, 36,16, [970,1030],[0,85],25)]
def deck(row):
    N,n,p,a,c,b,o,ni,pf,w,r,v,t,s=row
    return dict(rows=N, supply=v, temp=t, offset=[-s,s],
        shunts=dict(cell=[c,c+2],line=[b,b+3],out=[o,o+1]),
        cell=[["n","X","Y","0",n],["p","X","Y","V",p],
              ["n","Y","X","0",n],["p","Y","X","V",p],
              ["n","L","W","X",a],["n","H","W","Y",a]],
        sense=[["n","A","H","S",ni],["n","B","L","S",ni],
               ["p","A","B","V",pf],["p","B","A","V",pf]],
        switches=[["pre","LH",[r,r+2]],["write","LH",[w,w+3]],["reset","AB",[8,10]]])
if __name__=='__main__':
    for i,c in enumerate(cases):
        Path('cases',chr(65+i)+'.json').write_text(json.dumps(deck(c),indent=1)+'\n')
