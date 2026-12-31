import json,math,re,collections
from nav import A
s=open(A+'Polestar_Nav/Nav/Chokepoints.lua').read(); CH=[]
for c,b in re.findall(r'PolestarNavChokepoints\[(\d+)\] = \{\n(.*?)\n\}',s,re.S):
    for l in b.split('\n'):
        k=re.search(r'kind = "(\w+)", name = "([^"]*)"',l)
        if k: CH.append((int(c),*[float(re.search(r'\b'+a+r' = ([-\d.]+)',l)[1]) for a in('wx','wy','z','r')],k[1],k[2]))
O={}
for i in(0,1): O.update(json.load(open('/tmp/caves%d.json'%i)))
CAVE={'cave','mine','crypt','barrow','tunnel','tomb'}
gr=[]
for k,v in O.items():
    if 'fail' in v: continue
    c,x,y,z=v['m']
    for g in gr:
        if g['c']==c and math.dist(g['m'],(x,y))<25: break
    else: g={'c':c,'m':(x,y),'z':z,'v':[]}; gr.append(g)
    g['v'].append((k,v))
for g in gr:
    n=sorted((math.dist(g['m'],h[1:3]),h[5],h[6]) for h in CH if h[0]==g['c'] and abs(h[3]-g['z'])<35)
    n=[q for q in n if q[0]<60]
    g['near']=n[:3]; g['cave']=next((q for q in n if q[1] in CAVE),None); g['max']=max(v['len'] for k,v in g['v'])
if __name__=='__main__':
    for g in sorted(gr,key=lambda g:(g['cave'] is None,-g['max'])):
        T=collections.Counter(t.split('|')[-1][:38] for k,v in g['v'] for t in v['t'][:1])
        print('CAVE' if g['cave'] else '----',g['c'],g['v'][0][0].split('|')[0],[round(a) for a in g['m']],'n',len(g['v']),'max',g['max'],[(round(a),b,c) for a,b,c in g['near'][:2]],list(T)[:3])
    print(len(gr))
    for k,v in O.items():
        if 'fail' in v: print('FAIL',k,v['t'])
