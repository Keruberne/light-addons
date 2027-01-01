src=open('prof_test.py').read().split("print('a druid, 16')")[0]
exec(src)
MOCK+='''
POST={} TooltipDataProcessor={AddTooltipPostCall=function(k,f) POST[k]=POST[k] or {} table.insert(POST[k],f) end} Enum=Enum or {} Enum.TooltipDataType={Item=0,Unit=2}
GameTooltip={AddLine=function(s,t) LINES[#LINES+1]=t end} MO={} function UnitExists() return true end function UnitCreatureType() return MO[1] end function UnitCreatureFamily() return MO[3] end function UnitPlayerControlled() return MO[4] or false end
local ul=UnitLevel function UnitLevel(u) if u=="mouseover" then return MO[2] end return ul(u) end
function HOVER(...) MO={...} LINES={} for _,f in ipairs(POST[2] or {}) do f(GameTooltip,{}) end return table.concat(LINES," / ") end
function ITEM(id) LINES={} for _,f in ipairs(POST[0] or {}) do f(GameTooltip,{id=id}) end return table.concat(LINES," / ") end'''
mk(lvl=20,sk={165:(71,150),393:(144,150)},at=(1,-430,-2600)); g.BAG[7005]=1; g.BAG[4231]=6; g.BAG[4289]=3; g.BAG[2318]=54; g.BAG[2320]=18; ns.Refresh()
h=lambda *a: strip(g.HOVER(*a))
for n,a in (('Zhevra 14',('Beast',14,None)),('Prairie wolf 5',('Beast',5,'Wolf')),('Kodo 22',('Beast',22,None)),('Raptor 32',('Beast',32,'Raptor')),('Spider 18',('Beast',18,'Spider')),('Quilboar',('Humanoid',18,None)),('Pet',('Beast',20,'Cat',True))): print('%-15s %s'%(n,h(*a)))
assert h('Beast',14,None)=='Skinning: about 9 Light Leather in 10 skins. Rarely Light Hide / You need 3 Light Hide for Embossed Leather Pants (Leatherworking to 80)' and 'Needs Skinning 160, you have 144' in h('Beast',32,'Raptor') and not h('Beast',18,'Spider') and not h('Humanoid',18,None) and not h('Beast',20,'Cat',True)
assert '6 Light Leather, 5 Medium Leather in 10 skins. Rarely Medium Hide or Light Hide' in h('Beast',22,None) and '7 Light Leather, 2 Medium Leather' in h('Beast',20,None) and 'Rugged' in h('Beast',62,None) and 'Scraps' in h('Beast',5,'Wolf')
print(strip(g.ITEM(783))); assert 'level 11 to 25, best 11 to 20' in strip(g.ITEM(783)) and not g.ITEM(4289)
b=next(f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"sale")~=nil end')(f) and f.name=='Skinning'); print(list(b.more.values())); assert any('Medium Hide: from 16' in x for x in b.more.values())
# a hydra is no beast for the game: by its number, or when the body says Skinnable
lua.execute('function UnitGUID() return GID end function BODY(t,...) MO={...} LINES={} for _,f in ipairs(POST[2]) do f(GameTooltip,{lines={{leftText="X"},{leftText="Corpse"},{leftText=t}}}) end return table.concat(LINES," / ") end')
assert not h('Not specified',22,None); g.GID='Creature-0-1-1-1-12940-00001'; assert 'Medium Leather' in h('Not specified',22,None); g.GID='Creature-0-1-1-1-2940-00001'; assert not h('Not specified',22,None)
assert 'Medium Leather' in strip(g.BODY('Skinnable','Not specified',22,None)) and not g.BODY('Other','Humanoid',22,None); g.GID=None
ns.db.skins=False; assert not h('Beast',14,None)
mk(lvl=20,sk={165:(71,150)}); assert not h('Beast',14,None) # no skinner
# ore and herbs, a miner and herbalist; gear for an enchanter
mk(lvl=20,sk={186:(60,75),182:(130,150),333:(80,150)}); lua.execute('''Enum.TooltipDataType.Object=9 for _,e in ipairs({}) do end''')
MOCK2=MOCK.replace('Item=0,Unit=2','Item=0,Unit=2,Object=9'); MOCK=MOCK2
mk(lvl=20,sk={186:(60,75),182:(130,150),333:(80,150)}); lua.execute('''function NODE(n) LINES={} for _,f in ipairs(POST[9] or {}) do f(GameTooltip,{lines={{leftText=n}}}) end return table.concat(LINES," / ") end
GEAR={} C_Item=C_Item or {} C_Item.GetItemInfo=function(l) local e=GEAR[l] if e then return "x",l,e[1],e[2] end end C_Item.GetItemInfoInstant=function(l) return 1,"","","",0,GEAR[l] and GEAR[l][3] or 0,0 end
GameTooltip.GetItem=function() return "x",SHOWN end TooltipUtil=nil function WEAR(q,lv,c) SHOWN="item:1" GEAR[SHOWN]={q,lv,c} LINES={} for _,f in ipairs(POST[0]) do f(GameTooltip,{id=1}) end return table.concat(LINES," / ") end''')
nd=lambda n: strip(g.NODE(n)); wr=lambda *a: strip(g.WEAR(*a))
for n in('Copper Vein','Tin Vein','Peacebloom','Briarthorn','Liferoot','Sagefish School','Mailbox'): print('%-16s %s'%(n,nd(n)))
assert 'Copper Ore, Rough Stone' in nd('Copper Vein') and 'Needs Mining 65, you have 60' in nd('Tin Vein') and 'no more skill' in nd('Peacebloom') and not nd('Mailbox') and not nd('Sagefish School')
for a in((2,19,2),(2,24,4),(3,24,4),(1,20,4),(2,20,0)): print(a,wr(*a))
assert wr(2,24,4).split(' / ')[0]=='Disenchant: 4-6 Strange Dust 75%, 1-2 Lesser Astral Essence 15%, 1 Small Glimmering Shard 10%' and wr(3,24,4)=='Disenchant: 1 Small Glimmering Shard' and not wr(1,20,4) and not wr(2,20,0)
mk(lvl=20,sk={165:(71,150)}); lua.execute('''function NODE(n) LINES={} for _,f in ipairs(POST[9] or {}) do f(GameTooltip,{lines={{leftText=n}}}) end return table.concat(LINES," / ") end'''); assert not nd('Copper Vein')
print('skin ok')
