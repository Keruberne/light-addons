# who drops an item, where and how often, in its tooltip
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
for i,n in ((5055,'Intact Raptor Horn'),(6460,"Cobrahn's Grasp"),(1935,"Assassin's Blade"),(5467,'Kodo Meat'),(5500,'Iridescent Pearl'),(2318,'Light Leather')): I.setdefault(i,(n,'',15,0,0,''))
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',)); lua.execute('W.timers={} function UnitClass() return "Druid","DRUID",11 end C_Item.GetItemCount=function() return 1 end LINES={} GameTooltip.AddDoubleLine=function(s,a,b) LINES[#LINES+1]=a.." | "..b end')
load=lua.eval('function(s,n) assert(loadstring(s,n))("Lootlight",NS) end')
def tip(i,data=True):
    lua.execute('LINES={}'); g.GameTooltip.l=g.LK(i); g.GameTooltip.t=''; g.TIP(g.GameTooltip,lua.table_from({'id':i}) if data else None); return list(g.LINES.values())
assert ns.db.source and tip(5075)==[] # the new files are not there before the game is started again
for f in('Drops','Source'): load(open('Lootlight/%s.lua'%f).read(),'@'+f)
for i in (5075,5055,6460,1935,5467,2589,5500,2318): print(I[i][0],tip(i))
t=tip(5075); assert len(t)==2 and t[0]=='Drops: Bristleback Water Seeker, The Barrens | 51%' and t==tip(5075,False)
assert tip(5055)[0]=='Drops: Sunscale Scytheclaw, The Barrens | 28%' and tip(6460)==['Drops: Lord Cobrahn, Wailing Caverns | 20% (Classic)'] and tip(1935)==['Drops: any enemy in Shadowfang Keep | rare'] and 'Mulgore' in tip(5467)[0] and tip(2318)==[] and tip(5500)==[] and tip(6948)==[]
# the one in the player's own zone comes first
r=ns.Source(4306) or ns.Source(2589); far=r[3]; lua.globals().ZONE=far.at; lua.execute('function GetRealZoneText() return ZONE end'); i=2589; ns.Source(i)
f=ns.Source(i)[3]; g.ZONE=f.at; t=tip(i); print(t); assert len(t)==2 and (f.at in t[0])
assert 'Tauren' not in t[0]
n=0
for l in ns.DropText.split('\n'):
    if '\t' in l: n+=1; s=ns.Source(int(l.split('\t')[0])); assert s and all('?' not in x[1] and '\t' not in x[1] for x in s.values()),l
print(n,'items'); assert n>7000
ns.db.tip=False; g.GameTooltip.t=''; assert len(tip(5075))==2 and not g.GameTooltip.t; ns.db.source=False; assert tip(5075)==[]; ns.db.tip=True; assert tip(5075)==[]; ns.db.source=True
load(open('Lootlight/Svenska.lua').read(),'@sv'); g.LightMenu.Speak(True); t=tip(5075)+tip(1935); print(t); assert t[0]=='Tappas av: Bristleback Water Seeker, The Barrens | 51%' and t[2]=='Tappas av: alla fiender i Shadowfang Keep | sällsynt'
import time; a=time.time(); [ns.Source(i) for i in (5075,1935,2589,5467,999999)*100]; print('%.3f ms each'%((time.time()-a)*2))
print('source ok')
