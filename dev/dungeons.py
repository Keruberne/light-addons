"""Dungeon quest lists from Polestar's open Forever database (forever-db, GPL-3.0; see its NOTICE.md)."""
import json,re,collections,os
from load import FR
R=os.environ.get('POLESTAR','/home/claude/src/polestar')
T=lambda f:[json.loads(l) for l in open(f'{R}/forever-db/data/{f}.jsonl',encoding='utf8') if l.strip()]
AREAS=[('Ragefire Chasm',2437,'ragefire-chasm'),('Wailing Caverns',718,'wailing-caverns'),('Ruins of Lordaeron',16611,'ruins-of-lordaeron'),
 ('Shadowfang Keep',209,'shadowfang-keep'),('Blackfathom Deeps',719,'blackfathom-deeps'),('Excavation Site: Wetlands',16732,'excavation-site-wetlands'),
 ('Razorfen Kraul',1717,'razorfen-kraul'),('Gnomeregan',133,'gnomeregan'),('City of Dalaran',16544,'city-of-dalaran'),('Scarlet Monastery',796,'scarlet-monastery'),
 ('The Drowned City',16550,'the-drowned-city'),('Razorfen Downs',722,'razorfen-downs'),("Krol'dok Stronghold",16842,'kroldok-stronghold'),('Uldaman',1517,'uldaman'),
 ("Zul'Farrak",978,'zulfarrak'),('Maraudon',2100,'maraudon'),('Sunken Temple',1417,'sunken-temple'),('Alcaz Prison',16620,'alcaz-prison'),
 ('Blackrock Depths',1584,'blackrock-depths'),('Blackmaw Hold',16554,'blackmaw-hold'),('Blackrock Spire',1583,'blackrock-spire'),
 ('Scholomance',2057,'scholomance'),('Stratholme',2017,'stratholme'),('Dire Maul',2557,'dire-maul')]
