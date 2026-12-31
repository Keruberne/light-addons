"""Where the animals and enemies of the routes' hunts really live, and their names: ns.HuntText at the end of Routes.lua."""
import re,math,collections
def dropper(text,NAMED):
    """New quests of Forever: who drops the item is only in the route's own words. -> name, npc ids, whether many are wanted."""
    m=re.match(r'Get .*?( x\d+)? \(([^()]+)\)$',text)
    ids=m and NAMED.get(m.group(2))
    return ids and (m.group(2),ids,bool(m.group(1))) or None
def named():
    from frames import rd
    N=collections.defaultdict(list)
    for r in rd('npc'):
        if r.get('name'): N[r['name']].append(r['id'])
    return N
def hunts(out):
    from frames import rd,SP,ER,LV,w
    OB=collections.defaultdict(list)
    for r in rd('quest_objective'): OB[(r['quest'],r['n'])].append(r)
    SRC=collections.defaultdict(list)
    for r in rd('item_source'):
        if r['kind']=='npc': SRC[r['item']].append((r['id'],r.get('chance',0)))
    NPC={r['id']:r for r in rd('npc')}; NAMED=named()
    got={}; odds={}
    import json
    REC={int(n):{int(i):x['chance'] for i,x in v['items'].items() if x.get('trusted') and x.get('chance') and x.get('voters',0)>=5} for n,v in json.load(open('/home/claude/src/polestar/data/codex/recorded.json'))['drops'].items()} # counted by players in Forever
    for l in out.split('\n'):
        # C: something the quest uses up, that enemies drop (its key has the item in place of the objective)
        if l[:2] not in('O\t','C\t'): continue
        f=l.split('\t')
        drop=int(f[13]) if f[0]=='C' and len(f)>14 and f[13].isdigit() and '|' not in f[11] else 0
        if f[0]=='C' and not drop: continue
        if len(f)<15 or not f[1] or not (f[2] or drop) or not re.match(r'\d+e?$',f[7]): continue
        key=(int(f[1]),10**7+drop if drop else int(f[2]),int(f[7].rstrip('e')))
        if key in got: continue
        b=(ER if f[7][-1]=='e' else LV).get(key[2])
        if not b: continue
        c=w(b,50,50)[0]; ids={}
        for o in [{'kind':'item','target':drop}] if drop else OB[key[:2]]:
            if o['kind'] in('npc','kill'): ids[o['target']]=100
            elif o['kind']=='item' and SRC[o['target']]:
                top=max(x for _,x in SRC[o['target']])
                for i,x in SRC[o['target']]:
                    if x>=max(top*.4,5): ids[i]=x
        told=None if ids or drop else dropper(f[11],NAMED)
        if told: ids={i:100 for i in told[1]}
        pts=[]; many=collections.Counter()
        for i in ids:
            for q in SP[('npc',i)]:
                if q[0]==c and b['bottom']<=q[1]<=b['top'] and b['right']<=q[2]<=b['left']:
                    pts.append((round(q[1]),round(q[2]))); many[NPC.get(i,{}).get('name') or '']+=1
        many.pop('',None)
        if told and told[2] and len(pts)<5: # hardly known where they live: the route's own places too
            for a in f[8].split(';'): q=w(b,*map(float,a.split(','))); pts.append((round(q[1]),round(q[2])))
            many[told[0]]+=1
        if not pts or not many: continue
        item=drop or next((o['target'] for o in OB[key[:2]] if o['kind']=='item'),0)
        seen=[(REC.get(i,{}).get(item),many[NPC.get(i,{}).get('name') or ''],NPC.get(i,{}).get('name')) for i in ids]
        seen=[x for x in seen if x[0] and x[1]]
        if item and seen: # by how many of each live there, and who gives it best
            odds[key]=(round(sum(p*n for p,n,_ in seen)/sum(n for _,n,_ in seen)),max(seen)[0],max(seen)[2] if len(ids)>1 else '')
            for p,n,who in seen: many[who]+=p*1000 # the best one first on the target button
        keep=[] # thin: nobody further than `gap` from one that is kept
        for gap in (20,40,60,80,110,150,220,300):
            keep=[]
            for p in sorted(set(pts)):
                if all(math.dist(p,q)>gap for q in keep): keep.append(p)
            if len(keep)<=26: break
        names=[n for n,_ in many.most_common(3) if not re.search(r'[/;\[\],|]',n)]
        # "!": few of them in a wide land
        rare=len(pts)<=40 and max(math.dist(p,q) for p in pts for q in pts)>=1500 if len(pts)<=40 and len(pts)>=5 else False
        got[key]='%d:%s:%d\t%s\t%s'%(key[0],'c%d'%drop if drop else key[1],key[2],';'.join(names),';'.join('%d,%d'%p for p in keep)+(';!' if rare else ''))
    print('rare:',sorted({v.split('\t')[1] for v in got.values() if v.endswith('!')}))
    print('hunts with places',len(got),sum(map(len,got.values())),'bytes')
    # Shops the Horde may use, one for every few steps; "r": sells armor or weapons (bows and guns too), so repairs.
    HORDE={29,68,104,126,120,69,855,474,1494,1215,994}; SELLS=re.compile(r'Merchant|Vendor|Supplies|Goods|Supplier|Innkeeper|Armorer|Weaponsmith|Bowyer|Clothier|Gunsmith|Butcher|Baker|Bartender|Barkeep|Drink|Food|Fruit|Meat|Bread|Reagents|Blacksmithing Supplier')
    # Who sold something to players in Forever, whatever the title says.
    SOLD={int(i) for i,x in json.load(open('/home/claude/src/polestar/data/codex/recorded.json'))['vendors'].items() if any(y.get('trusted') for y in x.values())}
    shops=[]; WALK={'Lizzarik','Zixil','Kzixx','Antonio Perelli'} # on the road all day, never where the data has them
    for r in rd('spawn'):
        v=NPC.get(r['id']) if r['kind']=='npc' and r['map'] in(0,1) else None
        if v and v.get('faction_template') in HORDE and (SELLS.search(v.get('subname') or '') and not re.search('Trainer',v.get('subname') or '') or r['id'] in SOLD) and v['name'] not in WALK and '"' not in v['name'] and ';' not in v['name']:
            shops.append((not re.search(r'Armor|Weapon|Bowyer|Gunsmith',v.get('subname') or ''),r['map'],round(r['x']),round(r['y']),v['name']))
    kept=[]
    for s in sorted(shops):
        if not any(k[1]==s[1] and math.dist(k[2:4],s[2:4])<35 for k in kept): kept.append(s)
    shop='\n-- Shops of the Horde: continent, north, west, name, r (repairs).\nns.ShopText = "'+''.join('%d,%d,%d,%s,%s;'%(k[1],k[2],k[3],k[4],'' if k[0] else 'r') for k in kept)+'"\n'
    print('shops',len(kept),len(shop),'bytes')
    # What each quest gives, items only.
    give=collections.defaultdict(list)
    for r in rd('quest_reward'):
        if r['kind'] in('choice','item') and r['id'] not in give[r['quest']]: give[r['quest']].append(r['id'])
    gain='\n-- Items a quest gives or lets one choose from: quest:item,item\nns.GainText = "'+''.join(';%d:%s'%(q,','.join(map(str,v))) for q,v in sorted(give.items()) if v)+';"\n'
    # What each quest opens, left out where only one class may take it.
    nxt=collections.defaultdict(set); free=set(); cls=''
    for l in out.split('\n'):
        f=l.split('\t')
        if f[0]=='S': cls=f[3]
        if f[0]=='A':
            if not (f[9] or cls): free.add(int(f[1]))
            for p in re.findall(r'\d+',f[4]+','+f[5]): nxt[int(p)].add(int(f[1]))
    gain+='-- Quests a quest opens: quest:quest,quest\nns.NextText = "'+''.join(';%d:%s'%(k,','.join(str(x) for x in sorted(v&free))) for k,v in sorted(nxt.items()) if v&free)+';"\n'
    print('rewards and chains',len(gain),'bytes')
    # The passes between zones: map, north, west on one side; the same on the other; 1 = one way.
    t=open('/home/claude/src/polestar/addon/Polestar/Nav/TravelData.lua').read(); t=t[t.index('crossings = {'):]; t=t[:t.index('open = {')]
    ps=[m.groups()+('1' if 'oneWay' in l else '0',) for l in t.split('\n') for m in [re.search(r'a = \{ map = (\d+), c = (\d+), wx = ([-\d.]+), wy = ([-\d.]+).*?b = \{ map = (\d+), c = \d+, wx = ([-\d.]+), wy = ([-\d.]+)',l)] if m]
    ps=[p for p in ps if {p[0],p[4]}!={'1416','1421'}] # a swim over Lordamere Lake into the hills of Alterac
    # Dun Algaz: from the door in the Wetlands to where the last tunnel ends in Loch Modan.
    ps=[(('1437',p[1],'-4085.6','-2618.6','1432','-4677','-2699',p[7]) if (p[0],p[4])==('1437','1432') else (('1432',p[1],'-4677','-2699','1437','-4085.6','-2618.6',p[7]) if (p[0],p[4])==('1432','1437') else p)) for p in ps]
    shop+='\n-- Passes between zones: continent, map, north, west, map, north, west, one way.\nns.PassText = "'+''.join('%s,%s,%s,%s,%s,%s,%s,%s;'%(p[1],p[0],p[2],p[3],p[4],p[5],p[6],p[7]) for p in ps)+'"\n'
    print('passes',len(ps))
    print('drop rates',len(odds))
    gain+='\n-- How often enemies drop what is wanted, as players counted it in Forever: quest:objective:map=percent,best percent,who.\nns.OddsText = "'+''.join(';%d:%s:%d=%d,%d,%s'%(k[0],'c%d'%(k[1]-10**7) if k[1]>10**7 else k[1],k[2],v[0],round(v[1]),(v[2] or '').replace('"','').replace(';','').replace(',','')) for k,v in sorted(odds.items()))+';"\n'
    return shop+gain+'\n-- Where the animals and enemies of the hunts live (quest:objective:map, names, world yards).\nns.HuntText = [==[\n'+'\n'.join(got[k] for k in sorted(got))+'\n]==]\n'
