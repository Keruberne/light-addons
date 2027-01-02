"""Convert Polestar's compiled Horde levelling routes to Pathlight's compact text. GPL-3.0, see CREDITS.md."""
from load import *
import re,os
OUT='/home/claude/build/Pathlight/'
CLS={'DRUID','HUNTER','WARLOCK'}
base=G['forever/horde/02-the-barrens']
ids=[g for g in G if G[g].category=='Leveling' and G[g].faction in('Horde',None)]
ids+=[g for g in G if G[g].category=='Class' and G[g].faction in('Horde',None) and 'dungeon-set' not in g and G[g].classes and set(G[g].classes.values())<=CLS]
allnames={}
for g in G.values():
    if g.names: allnames.update(dict(g.names.items()))
unres=set()
def text(s,names):
    if not s: return ''
    def r(m):
        k=m.group(1)
        n=names.get(k) or allnames.get(k)
        if not n: unres.add(k); return k.split(':')[0]
        return n
    s=re.sub(r'\{(\w+:\d+)\}',r,s)
    s=re.sub(r'\s+',' ',s).strip()
    assert ']==]' not in s
    return s
j=lambda l:','.join(str(int(x)) for x in l) if l else ''
def names_(l): return ','.join(l) if l else ''
KNOWN={'onquest','complete','turnedin','level','has','available','dungeon','group'}
lua.globals().TD=None
lua.eval('function(s) local N=setmetatable({RegisterTravelData=function(t) TD=t end},{__index=function() return function() end end}) assert(loadstring(s))("Polestar",{Nav=N}) end')(open(A+'Polestar/Nav/TravelData.lua',encoding='utf8').read())
TD=py(lua.globals().TD)
# Things to fetch before a quest's own goal can be done, though the route only mentions them: item -> quest.
FETCH={15877:28,15882:30,15883:30,3467:498,3499:498,12887:5149,12888:5149,15447:6022,5851:1182}
# All the places of the Bauble Containers (forever-db), in percent of Moonglade's map.
BAUBLES=None
def baubles():
    global BAUBLES
    if BAUBLES is None:
        from frames import ER,rd
        b=ER[1450]; BAUBLES=['%.4g,%.4g'%((r['y']-b['left'])/(b['right']-b['left'])*100,(r['x']-b['top'])/(b['bottom']-b['top'])*100) for r in rd('spawn') if r['kind']=='object' and r['id']==177785 and r['map']==1]
        assert len(BAUBLES)==10
    return BAUBLES
INN={n:v for v in TD['inns'] for n in v['names']}
INNKEEPER='Innkeeper Adegwa'  # npc 9501, forever-db
QL={}; SEC={}
SPECIAL=['miscellaneous/cozy-sleeping-bag','miscellaneous/stalk-with-the-earthmother','events/winter-veil']
ids+=['forever/'+x for x in SPECIAL]
allied=lambda only: 'factions' in only and 'Horde' not in only['factions']
# A thing to collect first and then use for a quest (Prospector's Picks for the forge): the use it is for.
def usedfor(g,st,o):
    S=list(steps(g)); i=next((n for n,s in enumerate(S) if s.get('title')==st.get('title') and s['goals']==st['goals']),None)
    if i is None: return None
    k=st['goals'].index(o)
    for d in range(4):
        if i+d>=len(S): break
        for p in(S[i]['goals'][k+1:] if d==0 else S[i+d]['goals']):
            if p['t']=='use' and p.get('quest') and p.get('item')==o.get('item'): return p
# The quest a thing is bought for: one that uses something later in the step, or one of the section that asks for it.
import json
ITEMQ={}
for _l in open('/home/claude/src/polestar/forever-db/data/quest_objective.jsonl',encoding='utf8'):
    if _l.strip():
        _o=json.loads(_l)
        if _o['kind']=='item': ITEMQ.setdefault(_o['target'],set()).add(_o['quest'])
def boughtfor(g,st,o):
    k=st['goals'].index(o)
    for p in st['goals'][k+1:]:
        if p['t']=='use' and p.get('quest'): return int(p['quest']),p.get('oi','')
    want=ITEMQ.get(int(o['item']),set())
    for s in steps(g):
        for p in s['goals']:
            if p['t']=='turnin' and p.get('quest') and int(p['quest']) in want: return int(p['quest']),''