CB={1:'WARRIOR',2:'PALADIN',4:'HUNTER',8:'ROGUE',16:'PRIEST',64:'SHAMAN',128:'MAGE',256:'WARLOCK',1024:'DRUID'}
RB={2:'Orc',16:'Scourge',32:'Tauren',128:'Troll',1<<33:'Skyborne'}
FOLLOW={3369:6981} # a quest that only comes after another, which the database doesn't say
def build(QL,keep,have=()):
    Q={x['id']:x for x in T('quest') if x.get('title')}
    npc={x['id']:x.get('name') for x in T('npc')}; obj={x['id']:x.get('name') for x in T('object')}; item={x['id']:x.get('name') for x in T('item')}
    S=collections.defaultdict(list)
    for s in T('spawn'):
        if s['map'] in(0,1,2991): S[s['kind'],s['id']].append(s)
    maps=T('ui_map'); ZN=json.load(open('zones.json'))
    def zone(c,x,y):
        # zone maps are rectangles that overlap: a city's when inside it, else the zone the point is most central to
        best=None
        for m in maps:
            if m['map']==c and m['bottom']<=x<=m['top'] and m['right']<=y<=m['left'] and str(m['ui_map']) in ZN and m['ui_map'] not in(1414,1415,947):
                hx,hy=(m['top']-m['bottom'])/2,(m['left']-m['right'])/2
                a=(0 if hx*hy<1.2e6 else 1, max(abs(x-(m['top']+m['bottom'])/2)/hx,abs(y-(m['left']+m['right'])/2)/hy))
                if best is None or a<best[0]: best=(a,m['ui_map'])
        return best and best[1]
    st=collections.defaultdict(list); en=collections.defaultdict(list); ob=collections.defaultdict(list); pre=collections.defaultdict(list); src=collections.defaultdict(list); mech=collections.defaultdict(set)
    for x in T('quest_start'): st[x['quest']].append(x)
    for x in T('quest_end'): en[x['quest']].append(x)
    for x in T('quest_objective'): ob[x['quest']].append(x)
    for x in T('quest_prereq'):
        if not x.get('breadcrumb'): pre[x['quest']].append((x['mode'],x['pre']))
    for x in T('item_source'): src[x['item']].append(x)
    for x in T('mechanic'): mech[x['quest']].add(x['kind'])
    J=collections.defaultdict(list)
    for x in json.load(open(f'{R}/data/codex/journal-quests.json'))['quests']:
        if not x.get('exclude'): J[x['instance']].append(x['quest'])
    E={x['key']:x for x in json.load(open(f'{R}/data/codex/entrances.json'))['entrances']}
    name=lambda k,i:(npc if k=='npc' else obj if k=='object' else item).get(i) or ''
    ok=lambda q:q in Q and Q[q].get('side')!=1 and not Q[q].get('repeatable') and Q[q].get('type')!=62
    def masks(q):
        c,r=Q[q].get('classes') or 0,Q[q].get('races') or 0
        rs=[n for b,n in RB.items() if r&b]
        return ','.join(n for b,n in CB.items() if c&b),('' if not r or len(rs)==5 else ','.join(rs))
    def spot(k,i):
        s=S.get((k,i))
        if not s: return None
        s=s[:6]; return ('w%d:%s'%(s[0]['map'],zone(s[0]['map'],s[0]['x'],s[0]['y']) or 0),';'.join('%g,%g'%(p['x'],p['y']) for p in s if p['map']==s[0]['map']))
    def goal(kind,q,num,a,ex,pos,txt,x='',person=''):
        c,r=masks(q); assert '\t' not in txt
        return '\t'.join([kind,str(q),str(num),str(a)]+ex+[pos[0] if pos else '',pos[1] if pos else '',c,r,txt,x,'',person])
    def where(rows):   # first giver or ender that stands in the open world
        for x in rows:
            if x['kind']!='item':
                p=spot(x['kind'],x['id'])
                if p: return p,name(x['kind'],x['id'])
        return None,(name(rows[0]['kind'],rows[0]['id']) if rows else '')
    isnpc=lambda rows:'n' if rows and rows[0]['kind']=='npc' else ''
    def accept(q):
        p,who=where(st[q]); anyp=[x for m,x in pre[q] if m=='any']; al=[x for m,x in pre[q] if m=='all']
        anyp=[x for x in anyp if ok(x)] or anyp
        m=mech[q]; auto='x' if any('escort' in k or 'timed' in k or 'timer' in k for k in m) else ''
        if Q[q].get('level'): QL.setdefault(q,Q[q]['level'])
        return goal('A',q,Q[q].get('level') or '',Q[q].get('min_level') or '',[','.join(map(str,anyp)),','.join(map(str,al)),''],p,Q[q]['title']+('|'+who if who else ''),auto,isnpc(st[q])),p
    def turnin(q):
        p,who=where(en[q]); return goal('T',q,'','',['','',''],p,Q[q]['title']+('|'+who if who else ''),'',isnpc(en[q])),p
    def objs(q,at=None):
        out=[]
        for o in sorted(ob[q],key=lambda o:o['n']):
            k,t=o['kind'],o.get('target'); n=' x%d'%o['count'] if (o.get('count') or 1)>1 else ''; p=None
            if k=='kill': txt='Kill '+(npc.get(t) or 'target')+n; p=spot('npc',t)
            elif k=='item':
                ss=sorted(src[t],key=lambda s:-(s.get('chance') or 0))[:3]; fr=next((name(s['kind'],s['id']) for s in ss if name(s['kind'],s['id'])),'')
                txt='Get '+(item.get(t) or 'item')+n+(' (%s)'%fr if fr else '')
                for s in ss: p=p or spot(s['kind'],s['id'])
            elif k=='talk': txt='Talk to '+(npc.get(t) or ''); p=spot('npc',t)
            elif k=='object': txt='Use '+(obj.get(t) or 'object')+n; p=spot('object',t)
            else: txt='Finish '+Q[q]['title']
            out.append(goal('O',q,o['n'],'',['','',''],at or p,txt,'','n' if k=='talk' and p and not at and npc.get(t) else ''))
        return out
    head=lambda title,note='':'\t'.join(['S','','','','',title,note])
    def bygroup(gs,verb,first):
        g=collections.OrderedDict()
        for ln,p in gs: g.setdefault(int(p[0].split(':')[1]) if p else 0,[]).append(ln)
        out=[]
        for z in sorted(g,key=lambda z:(z==first,z)): out+=[head(verb+(': '+ZN[str(z)] if str(z) in ZN else ''))]+g[z]
        return out
    res=[]; report=[]
    for title,area,key in AREAS:
        D=[q for q in Q if ok(q) and (Q[q].get('zone_area')==area or q in J[key]) and (st[q] or en[q])]
        # what the giver has next, when it is only an errand that no other section has
        first=set(); todo=list(D)
        while todo:
            for m,p in pre[todo.pop()]:
                if p not in first: first.add(p); todo.append(p)
        more=[q for q in Q if q not in D and q not in first and q!=8734 and ok(q) and q not in have and (FOLLOW.get(q) in D or any(p in D for m,p in pre[q])) and all(o['kind']=='talk' or q in FOLLOW for o in ob[q]) and st[q] and en[q] and where(st[q])[0] and where(en[q])[0]]
        for q in more:
            if q in FOLLOW: pre[q]=[('all',FOLLOW[q])]
        D+=more
        # leave out what only other sections' classes can take
        D=[q for q in D if not masks(q)[0] or set(masks(q)[0].split(','))]
        e=E[key]; f=FR.get(e['map'])
        at=('%d'%e['map'],'%g,%g'%(e['x'],e['y']))
        level={}
        def wave(q,seen=()):
            if q in level: return level[q]
            ps=[p for m,p in pre[q] if p in D and p not in seen]
            level[q]=1+max([wave(p,seen+(q,)) for p in ps],default=-1); return level[q]
        for q in D: wave(q)
        # what must be done first, outside
        before=[]
        def need(q,seen):
            al=[p for m,p in pre[q] if m=='all' and ok(p)]; an=[p for m,p in pre[q] if m=='any' and ok(p)]
            for p in al+an[:1]:
                if p in D or p in seen: continue
                seen.add(p); need(p,seen); before.append((p,q))
        seen=set()
        for q in D: need(q,seen)
        lines=[]
        for p,q in before:
            a,_=accept(p); t,_=turnin(p); c=Q[q]['title']
            lines+=[head('First: '+Q[p]['title'],'Opens the way to a quest for %s.'%title),a]+(objs(p) if ob[p] else [])+[t]
        for w in range(max(level.values(),default=-1)+1):
            W=sorted((q for q in D if level[q]==w),key=lambda q:(Q[q].get('level') or 0,q))
            out,ins,tin=[],[],[]
            for q in W:
                a,p=accept(q)
                if p: out.append((a,p))
                elif st[q] and st[q][0]['kind']=='item':   # a random drop never holds the step up
                    ins.append('\t'.join(['N','',str(q),'','','','','','',*masks(q),'If it drops, use %s to start %s'%(name('item',st[q][0]['id']) or 'the item',Q[q]['title']),'']))
                else: ins.append(a)
            lines+=bygroup(out,'Pick up',e['map'])
            # inside: everything points at the entrance
            put=lambda ln:ln if ln[0]=='N' else '\t'.join([*ln.split('\t')[:7],*at,*ln.split('\t')[9:]])
            # but whom to talk to may stand outside, in the open world: that comes after the dungeon, before the hand-ins there
            away={(q,o['n']):spot('npc',o.get('target')) for q in W for o in ob[q] if o['kind']=='talk' and spot('npc',o.get('target'))}
            body=[put(x) for x in ins]+[x for q in W for x in objs(q,at) if (q,int(x.split('\t')[2])) not in away]
            for q in W:
                for x in objs(q):
                    if (q,int(x.split('\t')[2])) in away: tin.append((x,away[q,int(x.split('\t')[2])]))
            for q in W:
                t,p=turnin(q)
                if p: tin.append((t,p))
                else: body.append(put(t))
            if body: lines+=[head(title,'The arrow and pin lead to the entrance. Go in with a group: most dungeons need five players.')]+body
            lines+=bygroup(tin,'Hand in',None)
        lv=[Q[q]['level'] for q in D if Q[q].get('level') and q not in more]
        if not D: continue
        ids=sorted(set(D)|{p for p,_ in before})
        res.append('G["dungeon/%s"] = { t = "%s", a = %d, b = %d, cat = "Dungeon", q = ",%s,", s = [==[\n%s]==] }\n'%(key,title,min(lv),max(lv),','.join(map(str,ids)),'\n'.join(lines)))
        report.append((title,min(lv),max(lv),len(D),len(before)))
    for r in report: print('  %-28s quests %d-%d: %d, first: %d'%r)
    return res
