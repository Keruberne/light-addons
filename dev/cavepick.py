"""Keeps real caves, mines, crypts and the like (not inns, ships or towers) and writes caves.json."""
from cavegroup import gr,CAVE
import json,math
# not on Polestar's list of mouths, but underground: looked through by hand
MORE=[(1,4882,-395),(0,-6894,-1243),(0,-7770,-1119),(1,7357,-2200),(1,6571,-5152),(1,1773,-2689),(1,-2391,310),(0,-6094,-3174),(1,-8002,627),(1,-8135,378),(1,-592,-2128),(1,-9104,-4126),(0,-7972,-4311),(0,-13292,-468),(0,-5180,615),(1,-106,252),(1,4850,-606),(0,-7327,-5592),(1,-61,-4321),(0,-6572,-1430),(1,4159,914),(1,-710,-2035),(0,1588,-3264),(0,-1275,-1212),(1,-4083,-2335),(1,-1057,209),(0,-2001,-2806)]
M=[];P={}
for g in gr:
    if abs(g['m'][0]-1671)<9: continue # the Undercity's back door
    if not (g['cave'] or any(g['c']==c and math.dist(g['m'],(x,y))<6 for c,x,y in MORE)): continue
    v=[k for k,q in g['v'] if q['len']>=20]
    if not v: continue
    M.append([g['c'],round(g['m'][0],1),round(g['m'][1],1)])
    for k in v: P[k]=len(M)
json.dump({'mouths':M,'places':P},open('caves.json','w'))
print(len(M),'mouths',len(P),'places')
