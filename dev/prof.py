"""Professionlight's data from Polestar's profession routes, gathering guides and game data (GPL-3.0)."""
import re,json,math,collections
from frames import rd,LV,ER,w
P='/home/claude/src/polestar/'; OUT='/home/claude/build/Professionlight/Data.lua'
ITEM={r['id']:r['name'] for r in rd('item')}; NPC={r['id']:r for r in rd('npc')}
SPAWN=collections.defaultdict(list)
for r in rd('spawn'):
    if r['kind']=='npc': SPAWN[r['id']].append((r['map'],r['x'],r['y']))
ZONE={'Durotar':1411,'Mulgore':1412,'The Barrens':1413,'Alterac Mountains':1416,'Arathi Highlands':1417,'Badlands':1418,'Blasted Lands':1419,'Tirisfal Glades':1420,'Silverpine Forest':1421,'Western Plaguelands':1422,'Eastern Plaguelands':1423,'Hillsbrad Foothills':1424,'The Hinterlands':1425,'Searing Gorge':1427,'Burning Steppes':1428,'Duskwood':1431,'Loch Modan':1432,'Redridge Mountains':1433,'Stranglethorn Vale':1434,'Swamp of Sorrows':1435,'Westfall':1436,'Wetlands':1437,'Teldrassil':1438,'Darkshore':1439,'Ashenvale':1440,'Thousand Needles':1441,'Stonetalon Mountains':1442,'Desolace':1443,'Feralas':1444,'Dustwallow Marsh':1445,'Tanaris':1446,'Azshara':1447,'Felwood':1448,"Un'Goro Crater":1449,'Moonglade':1450,'Silithus':1451,'Winterspring':1452,'Orgrimmar':1454,'Thunder Bluff':1456,'Undercity':1458,'Zephras Isle':2521,'Riverglades':2548,'Dun Morogh':1426,'Elwynn Forest':1429}
OURS=set()
for f in __import__('glob').glob(P+'tools/lib/professions/routes/*.json'):
    def dig(o):
        if isinstance(o,dict):
            for k,v in o.items():
                if k=='Horde' and isinstance(v,list): OURS.update(x for x in v if isinstance(x,int))
                else: dig(v)
        elif isinstance(o,list):
            for v in o: dig(v)
    dig(json.load(open(f)))
HORDE={'Horde','Orc','Troll','Tauren','Undead','Skyborne'}
clean=lambda s:re.sub(r'\s+',' ',(s or '').replace('|','/').replace('\t',' ')).strip()
NEAR=collections.defaultdict(list) # places of the levelling routes, whose zone is known: continent -> (north, west, map)
for l in open('/home/claude/build/Pathlight/Routes.lua'):
    f=l.split('\t')
    if f[0] in('A','T','O','C') and len(f)>8:
        for i in range(5,9):
            m=re.fullmatch(r'(\d+)(e?)',f[i])
            if m and re.match(r'-?[\d.]+,-?[\d.]+',f[i+1]):
                b=(ER if m[2] else LV).get(int(m[1])) or LV.get(int(m[1]))
                if b:
                    a,bb=map(float,f[i+1].split(';')[0].split(',')[:2]); q=w(b,a,bb); NEAR[q[0]].append((q[1],q[2],int(m[1])))
                break
CITY={1453,1454,1455,1456,1457,1458}
def place(c,x,y):
    """The live map that holds a spot: map, x%, y%. A city first; where zones overlap, the zone of the known places around it."""
    all_=[]
    for m,b in LV.items():
        if b.get('map',b.get('c'))!=c or m in(1414,1415,947,1463,1464): continue
        if b['bottom']<=x<=b['top'] and b['right']<=y<=b['left']:
            all_.append(((b['top']-b['bottom'])*(b['left']-b['right']),m,(y-b['left'])/(b['right']-b['left'])*100,(x-b['top'])/(b['bottom']-b['top'])*100))
    if not all_: return None
    all_.sort(); city=[a for a in all_ if a[1] in CITY]
    if city: return city[0][1:]
    if len(all_)>1:
        have={a[1] for a in all_}; near=sorted((math.dist((x,y),q[:2]),q[2]) for q in NEAR[c] if q[2] in have)[:7]
        near=[q for q in near if q[0]<600]
        if near:
            vote=collections.Counter()
            for d,m in near: vote[m]+=1/(40+d)
            m=vote.most_common(1)[0][0]; return next(a[1:] for a in all_ if a[1]==m)
    return all_[0][1:]
