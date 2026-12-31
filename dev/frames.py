import json,re,math,collections,sys
from load import *
D='/home/claude/src/polestar/forever-db/data/'
rd=lambda n:[json.loads(l) for l in open(D+n+'.jsonl',encoding='utf8') if l.strip()]
LV={r['ui_map']:r for r in rd('ui_map')}
s=open('Pathlight/Routes.lua').read(); i=s.index('ns.F = {')
ER={int(a):dict(zip(('c','left','right','top','bottom'),map(float,b.split(',')))) for a,b in re.findall(r'\n\t\[(\d+)\] = \{ ([^}]*) \}',s[i:s.index('-- Flight points')])}
SP=collections.defaultdict(list)
for r in rd('spawn'): SP[(r['kind'],r['id'])].append((r['map'],r['x'],r['y']))
SRC=collections.defaultdict(list)
for r in rd('item_source'): SRC[r['item']].append((r['kind'],r['id'],r.get('chance',0)))
def w(b,x,y): return (int(b.get('c',b.get('map',0))),b['top']+(b['bottom']-b['top'])*y/100,b['left']+(b['right']-b['left'])*x/100)
def near(p,ts):
    d=[math.dist(p[1:],q[1:]) for t in ts for q in SP[t] if q[0]==p[0]]
    return min(d) if d else None
if __name__=='__main__':
    print('maps differing',sum(1 for m in ER if m in LV and max(abs(LV[m][k]-ER[m][k]) for k in('left','right','top','bottom'))>5),'of',len(ER))
    for st in steps(G['forever/horde/tauren/01-mulgore']):
        for o in st['goals']:
            if o.get('quest') in(746,99411,758,754): print({k:v for k,v in o.items() if k!='spotsPacked'})
    tab=collections.Counter(); bad=[]; seen=set()
    for gid in G:
        g=G[gid]
        if g.faction not in('Horde',None): continue
        for st in steps(g):
            for o in st['goals']:
                if 'x' not in o or o['map'] not in LV or o['map'] not in ER: continue
                ts=[]
                if o.get('npc'): ts.append(('npc',int(o['npc'])))
                if o.get('obj'): ts.append(('object',int(o['obj'])))
                if o['t']=='collect' and o.get('item'): ts+=[(k,i) for k,i,c in SRC[int(o['item'])] if c>=5 or k=='object']
                ts=[t for t in ts if SP[t]]
                if not ts: tab[(o['t'],o.get('f'),'unknown')]+=1; continue
                e=near(w(ER[o['map']],o['x'],o['y']),ts); l=near(w(LV[o['map']],o['x'],o['y']),ts)
                if e is None: continue
                v='same' if abs(e-l)<8 else 'era' if e<l else 'live'
                tab[(o['t'],o.get('f'),v)]+=1
                if (o.get('f')=='e')!=(v=='era') and v!='same':
                    k=(o['map'],o['x'],o['y'],o['t'])
                    if k not in seen: seen.add(k); bad.append((round(e),round(l),o.get('f'),gid[14:40],o['t'],o.get('title') or o.get('target') or o.get('itemName') or o.get('npcName'),o['map'],o['x'],o['y']))
    for k,v in sorted(tab.items(),key=str): print(k,v)
    print(len(bad))
    for b in bad[:60]: print(b)