def conv(gid):
    special=gid[8:] in SPECIAL; carry=[]
    SEC[gid]=set()
    g=G[gid]; nm=dict(g.names.items()) if g.names else {}
    T=lambda s:text(s,nm)
    out=[]; stats=[0,0]
    for st in steps(g):
        if allied(st.get('only',{})): continue
        if gid.endswith('cozy-sleeping-bag') and any(o['t']=='sethome' for o in st['goals']):
            # Pathlight's own step in place of Polestar's Tarren Mill hint: bind at Hammerfall, on the road to the dam
            wet=next(o['quest'] for s in steps(g) for o in s['goals'] if o['t']=='accept' and o['title']=='Wet Job')
            i=INN['Hammerfall']
            out.append('\t'.join(['S','','','','','Before the dam: Hammerfall','Set your Hearthstone here on the way to Loch Modan. After the dam it brings you straight back to Arathi, close to Thoradin\'s Wall, instead of a long run out of the river. Then don\'t use the stone until the dam is done.']))
            out.append('\t'.join(['H',str(wet),'','','','','','w%d:1417'%i['c'],'%g,%g'%(i['wx'],i['wy']),'','','Hammerfall|'+INNKEEPER,'','','n']))
            # A player's own way to the dam, from his drawing on the map (27 December 2026)
            for title,note,at,where in [
                ('Into Loch Modan','Run through the tunnel from the Wetlands without stopping: the guards there attack Horde. Several stand together at the last tunnel. If they kill you and you cannot stealth or prowl, do not go back to your corpse: go as a ghost to the Spirit Healer at the graveyard in Loch Modan (32,47), past them all. Their attack flags you for PvP: stay a ghost until the timer by your portrait is over, or Alliance players kill you at the graveyard. Only then come back to life, and wait out the resurrection sickness.','26,12','The end of the tunnel'),
                ('To the loch','Turn east through the hills to the west shore of the loch. Coming from the graveyard: Alliance guards walk up and down the road, so keep off it and let them pass before you cross.','39,16','West shore'),
                ('Across the water','Swim straight across, just south of the dam. You come up on it from the east side, away from most of the guards.','56,17','East shore')]:
                out.append('\t'.join(['S','','','','',title,note]))
                out.append('\t'.join(['W',str(wet),'','','','','','1432',at,'','',where,'','']))
            continue
        if gid.endswith('cozy-sleeping-bag') and T(st.get('title',''))=='Out of the river' and any(w['k']=='bound' and not w.get('neg') for w in st.get('when',[])): continue
        flags=''; cond=[]; unknown=False
        for w in st.get('when',[]):
            k=w['k']; n='!' if w.get('neg') else ''
            if k=='dungeon': flags+='D'
            elif k=='group':
                if not n: flags+='G'
            elif k in('onquest','complete','turnedin'):
                q=w['q']; q=q if isinstance(q,list) else [q]
                cond.append(n+{'onquest':'o','complete':'c','turnedin':'t'}[k]+j(q))
            elif k=='level': cond.append({'>=':'g','<':'l'}[w['op']]+str(int(w['n'])))
            elif k=='has': cond.append(n+'h%d:%d'%(w['item'],w.get('n',1)))
            elif k=='available': cond.append(n+'a'+str(int(w['q'])))
            else: unknown=True
        along='along' in st
        lines=[]; hard=False; last=None
        for o in st['goals']:
            t=o['t']; q=o.get('quest'); only=o.get('only',{})
            if allied(only): continue
            if q and t=='accept' and str(o.get('qlvl','')).isdigit(): QL[int(q)]=int(o['qlvl'])
            if q and t!='accept': SEC[gid].add(int(q))
            if 'x' in o:
                fr=o.get('f','')
                # The very same numbers without the old-map mark beside it: they are today's map's.
                if fr and any(p is not o and p.get('map')==o['map'] and p.get('x')==o['x'] and p.get('y')==o['y'] and not p.get('f') for p in st['goals']): fr=''
                last=(o['map'],o['x'],o['y'],fr)
            kind=None; txt=''; num=''; a=b=''; extra=['','','']
            if t=='accept':
                kind='A'; num=o.get('qlvl',''); a=o.get('minLevel','')
                extra=[j(o.get('pre')),j(o.get('preAll')),j(o.get('closedBy'))]
                who=o.get('npcName') or o.get('objName') or o.get('itemName') or ''
                txt=o['title']+('|'+who if who else '')
            elif t=='turnin' and not o.get('direct'):
                kind='T'; who=o.get('npcName') or o.get('objName') or ''
                txt=o['title']+('|'+who if who else '')
            elif q and t in('kill','collect','use','interact','talk','complete'):
                kind='O'; num=o.get('oi',''); a=o.get('upto','')
                c=o.get('count'); c=' x%d'%c if c and c>1 else ''
                if t=='kill': txt='Kill '+o['target']+c
                elif t=='collect':
                    txt='Get '+o['itemName']+c
                    if o.get('from'): txt+=' ('+o['from']+')'
                elif t=='use': txt='Use '+o['itemName']
                elif t=='interact': txt='Use '+o.get('objName','object')
                elif t=='talk': txt='Talk to '+o.get('npcName','')
                else: txt='Finish '+o['title']
            else:
                kind='N'
                if t=='turnin': txt='Optional hand-in: '+o['title']
                elif t=='train': txt='Train your class skills' if o.get('class') else ('Train '+str(o['skill']) if o.get('skill') else 'Train at '+o.get('npcName','the trainer'))
                elif t=='fly': txt='Fly to '+o['location']
                elif t=='getfp': txt='Learn the flight path: '+o['location']
                elif t=='sethome': txt='Set your hearthstone: '+o.get('location','nearest inn')
                elif t=='hearth': txt='Hearth to '+o['location']
                elif t=='goto': txt='Go to '+T(o['text']) if o.get('text') else ''
                elif t=='enter': txt='Enter '+T(o.get('location') or o.get('text') or '')
                elif t=='vendor': txt='Sell and repair'
                elif t=='buy': txt='Buy '+o['itemName']+(' x%d'%o['count'] if o.get('count',1)>1 else '')
                elif t=='collect': txt='Collect '+o['itemName']+(' x%d'%o['count'] if o.get('count',1)>1 else '')
                elif t=='kill': txt='Kill '+o['target']
                elif t=='talk': txt='Talk to '+o.get('npcName','')
                elif t=='use': txt='Use '+o['itemName']
                elif t=='interact': txt='Use '+o.get('objName','')
                elif t=='level': txt='Reach level %d'%o['level']; num=int(o['level'])
                elif t in('note','task'): txt=T(o.get('text',''))
                elif t=='equip': txt='Equip '+o['itemName']
                elif t=='abandon': txt='Abandon '+o['title']
                elif t=='die': txt='Death-skip to '+o.get('location','')
                elif t=='cast': txt='Cast '+o.get('spellName','')
            use=usedfor(g,st,o) if kind=='N' and t=='collect' and o.get('item') else None
            if use: kind='C'; q=use['quest']; num=use.get('oi',''); a=o.get('count') or 1; txt='Collect '+o['itemName']+(' ('+o['from']+')' if o.get('from') else '')
            fetch=FETCH.get(int(o['item'])) if kind=='N' and t=='collect' and o.get('item') else None
            if fetch:
                kind='C'; q=fetch; num=''; a=o.get('count') or 1; use=True
                txt='Collect '+o['itemName']+(' (Bauble Container)' if int(o['item'])==15877 else '')
            who_=None
            if t=='buy' and kind=='N' and o.get('item'):
                a=o.get('count') or 1
                at=o if 'x' in o else next((c for c in o.get('candidates',[]) if last and c['map']==last[0] and 'x' in c),None)
                buy=not o.get('optional') and at and at.get('npcName') and boughtfor(g,st,o)
                if buy:
                    kind='C'; q,num=buy; who_=at['npcName']; txt='Buy '+o['itemName']+'|'+who_
                    last=(at['map'],at['x'],at['y'],at.get('f',''))
                    SEC[gid].add(int(q))
            # Making an inn one's home is a goal of the route, done while in town (Engine.lua, state "H").
            if t=='sethome' and kind=='N' and 'x' in o and o.get('npcName'):
                kind='H'; q=None; who_=o['npcName']; txt=o['location']+'|'+who_
            txt=T(txt)
            if not txt.strip() or txt in('Enter',): continue
            if kind!='N': hard=True
            pts=''
            pos=last
            if pos:
                P=[(pos[1],pos[2])]
                if kind in('O','C') and o.get('spotsPacked'):
                    sp=[]
                    for s in o['spotsPacked'].split(';'):
                        f=s.split(',')
                        if len(f)>5 and f[5]=='1': continue
                        sp.append((float(f[4]) if len(f)>4 and f[4] else 0,float(f[0]),float(f[1])))
                    sp.sort(key=lambda s:-s[0])
                    P+=[(x,y) for _,x,y in sp[:6]]
                pts=';'.join('%g,%g'%p for p in P)
            if fetch and int(o['item'])==15877 and pos and pos[0]==1450: pts=';'.join(baubles())
            mp='%d%s'%(pos[0],pos[3]) if pos else ''
            ln=[kind,str(int(q)) if q else '',str(num),str(a)]+extra+[mp,pts,names_(only.get('classes')),names_(only.get('races')),txt,'x' if t=='accept' and (o.get('limit') or o.get('escort')) else '',str(o['item']) if (t=='use' and q) or use or t=='buy' else str(o.get('startItem','')) if t=='complete' else '','n' if (t in('accept','turnin') and o.get('npcName')) or (t=='talk' and q) or who_ else '']
            if kind=='O' and q and int(q)==28 and t=='complete': ln[13]='15877' # the button for using it
            assert all('\t' not in x and '\n' not in x for x in ln)
            lines.append('\t'.join(ln))
        if not lines and not st.get('note'): continue
        if special and not hard:       # what to know on the way goes with the next quest step
            if st.get('note') and not any(c.startswith(T(st.get('title',''))) for c in carry): carry.append(T(st.get('title','')).rstrip('.')+': '+T(st['note']))
        elif not hard and unknown: continue      # a travel hint whose condition Pathlight does not check
        if along: flags+='L'
        only=st.get('only',{})
        out.append('\t'.join(['S',flags,' '.join(cond),names_(only.get('classes')),names_(only.get('races')),T(st.get('title','')),' '.join(carry+[T(st.get('note',''))]).strip() if hard else T(st.get('note',''))]))
        if hard: carry=[]
        if gid.endswith('cozy-sleeping-bag') and st.get('title','').startswith('The dam in'):
            ledge=' The figurine is on a ledge just below the top of the dam, on its north face. Step off slowly; walking backwards keeps you from overshooting the ledge.'
            sect=out.pop().split('\t')
            for cls,note in [('HUNTER,WARLOCK','From the east side one guard is in the way. Send your pet at him, run past while it holds him, then call it back and drop down to the figurine.'),
                             ('DRUID,MAGE,PALADIN,PRIEST,ROGUE,SHAMAN,WARRIOR','Careful: the guards (level 30) on the dam attack Horde. From the east side there is only one in the way: sneak or run past him without stopping. Without a pet, level 27 or more is safer.')]:
                out.append('\t'.join(sect[:3]+[cls]+sect[4:6]+[note+ledge])); out+=lines
            continue
        out+=lines
    return '\n'.join(out)