PEOPLE={}; MISS=set()
def person(i):
    i=int(i)
    if i not in PEOPLE and i in NPC and SPAWN[i]:
        c,x,y=SPAWN[i][0]; p=place(c,x,y)
        if p: PEOPLE[i]=(clean(NPC[i]['name']),c,round(x),round(y),*p)
        elif i in OURS: PEOPLE[i]=(clean(NPC[i]['name']),c,round(x),round(y),0,0,0) # inside a dungeon
    return i if i in PEOPLE else None
def people(l): return ','.join(str(i) for i in dict.fromkeys(filter(None,map(person,l or []))))
LINES={'Alchemy':171,'Blacksmithing':164,'Enchanting':333,'Engineering':202,'Herbalism':182,'Leatherworking':165,'Mining':186,'Skinning':393,'Tailoring':197,'Cooking':185,'First Aid':129,'Fishing':356}
CAP={'Apprentice':75,'Journeyman':150,'Expert':225,'Artisan':300}; NEED={'Apprentice':0,'Journeyman':50,'Expert':125,'Artisan':200}
USED={}
def crafts(prof,slug):
    d=json.load(open(P+'tools/lib/professions/routes/%s.json'%slug)); g=open(P+'guides/forever/professions/%s.guide'%slug).read()
    names={}
    for n,what,mats in re.findall(r'^#\s+(?:[\d-]+)?\s*(\d+) (.+?)(?: \([^)]*\))?: (\d+ .+)$',g,re.M): names[(int(n),frozenset(mats.split(', ')))]=what
    craft={}
    for t,s in re.findall(r'^step (?:Craft|Smelt|Cook|Enchant|Make) \d+ ([^\n·]+?)(?: until \d+)?(?: ·[^\n]*)?\n(?:  [^\n]*\n)*?  craft (\d+)',g,re.M): craft.setdefault(int(s),t.strip())
    for t,s in re.findall(r'^step Learn ([^\n·]+?)(?: ·[^\n]*)?\n(?:  [^\n]*\n)*?  learn (\d+)',g,re.M): craft[int(s)]=t.strip()
    src=d.get('materials',{}); ven=d.get('vendors',{}); rec=d.get('recipes',{}); lines=[]
    def mats(m):
        for i in m:
            v=(ven.get(i) or {}).get('Horde',[]); k=src.get(i,['auction'])[0]; USED.setdefault(int(i),(k,people(v)) )
            if v and not USED[int(i)][1]: USED[int(i)]=(k,people(v))
        return ','.join('%s:%d'%(i,n) for i,n in m.items())
    learn=dict((int(s),[int(x) for x in n.split(',')]) for s,n in re.findall(r'^  learn (\d+) npc ([\d,]+)',g,re.M))
    def taught(spell,name):
        t=[x for x in learn.get(spell,[]) if x in OURS]
        if t: return people(t)
        for i,v in rec.items():
            if re.sub(r'^[^:]*: ','',ITEM.get(int(i),''))==name: return 'p'+people(v.get('Horde',[]))
        return ''
    def row(r,race='',way='',k='C'):
        spell=r.get('recipe') or r.get('make'); key=(r['count'],frozenset('%d %s'%(n,ITEM.get(int(i),'?')) for i,n in r['mats'].items()))
        name=names.get(key) or craft.get(spell)
        if not name: print('  no name',prof,spell,key); name='recipe %d'%spell
        lines.append('\t'.join([k,str(r.get('from','')),str(r.get('to','')),str(spell),clean(name),str(r['count']),mats(r['mats']),taught(spell,name),clean(r.get('note','')),race,way]))
    def walk(rows,race='',way=''):
        for r in rows:
            if 'fork' in r:
                if r['fork']=='way':
                    for x in r['ways']: walk(x['route'],race,x['way'])
                else:
                    plain=[x for x in r['ways'] if not x.get('plans')] or r['ways'][-1:]
                    walk(plain[-1]['route'],race,way)
            elif r.get('disenchant'): lines.append('\t'.join(['D',str(r['from']),str(r['to'])]))
            else:
                o=r.get('only',''); ok=not o or HORDE&set(o.split(','))
                if ok: row(r,'' if not o or 'Horde' in o.split(',') else ','.join(sorted(HORDE&set(o.split(',')))).replace('Undead','Scourge,Undead'),way,'M' if 'make' in r else 'C')
    for s in d['sections']:
        by=s.get('by',{}); need=s['from'] if by else NEED[s['rank']]
        if prof in('Cooking','First Aid') and s['rank']=='Expert': need=125
        if by.get('book'): how,who='b',people(by['vendors']['Horde'])
        elif by.get('quest'): how,who='q',people(s['teachers'].get('Horde',[]))
        else: how,who='t',people(s['teachers'].get('Horde',[]))
        lines.append('\t'.join(['R',s['rank'],str(need),str(CAP[s['rank']]),str(s.get('level',1)),how,who,ITEM.get(by.get('book'),'') or ('' if not by.get('quest') else str(by['quest']['Horde']))]))
        walk(s['route'])
    return lines