hdr='-- Generated by convert.py from Polestar %s (GPL-3.0-only, https://github.com/Polestar-Guides/polestar), commit 9f56f01aac04.\n-- See CREDITS.md and LICENSE-DATA.txt.\n'%'0.5.1'
o=[hdr+'local _, ns = ...\nns.G = {}\nlocal G = ns.G\n']
for gid in ids:
    g=G[gid]; body=conv(gid)
    nx=g.next if g.next in G else None
    o.append('G["%s"] = { t = "%s", a = %d, b = %d, cat = "%s"%s%s%s, q = ",%s,", s = [==[\n%s]==] }\n'%(gid.replace('forever/',''),text(g.title,dict(g.names.items()) if g.names else {}).replace('"',"'"),g.minLevel,g.maxLevel,'Special' if gid[8:] in SPECIAL else g.category,
      ', n = "%s"'%nx.replace('forever/','') if nx else '',
      ', r = "%s"'%','.join(g.races.values()) if g.races else '', ', c = "%s"'%','.join(g.classes.values()) if g.classes else '', ','.join(map(str,sorted(SEC[gid]))), body))
import dungeons
QNAMES={}
o+=dungeons.build(QL,CLS,{int(x) for x in re.findall(r'^A\t(\d+)\t','\n'.join(o),re.M)})
def bearers(): # named enemies that carry the start of a quest: quest -> who
    N={x['id']:x.get('name') for x in dungeons.T('npc')}; B={}; A={int(x) for x in re.findall(r'^A\t(\d+)\t','\n'.join(o),re.M)}; K={}
    for x in dungeons.T('item_source'):
        if x['kind']=='npc' and (x.get('chance') or 0)>=50 and N.get(x['id']): K.setdefault(x['item'],set()).add(N[x['id']])
    for x in dungeons.T('quest_start'):
        if x['kind']=='item' and x['quest'] in A and 0<len(K.get(x['id'],()))<5: B[x['quest']]=sorted(K[x['id']])
    return B
o.append('ns.Bearer = {'+','.join('[%d]={%s}'%(q,','.join('"%s"'%n for n in w)) for q,w in sorted(bearers().items()))+'}\n')
o.append('ns.Q = {'+','.join('[%d]=%d'%x for x in sorted(QL.items()))+'}\n')
o.append('ns.F = {\n'+''.join('\t[%d] = { %d, %g, %g, %g, %g },\n'%(m,f['c'],f['left'],f['right'],f['top'],f['bottom']) for m,f in sorted(FR.items()))+'}\n')
o.append('-- Flight points the Horde uses (id: continent, north, west, map, name), boats and zeppelins: from Polestar\'s Nav/TravelData.lua.\nns.Taxi = {\n')
taxi=lua.globals().TD.taxi
import json,os
R=os.environ.get('POLESTAR','/home/claude/src/polestar')
fm={}
for l in open(R+'/forever-db/data/npc.jsonl',encoding='utf8'):
    if l.strip():
        x=json.loads(l)
        if any(k in (x.get('subname') or '') for k in('Wind Rider Master','Bat Handler','Flight Master')) and 'DEBUG' not in x['name']: fm[x['id']]=x['name']
fs=[]
for l in open(R+'/forever-db/data/spawn.jsonl',encoding='utf8'):
    if l.strip():
        x=json.loads(l)
        if x['kind']=='npc' and x['id'] in fm: fs.append(x)
def master(c,wx,wy):
    n=[((s['x']-wx)**2+(s['y']-wy)**2,fm[s['id']]) for s in fs if s['map']==c]
    if not n or min(n)[0]>=60**2: return '',wx,wy
    who=min(n)[1]
    # Where the person stands, not where the wind riders land.
    s=min((s for s in fs if s['map']==c and fm[s['id']]==who),key=lambda s:(s['x']-wx)**2+(s['y']-wy)**2)
    return who,s['x'],s['y']
for k in taxi:
    t=dict(taxi[k].items())
    if t[8] in(2,3) and not t.get(10): o.append('\t[%d] = { %d, %g, %g, %d, "%s", "%s" },\n'%(t[1],t[2],*master(t[2],t[3],t[4])[1:],t[5],t[9].split(',')[0],master(t[2],t[3],t[4])[0]))
ours={int(taxi[k][1]) for k in taxi if taxi[k][8] in(2,3) and not taxi[k][10]}
FL=[int(v) for v in lua.globals().TD.flights.values()]; hop=__import__("collections").defaultdict(list)
for i in range(0,len(FL),3):
    if FL[i] in ours and FL[i+1] in ours: hop[FL[i]]+=FL[i+1:i+3]
o.append('}\n-- Yards flown from one flight point straight to the next ones: from = { to, yards, ... }.\nns.Hops = {\n'+''.join('\t[%d] = { %s },\n'%(k,', '.join(map(str,v))) for k,v in sorted(hop.items())))
o.append('}\nns.Ships = {\n')
ZM={}
for l in open(R+'/forever-db/data/npc.jsonl',encoding='utf8'):
    if '"Zeppelin Master"' in l: x=json.loads(l); ZM[x['id']]=x['name']