def toLive(m,x,y,live):
    if live or m not in ER or m not in LV: return m,x,y
    c,wx,wy=w(ER[m],x,y); b=LV[m]
    return m,(wy-b['left'])/(b['right']-b['left'])*100,(wx-b['top'])/(b['bottom']-b['top'])*100
def area(l):
    m=re.match(r'  area (.+?) "([^"]*)"(?: near)? lvl (\d+)(.*?) at (.+)$',l)
    if not m: return None
    zone,sub,lv,mid,pts=m.groups(); o=re.search(r' only ([\w,]+)',mid); o=set(o[1].split(',')) if o else set()
    if o and not o&HORDE: return None
    race='' if not o or 'Horde' in o else ','.join(sorted(o&HORDE)).replace('Undead','Scourge,Undead')
    if zone not in ZONE or ZONE[zone] not in LV: MISS.add(zone); return None
    pts=[tuple(map(float,p.split(','))) for p in re.findall(r'[\d.]+,[\d.]+',pts)]
    cx,cy=sum(p[0] for p in pts)/len(pts),sum(p[1] for p in pts)/len(pts); p=min(pts,key=lambda p:math.dist(p,(cx,cy)))
    map_,x,y=toLive(ZONE[zone],*p,' live' in mid); wx=w(LV[map_],x,y)
    gain=re.search(r'(?:gain|yield) ([\d.]+)',mid); lap=re.search(r' lap (\d+)',mid); lv2=re.search(r'levels (\d+)-(\d+)',mid); sk=re.search(r' skill (\d+)',mid)
    rate=float(gain[1])/max(100,int(lap[1]))*1000 if gain and lap else 1
    return (int(lv2[1]) if lv2 else int(lv),int(lv2[2]) if lv2 else int(lv),rate,'%d;%.1f;%.1f;%d;%s;%s;%g;%s;%s;%d;%d;%d'%(map_,x,y,int(lv),lv2[1] if lv2 else lv,lv2[2] if lv2 else lv,round(rate,1),clean(sub).replace(';',','),race,*map(round,wx),))