ZS=[x for x in map(json.loads,filter(str.strip,open(R+'/forever-db/data/spawn.jsonl',encoding='utf8'))) if x['kind']=='npc' and x['id'] in ZM]
def zep(e):
    s=min((s for s in ZS if s['map']==e[1]),key=lambda s:(s['x']-e[2])**2+(s['y']-e[3])**2); assert (s['x']-e[2])**2+(s['y']-e[3])**2<25; return ZM[s['id']]
for z in TD['transports']:
    # The zeppelin master of a dock: the docks of one tower are a few steps apart, he tells them from each other.
    if z['faction'] in(2,3): o.append('\t{ "%s", %s },\n'%(z['kind'],', '.join('{ %d, %g, %g, %d, "%s"%s }'%(e[1],e[2],e[3],e[4],e[0],', "%s"'%zep(e) if z['kind']=='zeppelin' else '') for e in(z['a'],z['b']))))
o.append('}\n-- Inns the Horde can bind at, by the name the game gives the bind (continent, north, west).\nns.Inns = {\n')
inns={}
for v in TD['inns']:
    if v.get('faction') in(2,3,None):
        for n in v['names']: inns.setdefault(n,(v['c'],v['wx'],v['wy']))
for n in sorted(inns): o.append('\t["%s"] = { %d, %g, %g },\n'%((n,)+inns[n]))
o.append('}\n')
# Hunts spread thinly over a zone (single animals far apart, not camps): marked "r", done on the way to other work.
import math
CAMPS=re.compile(r"Bristleback|Palemane|Scarlet|Razormane|Dunemaul|Gordunni|Woodpaw|Witherbark|Twilight|Canvas|Collar|Insignia|Skull|Mirefin|Wrathtail|Wastewander|Ghoul|Windfury|Winterfall|Dredge|Firemane|Dalaran|Friar|Talk to|Boss |Tools|Eggs|Residue|Core|Heart of Flame|Kron's|Darter|Encrusted|Ornament|Flayer$|Searing|Fungal Spores")
def roams(f):
    if f[0]!='O' or f[13] or CAMPS.search(f[11]): return False
    pts=[tuple(map(float,p)) for p in re.findall(r'([-\d.]+),([-\d.]+)',f[8])]
    if len(pts)<5: return False
    if f[7][0]!='w':
        b=FR.get(int(f[7].rstrip('e')))
        if not b: return False
        pts=[(b['top']+(b['bottom']-b['top'])*y/100,b['left']+(b['right']-b['left'])*x/100) for x,y in pts]
    near=sorted(min(math.dist(a,b) for j,b in enumerate(pts) if j!=i) for i,a in enumerate(pts))
    return max(math.dist(a,b) for a in pts for b in pts)>=600 and near[(len(near)-1)//2]>=80
CAVES=json.load(open('caves.json'))
SPREAD=json.load(open('spread.json')) # animals that live all over, though the route names one spot (spread.py)
def mark(l):
    f=l.split('\t')
    if len(f)==15 and not f[14] and roams(f): f[14]='r'
    more=SPREAD.get('|'.join((f[1],f[2],f[7]))) if len(f)==15 and f[0]=='O' and not f[13] and not f[14] else None
    if more: f[8]=';'.join(dict.fromkeys(f[8].split(';')+more)); f[14]='r'
    if len(f)==15 and f[7]: # the mouths of the caves its places lie in (caves.json: cavescan.py)
        m=[CAVES['places'].get(f[7]+'|'+p) for p in f[8].split(';')]
        m=sorted({x for x in m if x},key=lambda x:-m.count(x))[:3]
        if m: f.append(('*' if all(CAVES['places'].get(f[7]+'|'+p) for p in f[8].split(';')) else '')+','.join(map(str,m))) # *: all of them
    return '\t'.join(f)
out='\n'.join(mark(l) if l[1:2]=='\t' and l[0] in 'ATOCWN' else l for l in ''.join(o).split('\n'))
# "Kill these as you meet them" is only true of spread-out hunts. A camp's step is named after who is there.
MEET=': kill these as you meet them'
def retitle(text):
    L=text.split('\n')
    for i,l in enumerate(L):
        if not l.startswith('S\t') or MEET not in l: continue
        names=[];roam=0
        for m in L[i+1:]:
            if m[:2]=='S\t' or m.startswith(']'): break
            f=m.split('\t')
            if f[0]!='O': continue
            if len(f)>14 and f[14]=='r': roam+=1; continue
            t=re.sub(r' x\d+','',f[11]); src=re.search(r'\(([^)]*)\)$',t)
            n=src[1] if src else re.sub(r'^(Kill|Get|Use|Talk to|Collect|Finish) ','',t)
            if n not in names: names.append(n)
        new=': '+', '.join(names[:2])+(' and more' if len(names)>2 else '') if names else ': hunt these on the way' if roam else ''
        L[i]=l.replace(MEET,new)
    return '\n'.join(L)
out=retitle(out)
a='Collect Sunscale Feather (Sunscale Lashtail)'; assert a in out; out=out.replace(a,'Collect Sunscale Feather (any Sunscale raptor)')
a='Most Sunscale raptors drop a Sunscale Feather, and each nest takes one.'; assert a in out; out=out.replace(a,'Each nest takes one Sunscale Feather. About every second Scytheclaw drops one, other Sunscale raptors less often.')
out+='-- Mouths of caves, mines and crypts with quest work inside (continent, north, west).\nns.Mouths = {\n'+''.join('\t{ %d, %g, %g },\n'%tuple(m) for m in CAVES['mouths'])+'}\n'
# A later "finish it" step of such a hunt is the same hunt: marked too, with all its places after its own.
def finishing(text):
    L=text.split('\n'); start=0
    for e,l in enumerate(L+['G["']):
        if not l.startswith('G["'): continue
        hunts={}
        for m in L[start:e]:
            f=m.split('\t')
            if f[0]=='O' and len(f)>14 and f[14]=='r': hunts.setdefault((f[1],f[2],f[7]),f[8])
        for i in range(start,e):
            f=L[i].split('\t')
            if f[0]=='O' and len(f)>14 and not f[14] and not f[13] and (f[1],f[2],f[7]) in hunts:
                own=f[8].split(';'); f[8]=';'.join(dict.fromkeys(own+hunts[(f[1],f[2],f[7])].split(';'))); f[14]='r'; L[i]='\t'.join(f); print('finishing',f[11])
        start=e
    return '\n'.join(L)
out=finishing(out)
# Gathering the Cure: the Earthroot is bought from Hula'mahi (three at a time), or picked by a herbalist.
def earthroot(out):
    from frames import rd,ER
    t0='40.4,51.74'
    ids={r['id'] for r in rd('object') if r.get('name')=='Earthroot'}; b=ER[1413]
    P=set()
    for r in rd('spawn'):
        if r['kind']=='object' and r['id'] in ids and r['map']==1 and b['bottom']<r['x']<b['top'] and b['right']<r['y']<b['left']:
            y=(r['x']-b['top'])/(b['bottom']-b['top'])*100
            if y<50: P.add('%.1f,%.1f'%((r['y']-b['left'])/(b['right']-b['left'])*100,y))
    who='\tTauren,Skyborne\t'
    buy=lambda n:'C\t6128\t\t%d\t\t\t\t1413\t51.35,30.2\t\t\tBuy Earthroot|Hula\'mahi\t\t2449\tn'%n
    S=lambda cond,note:'S\t\t'+cond+'\tDRUID'+who+'Earthroot\t'+note
    # Bought there: it comes by mail, and any mailbox has it.
    BOX={1456:'45.24,59.43',1454:'53.46,65.89;50.68,70.38;60.67,55.47;62.27,40.5;38.17,74.87;51.68,46.81;48.3,37.67',1413:'52.03,30.43'}
    M=' m2449:5'; box=lambda maps,pre='':S('!p182'+M,"The Earthroot you bought is waiting in the mail: any mailbox has it.")+''.join('\nC\t6128\t\t5\t%s\t\t\t%d\t%s\t\t\tTake the Earthroot out|Mailbox\t\t2449\t'%(pre,m,BOX[m]) for m in maps)+'\n'
    N=' !m2449:5'
    old=re.compile(r'N\t\t\t5\t\t\t\t1413\t51\.35,30\.2\t\t\tBuy Earthroot x5\t\t2449\t')
    out,n=old.subn(lambda m:box(BOX)+S('!p182'+N,"Hula'mahi stands by the wind rider master in the Crossroads and has three Earthroot at a time. Buy what is there now and the rest when you are back with the horns. Sold out? The Auction House has it too: a character of yours in a city can mail it to you.")+'\n'+buy(3),out); assert n==2,n
    out,n=re.subn(r'(O\t6128\t2\t[^\n]*\n)O\t6128\t1\t[^\n]*',lambda m:m[1]+box(BOX)+S('!p182 !s2449'+N,"The last Earthroot: Hula'mahi in the Crossroads may have more by now. If not, the Auction House is next.")+'\n'+buy(5)+'\n'+S('!p182 s2449'+N,"Hula'mahi is sold out. Search for Earthroot at the Auction House, buy what is missing (a stack of any size will do).")+'\n'+buy(5).replace("1413\t51.35,30.2","1456\t40.4,51.74").replace("Hula'mahi","Auction House")[:-1]+'\n'+buy(5).replace("1413\t51.35,30.2","1454\t55.89,62.69").replace("Hula'mahi","Auction House")[:-1]+'\n'+S('p182',"Pick Earthroot along the hills, or buy it from Hula'mahi in the Crossroads.")+'\nO\t6128\t1\t\t\t\t\t1413e\t'+';'.join(sorted(P))+'\t\t\tGet Earthroot x5\t\t\t',out); assert n==2,n
    # Best of all: at the Auction House in Thunder Bluff, where the quest line starts (cheaper than hers).
    step=S('!p182'+N,"You need five Earthroot for this quest line soon, and Hula'mahi in the Crossroads is often sold out. Compare the price: she takes 80 copper each. Too dear? Press Skip.")+'\n'+buy(5).replace("5\t\t\t\t1413\t51.35,30.2","5\t6126\t\t\t1456\t"+t0).replace("Hula'mahi","Auction House")[:-1]+'\n'+box([1456],'6126')[:-1]
    L=out.split('\n'); n=0; i=0
    while i<len(L):
        if L[i].startswith('A\t6126\t'):
            while not L[i].startswith('S\t'): i+=1
            L[i:i]=step.split('\n'); n+=1; i+=4
        i+=1
    assert n==2,n
    return '\n'.join(L)
out=earthroot(out)
# Hunts with several places: "h", so that the arrow becomes a ring once the player is among the animals (UI.lua).
def hunting(out):
    from frames import rd
    from hunts import dropper,named
    N=named()
    npc=set(); drop={}
    for r in rd('item_source'):
        if r['kind']=='npc': drop[r['item']]=True
    for r in rd('quest_objective'):
        # a single named enemy is at one place at a time: there the arrow stays
        if r['kind']=='kill' and (r.get('count') or 1)>1 or r['kind']=='item' and drop.get(r['target']): npc.add((str(r['quest']),str(r['n'])))
    L=out.split('\n'); n=0
    for i,l in enumerate(L):
        if not l.startswith('O\t'): continue
        end=']==]' in l and l[l.index(']==]'):] or ''
        f=l[:len(l)-len(end)].split('\t')
        if len(f)>14 and not f[14] and not f[13] and len(set(f[8].split(';')))>=3 and ((f[1],f[2]) in npc or (dropper(f[11],N) or (0,0,False))[2]): f[14]='h'; L[i]='\t'.join(f)+end; n+=1
    print('hunts',n); return '\n'.join(L)
out=hunting(out)
# An item to use on the animals of a hunt: it is used wherever they are, not at the one place the route gives.
# "H" and "h": the ring, as wide as the hunt's own.
def onhunt(out):
    L=out.split('\n'); n=0; step=[]
    def split(l):
        end=l[l.index(']==]'):] if ']==]' in l else ''
        return l[:len(l)-len(end)].split('\t'),end
    def flush():
        nonlocal n
        for i,a,end in step:
            if not a[13] or a[14] or a[1]=='6621': continue # 6621: a banner for one exact place
            m=[b for _,b,_ in step if b[1:3]==a[1:3] and b[7]==a[7] and not b[13] and b[14] in('','r','h') and len(set(b[8].split(';')))>=3]
            if not m: continue
            m.sort(key=lambda b:b[14]!='r')
            a[8]=';'.join(dict.fromkeys(a[8].split(';')+m[0][8].split(';'))); a[14]={'r':'H','h':'h','':''}[m[0][14]]
            L[i]='\t'.join(a)+end; n+=1
    for i,l in enumerate(L):
        if l.startswith(('S\t','G["')) or l.endswith('[==['): flush(); step=[]
        elif l.startswith('O\t'):
            f,end=split(l)
            if len(f)>14: step.append((i,f,end))
    flush(); print('items on hunts',n); return '\n'.join(L)
out=onhunt(out)
from gather import gather
out=gather(out)
print('roaming hunts',len(re.findall(r'\nO\t.*\tr(?=\n|\])',out)))
# The sleeping bag: what its first quests give, and what that is good for (Icy Veins, WoW Forever).
def bag(out):
    i=out.index('G["'+re.search(r'G\["([^"]*cozy-sleeping-bag)"\]',out)[1]); j=out.index(']==]',i); t=out[i:j]
    def add(title,text,n=1):
        nonlocal t
        t,k=re.subn(r'(\nS\t[^\n]*\t'+re.escape(title)+r'\t[^\n]*)',lambda m:m[1]+' '+text,t); assert k==n,(title,k)
    add('Its twin in Westfall','Keep the Swiftness Potion this gives you: it is for the dam.')
    add('Stonetalon Mountains','The hand-in gives a 12-slot bag.')
    add('Into Loch Modan','A Swiftness Potion helps here if you have a spare one, but keep one for the dam.')
    add('The dam in Loch Modan','A second guard patrols in and out of the gate: wait until he has left again and is well away. Drink the Swiftness Potion right before you run past the guard: it lasts 15 seconds. Druids: drink first, then change form. Save the Student Fodder from the last quest for here: it heals you fully, so eat one when the guard has you low.',2)
    # Two more of them, for whoever has no pet to send ahead and cannot hide: in the city, before the zeppelin.
    WHO='DRUID,MAGE,PALADIN,PRIEST,SHAMAN,WARRIOR'
    def potions(pre,q,n,cls,spell,why):
        S=lambda cond,note:'S\t\t%s\t%s\t\tSwiftness Potions\t%s'%((spell+cond).strip(),cls,note)
        g=lambda text,m,at,who:'C\t%d\t\t%d\t%d\t\t\t%d\t%s\t\t\t%s|%s\t\t2459\t'%(q,n,pre,m,at,text,who)
        buy=[g('Buy Swiftness Potion',1454,'55.89,62.69','Auction House'),g('Buy Swiftness Potion',1458,'64.44,52.4','Auction House')]
        FREE=" Or get two for nothing: Apothecary Helbrim in the Crossroads has Fungal Spores and then Apothecary Zamah, from level 10. Zamah, in the cave under Spirit Rise in Thunder Bluff, lets you choose them."
        return '\n'.join([S(' !m2459:%d !t853'%n,why+FREE),*buy,S(' !m2459:%d t853'%n,why),*buy,
            S(' m2459:%d'%n,"The potions you bought are waiting in the mail: any mailbox has them."),
            g('Take the potions out',1454,'53.46,65.89;50.68,70.38;60.67,55.47','Mailbox'),g('Take the potions out',1458,'62.14,51.55;69.75,51.62;62.2,36.47;69.81,36.55','Mailbox')])
    FOOT="Mainly for the guard on the dam in Loch Modan: he is level 30, and you have no pet to send at him and no stealth. The other one gets you through the guarded tunnel on the way there. About 3 silver each at the Auction House. Rather not? Press Skip."
    PET="Not a must: your pet can hold the guard on the dam. But one of these speeds up the run through the guarded tunnel into Loch Modan. About 3 silver at the Auction House. Rather not? Press Skip."
    for title,pre,q in (('Along the coast to Westfall',79007,79974),('Before the dam: Hammerfall',79974,79975)):
        t,k=re.subn(r'\n(?=S\t[^\n]*\t'+re.escape(title)+r'\t)',lambda m:'\n'+potions(pre,q,2,WHO,'!k5215',FOOT)+'\n'+potions(pre,q,1,'HUNTER,WARLOCK','',PET)+'\n',t); assert k==1,(title,k)
    # Where a path starts, or a drop: the arrow leads there first. W: quest, how close is there (yards), and how close
    # to what comes after makes it needless.
    def way(text,q,reach,past,then=None):
        nonlocal t
        t,k=re.subn(r'(?m)^N\t{7}(\S+\t\S+\t\t\t)Go to '+re.escape(text)+r'(\t*)$',
            lambda m:'W\t%d\t%d\t%d\t\t\t\t'%(q,reach,past)+m[1]+text+m[2]+('\nS\t\t\t\t\t'+'\t'.join(then) if then else ''),t); assert k==1,(text,k)
    way("Stranglethorn's west coast",79007,60,1100)
    way('Path into the hills',79192,45,60,('The camp','Follow the path west to the camp; the Pocket Litter lies on a crate beside its tent. The hand-in gives a 12-slot bag.'))
    way('The drop to the ledge',79980,15,30,('Down to the ledge','Drop carefully down the steep slope north to the Mound of Dirt on the ledge below. A missed jump only slides you down: hug the cliff and walk back up.'))
    way('Fallen cart',79975,22,40)
    # The river only matters to who jumps: said at the dam. And the camp is climbed from the Hillsbrad side.
    t,k=re.subn(r'(?m)^S\t[^\n]*\tOut of the river\t[^\n]*\n(?:N\t[^\n]*\n)*','',t); assert k==1,k
    t,k=re.subn(r'(?m)^(S\t[^\n]*\tThe hidden camp\t)[^\n]*$',lambda m:m[1]+"Up the fallen cart and its ladder onto the low piece of wall. Turn right there, south-west: climb the rubble from rock to rock along the wall, then the big square stone blocks up to the ledge, and in past the cargo netting to the camp with the torch. Go slowly, a fall means starting again at the cart. If you get stuck at the netting, a smaller form helps.",t); assert k==1,k
    t,k=re.subn(r"(?m)^(S\t[^\n]*\tThoradin's Wall\t)[^\n]*$",lambda m:m[1]+"Follow Thoradin's Wall north from the gate to a fallen cart leaning against it. The Arathi side is the calmer one: go through the gate, keep close to the wall, away from the beasts in the fields, and at 25,21 there is a hole in the wall right at the cart. The Hillsbrad side leads there too.",t); assert k==1,k
    for a,b in (('1417\t22.4,24.23','1424\t85.6,52.26'),('1417\t22.3,24.18','1424\t85.5,52.2')): assert a in t; t=t.replace(a,b)
    add('The dam in Loch Modan',"With Eagle's Fist taken, use your Hearthstone right on the ledge. If it is not ready: jump into the river below, and climb out on the west bank well before the waterfall, because that fall kills.",2)
    return out[:i]+t+out[j:]
out=bag(out)
a='A\t884\t24\t10\t'; assert out.count(a)==2; out=out.replace(a,'A\t884\t24\t23\t') # Owatanka is 24 and the note says to leave him alone below 23
a='Supervisor Lugwizzle carries the key.'; assert a in out; out=out.replace(a,'Supervisor Lugwizzle carries the key. He is high up on the drilling rig in the middle of the camp: take the ramp.')
a="Steer Va'xug Firefure's Eye of Kilrogg out of the ravine to the main road within four minutes; if the channel breaks, ask Va'xug Firefure again."; assert a in out; out=out.replace(a,"Lead the Eye of Kilrogg out of the ravine to the main road, within four minutes: the arrow points to the road. Hand in the quest to the Eye itself. Did it go wrong? Ask Va'xug Firefure again.")
from grow import grow
out,_=grow(out)
import hunts
open(OUT+'Routes.lua','w',encoding='utf8').write(out+hunts.hunts(out))
print(len(ids),os.path.getsize(OUT+'Routes.lua'),'unresolved',len(unres),list(unres)[:10])