def gathers(prof,slug):
    g=open(P+'guides/forever/professions/%s.guide'%slug).read(); lines=[]; wait=None; smelts={}
    try:
        for s in json.load(open(P+'tools/lib/professions/routes/%s.json'%slug))['sections']:
            for r in s.get('steps',[]):
                if 'smelt' in r: smelts[r['smelt']]=r['to']
    except Exception as e: print(e)
    for blk in re.split(r'\n(?=step )',g)[1:]:
        t=clean(blk.split('\n')[0][5:].split(' · ')[0]); tip=clean(re.search(r'^  tip (.*)$',blk,re.M)[1]) if re.search(r'^  tip ',blk,re.M) else ''
        A=sorted(filter(None,map(area,re.findall(r'^  area .*$',blk,re.M))),key=lambda a:-a[2]); keep=[]
        for a in A: # the best few of every level
            if sum(1 for k in keep if abs(k[1]-a[1])<=3)<4: keep.append(a)
        areas='|'.join(a[3] for a in keep)
        tr=re.search(r'^  train .*?(Apprentice|Journeyman|Expert|Artisan)( "Read ([^"]*)")?',blk,re.M); sk=re.search(r'^  skill .*? (\d+)$',blk,re.M); cr=re.search(r'^  craft (\d+)',blk,re.M); buy=re.search(r'^  buy (\d+) x(\d+)',blk,re.M); lv=re.search(r'^  level (\d+)',blk,re.M)
        if tr:
            r=tr[1]; L=[i for i,n in NPC.items() if re.search(prof+' Trainer|'+{'Mining':'Miner','Skinning':'Skinner','Herbalism':'Herbalist','Fishing':'Fishing Trainer'}[prof],n.get('subname') or '') and n.get('faction_template') in(29,68,104,126,83,85,105,35,120,474,994,1494) ]
            lines.append('\t'.join(['R',r,str(NEED[r] if r!='Artisan' or prof!='Fishing' else 225),str(CAP[r]),lv[1] if lv else '1','b' if tr[2] else 't',people(L),clean(tr[3])]))
        elif cr and int(cr[1]) in smelts:
            head=(wait[0]+', then smelt it at a forge') if wait else t+' at a forge'
            lines.append('\t'.join(['G',str(smelts[int(cr[1])]),head,tip,wait[2] if wait else ''])); wait=None
        elif sk: lines.append('\t'.join(['G',sk[1],re.sub(r' until \d+$','',t),tip,areas]))
        elif re.search(r'^  collect',blk,re.M): wait=(t,tip,areas)
        elif buy and 'tool' in blk: lines.append('\t'.join(['T',buy[1],ITEM.get(int(buy[1]),t)])) 
    return lines
if __name__=='__main__':
    out=['-- Written by source/prof.py from the profession guides and game data of Polestar, Copyright (C) the Polestar authors, GPL-3.0.','local _, ns = ...','ns.Data = {}','ns.Name = {}']
    for prof,line in LINES.items():
        slug=prof.lower().replace(' ','-'); L=(gathers if prof in('Mining','Herbalism','Skinning','Fishing') else crafts)(prof,slug)
        print('%-15s %3d lines, ranks %s'%(prof,len(L),[x.split('\t')[2] for x in L if x[0]=='R']),[x.split('\t')[6].count(',')+1 if x.split('\t')[6] else 0 for x in L if x[0]=='R'])
        out.append('ns.Name[%d] = "%s"'%(line,prof)); out.append('ns.Data[%d] = [==[\n%s\n]==]'%(line,'\n'.join(L)))
    # Camping: what each profession can put at a campfire. Facts from Polestar's camping guide, warcrafttavern.com and wow-professions.com.
    BY=collections.defaultdict(list)
    for i,n in ITEM.items(): BY[n].append(i)
    SRC={'Simple Wood':'v','Empty Vial':'v','Leaded Vial':'v','Crystal Vial':'v','Fine Thread':'v','Coarse Thread':'v','Rune Thread':'v','Refreshing Spring Water':'v','Soothing Spices':'v','Simple Flour':'v','Star Wood':'c','Thick Logs':'c'}
    GATHER={'Peacebloom','Silverleaf','Kingsblood','Swiftthistle','Dreamfoil','Purple Lotus',"Arthas' Tears",'Mountain Silversage','Rough Stone','Heavy Stone','Dense Stone','Iron Ore','Light Leather','Medium Leather','Heavy Leather','Rugged Leather','Raw Brilliant Smallfish','Raw Mithril Head Trout'}
    DROP={'Linen Cloth','Runecloth','Slimy Murloc Scale','Mystery Meat','Heavy Kodo Meat','Golem Heart',"Lich's Index Finger",'Essence of Anarchy','Undeath Engine','Bottled Screams',"Maker's Spark"}
    CAMP="""0|1|Basic Campfire Kit|1229737|Simple Wood 1|3|
171|20|Mana Well|1230564|Peacebloom 1, Empty Vial 1|mana comes back faster|
171|140|Fermenter||Leaded Vial 1, Kingsblood 1, Swiftthistle 1|a workplace for some Alchemy recipes|Rath'mael, Ruins of Lordaeron
171|300|Alchemy Laboratory||Lich's Index Finger 1, Crystal Vial 1, Dreamfoil 2|a workplace for some Alchemy recipes|Ras Frostwhisper, Scholomance
164|20|Sharpening Wheel|1230171|Rough Stone 1, Copper Bar 1|more Strength|
164|140|Anvil||Bronze Bar 5, Coarse Grinding Stone 2, Medium Leather 2|an anvil at your camp|Gilnid, The Deadmines
164|300|Master Forge||Golem Heart 1, Thorium Bar 5, Rugged Leather 2|a workplace for some Blacksmithing recipes|Golem Lord Argelmach, Blackrock Depths
333|20|Enchanted Lute|1230643|Simple Wood 1, Strange Dust 1|more armor and all stats|
333|140|Arcane Salvager||Vision Dust 2, Lesser Nether Essence 1|better disenchanting|Shade of the Archmage, City of Dalaran
333|300|Arcane Forge||Maker's Spark 1, Large Brilliant Shard 2, Greater Eternal Essence 4|a workplace for some Enchanting recipes|Nanaya, Shaper's Terrace
202|20|Reagent Bot|1230656|Handful of Copper Bolts 1, Copper Tube 1|a small shop at your camp|
202|140|Repair Bot||Whirring Bronze Gizmo 2, Bronze Tube 1, Heavy Leather 1|sell and repair at your camp|Sneed, The Deadmines
202|300|Anarchist's Workbench||Essence of Anarchy 1, Thorium Widget 2|a workplace for some Engineering recipes|Ezra Grimm, Stratholme
165|20|Camp Tent|1229432|Light Leather 5|rested experience, up to 5% of a level|
165|140|Tanning Rack||Medium Leather 5, Fine Thread 3, Simple Wood 2|a workplace for some Leatherworking recipes|Razorclaw the Butcher, Shadowfang Keep
165|300|Sewing Machine||Undeath Engine 1, Rugged Leather 5, Rune Thread 1|a workplace for some Leatherworking recipes|Vectus, Scholomance
197|20|Faction Banner|1229504|Bolt of Linen Cloth 1, Coarse Thread 1|more Spirit|
197|140|Spinning Wheel||Simple Wood 2, Bolt of Silk Cloth 5, Fine Thread 3|a workplace for some Tailoring recipes|Unstable Sentinel, City of Dalaran
197|300|Loom||Bottled Screams 1, Bolt of Runecloth 4, Simple Wood 4|a workplace for some Tailoring recipes|Baroness Anastari, Stratholme
182|20|Incense Candle|1229705|Peacebloom 1, Silverleaf 1|more Intellect|
182|140|Greenhouse||Simple Wood 2, Arthas' Tears 1, Purple Lotus 1|grows herbs from seeds|Shadetooth, Excavation Site: Wetlands
182|300|Seed Hybridizer||Crystal Vial 1, Runecloth 2, Mountain Silversage 4|more and rarer seeds|Tendris Warpwood, Dire Maul
186|20|Lodestone|1230161|Rough Stone 1, Copper Bar 1|more Attack Power|
186|140|Rock Garden||Heavy Stone 2, Iron Ore 1, Silver Bar 1|a vein to mine at your camp|Relic Guardian, Excavation Site: Wetlands
186|300|Molten Foundry||Thorium Bar 5, Dense Stone 2, Truesilver Bar 1|a workplace for some smelting|Ambassador Flamelash, Blackrock Depths
393|20|Camp Chair|1229517|Light Leather 3, Simple Wood 2|more critical strikes|
393|140|Field Guide||Medium Leather 3, Slimy Murloc Scale 2, Fine Thread 1|shows beasts on the minimap|Lady Anacondra, Wailing Caverns
393|300|Trapper's Workbench||Simple Wood 2, Heavy Leather 4, Iron Bar 1|a workbench with a trap|The Beast, Upper Blackrock Spire, or Houndmaster Loksey, Scarlet Monastery
185|140|Cookie's Feast||Mystery Meat 2, Heavy Kodo Meat 1, Soothing Spices 1|food with Stamina for the camp|Cookie, The Deadmines
185|300|Iron Oven||Simple Flour 10, Refreshing Spring Water 5, Soothing Spices 4|a workplace for some Cooking recipes|Quartermaster Zigris, Lower Blackrock Spire
129|20|First Aid Kit|1230117|Linen Bandage 3, Refreshing Spring Water 1|more Stamina|
129|140|Toxin Study||Anti-Venom 1, Mageweave Bandage 2, Simple Wood 2|healing potions and anti-venom|Commander Springvale, Shadowfang Keep
129|300|Plague Doctor's Laboratory||Simple Wood 2, Strong Anti-Venom 2, Heavy Runecloth Bandage 5|healing potions and poultices|Doctor Theolen Krastinov, Scholomance
356|20|Fish Bowl|1229745|Raw Brilliant Smallfish 1, Empty Vial 1|more of every stat|
356|140|Fishing Rack||Simple Wood 2, Crystal Vial 1, Raw Mithril Head Trout 2|lures and uncommon fish|Gelihast, Blackfathom Deeps
356|300|Fishing Hut||Simple Wood 5, Bolt of Runecloth 2, Seasonal Fish Steaks 1|lures and rare fish|Jammal'an the Prophet, Sunken Temple
0|90|Journeyman Campfire Kit||Star Wood 1|5|Lord Serpentis, Wailing Caverns
0|220|Expert Campfire Kit||Thick Logs 1|10|Slavecrusher Grox, Krol'dok Stronghold"""
    known_={'Peacebloom':2447}; camp=[]
    for l in CAMP.split('\n'):
        line,sk,name,spell,m,what,boss=l.split('|'); ms=[]
        for x in m.split(', '):
            n,k=x.rsplit(' ',1); c=sorted(BY.get(n,[]))
            if not c: print('  no item',n); continue
            i=next((i for i in c if i in USED),c[0]); ms.append('%d:%s'%(i,k))
            if i not in USED: USED[i]=({'v':'vendor','c':'camp'}.get(SRC.get(n)) or ('gather' if n in GATHER else 'drop' if n in DROP else 'auction'),'')
        BP=next(iter(BY.get('Blueprint: '+name) or BY.get('Blueprint: '+name.replace(' Kit','')) or []),0) if boss else 0
        if boss and not BP: print('  no blueprint item',name)
        if not BY.get(name): print('  no camp item',name)
        camp.append('\t'.join([line,sk,name,spell,','.join(ms),what,boss,','.join(map(str,sorted(BY.get(name,[])))),str(BP)]))
    out.append('-- Camping: profession (0: the fire itself), skill, name, recipe, materials, what it does, whose blueprint, item ids, blueprint.\nns.CampText = [==[\n'+'\n'.join(camp)+'\n]==]')
    # Everybody who was seen selling it to players in Forever and trades with the Horde, not only the few of the routes.
    sold=json.load(open(P+'data/codex/recorded.json'))['vendors']; trades={29,68,104,126,120,69,855,474,1494,1215,994}; more=0
    for i,(k,l) in list(USED.items()):
        if k!='vendor': continue
        L=[int(x) for x in l.split(',') if x]; n=len(L)
        for v,x in sorted(sold.items(),key=lambda a:int(a[0])):
            v=int(v)
            if x.get(str(i),{}).get('trusted') and v in NPC and NPC[v].get('faction_template') in trades and SPAWN[v] and SPAWN[v][0][0] in(0,1) and v not in L: L.append(v)
        USED[i]=(k,people(L)); more+=len(USED[i][1].split(','))-n
    print('more sellers',more)
    out.append('-- Materials: id, name, where from (v shop, g gathered, d dropped, e disenchanted, a Auction House), sellers.\nns.Items = [==[\n'+'\n'.join('%d\t%s\t%s\t%s'%(i,ITEM.get(i,'?'),{'vendor':'v','gather':'g','drop':'d','disenchant':'e','camp':'c'}.get(k,'f' if ITEM.get(i,'').startswith('Raw ') and k=='auction' else 'a'),v) for i,(k,v) in sorted(USED.items()))+'\n]==]')
    # Quests of the trainers themselves, Horde, any class: profession and the quests in order.
    QUESTS={165:[96875,97558,2822,2854,2855,2856,2857,2858,2859,2860,5145,5146,5148],164:[96874,2761,2762,2763,2764,2765],333:[96873],171:[95314,97242,97275,96988],
        202:[2842,2843,3633,3637,3638,3639,3642,3643],129:[97539,92519,6623,6622],185:[93317,6611],356:[6608]}
    GIVES={96875:'recipe: Light Leather Reagent Bag (6 slots)', # seen by a player; the others from the game data and Wowhead
        97558:'choose: leather Howlhide Vest (+2 Agility), cloth Patchwing Pants (+2 Intellect) or mail Finscale Soles (+1 Strength)',
        2822:"choose: Jangdor's Handcrafted Gloves or Boots",2854:'opens the Wild Leather patterns',2855:'recipe: Wild Leather Shoulders',2856:'recipe: Wild Leather Vest',2857:'recipe: Wild Leather Helmet',
        2858:'recipe: Wild Leather Boots',2859:'recipe: Wild Leather Leggings',2860:'recipe: Wild Leather Cloak',5145:'makes you a Dragonscale Leatherworker',5146:'makes you an Elemental Leatherworker',5148:'makes you a Tribal Leatherworker',
        96874:'recipe: Rough Copper Chain Boots',2761:'recipe: Ornate Mithril Pants',2762:'recipe: Ornate Mithril Gloves',2763:'recipe: Ornate Mithril Shoulder',2764:'leads to the next one',2765:'Signet of Expertise',
        96873:'Orgrimmar reputation; more is not known',95314:'Undercity reputation; more is not known',97242:"leads to a potion: Whuut's the Rush",97275:'choose: Lesser Mana Potion or Healing Potion',96988:'choose: Unstable Power Core (main-hand, +4 Stamina) or Construct Cloak (+5 Strength, +5 Spirit)',
        2842:'leads to the Goblin Transponder',2843:'Goblin Transponder: takes you to Gnomeregan',3633:'the way to Goblin Engineering',3637:'the way to Gnome Engineering',3638:'the way to Goblin Engineering',3639:'Goblin Engineer Membership Card',3642:'the way to Gnome Engineering',3643:'Gnome Engineer Membership Card',
        97539:'40 silver, and leads to Ward Restocking',92519:'choose: Strong Anti-Venom or Leather Tourniquet',6623:'leads to Triage, for Artisan First Aid',6622:'Artisan First Aid',93317:'recipe: Pincer Bites, and 5 of them',6611:'leads to Artisan Cooking',6608:'leads to Artisan Fishing'}
    QR={r['id']:r for r in rd('quest')}; QS={}; QP=collections.defaultdict(list)
    for r in rd('quest_start'):
        if r['kind']=='npc': QS.setdefault(r['quest'],r['id'])
    for r in rd('quest_prereq'):
        if not r.get('breadcrumb'): QP[r['quest']].append(r['pre'])
    ql=[]
    for line,qs in QUESTS.items():
        for q in qs:
            v=QR[q]; who=person(QS[q]); assert not v.get('classes') and v.get('side')!=1,q
            if not who: print('  no giver',q,v['title']); continue
            ql.append('\t'.join(map(str,[line,q,clean(v['title']),v.get('level') or 0,v.get('min_level') or 0,','.join(map(str,QP[q])),who,GIVES.get(q,'')])))
    out.append('-- Quests of the profession trainers: profession, quest, title, level, from level, one of these first, giver, reward.\nns.QuestText = [==[\n'+'\n'.join(ql)+'\n]==]')
    out.append('-- People: id, name, continent, north, west, map, x, y.\nns.People = [==[\n'+'\n'.join('%d\t%s\t%d\t%d\t%d\t%d\t%.1f\t%.1f'%(i,*v) for i,v in sorted(PEOPLE.items()))+'\n]==]')
    print('zones without a map:',MISS)
    s='\n'.join(out)+'\n'; open(OUT,'w').write(s); print(len(s),'bytes',len(PEOPLE),'people',len(USED),'materials')
    import made; made.add(OUT,place)
