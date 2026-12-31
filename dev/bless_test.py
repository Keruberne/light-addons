import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I']); I[5075]=('Blood Shard','',15,0,0,'')
def go(cls,name,lvl,form='',arm=900):
    lua,g,ns,fire=mk(cls,lvl,I,{},('Staves',))
    lua.execute('''function UnitClass() return "%s","%s",1 end function UnitFactionGroup() return "Horde","Horde" end function UnitArmor() return %d,%d end DONE={[5052]=true} C_QuestLog.IsQuestFlaggedCompleted=function(q) return DONE[q] or false end CNT={[5075]=22} C_Item.GetItemCount=function(i) return CNT[i] or 0 end
    NPC="Creature-0-1-1-1-3430-00001" function UnitGUID() return NPC end GossipFrame={s=true,IsShown=function(x) return x.s end}'''%(name,cls,arm,arm))
    return lua,g,ns,fire
for cls,name in(('DRUID','Druid'),('HUNTER','Hunter'),('WARRIOR','Warrior'),('MAGE','Mage'),('PRIEST','Priest'),('ROGUE','Rogue'),('PALADIN','Paladin'),('SHAMAN','Shaman'),('WARLOCK','Warlock')):
    lua,g,ns,fire=go(cls,name,21); l,who=ns.Blessings(); print('%-14s'%who,[b.short for b in l.values()]); assert 1<=len(l)<=3
lua,g,ns,fire=go('DRUID','Druid',21)
print(strip(ns.BlessText()).replace('\\n','\n')); t=strip(ns.Keep(g.LK(5075),22).text); print(t); assert 'For Feral: Strength, Agility, Razorhide' in t
run=lambda: lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
fire('GOSSIP_SHOW'); run(); assert g.LootlightBless and '22 Blood Shards' in g.LootlightBless.text.text
# taken: marked, and the count goes on
g.CNT[5075]=18; fire('QUEST_TURNED_IN',5043); run(); t=strip(g.LootlightBless.text.text); print(t); assert 'running' in t
# as a tank: the armour comes with it
lua.execute('function UnitArmor() return 1500,1500 end'); two=[s for s in ns.Specs.DRUID.values() if s.key=='bear'][0]; ns.PlaysSecond=lambda: True; ns.Second=lambda: (two,None)
l,who=ns.Blessings(); print(who,[b.short for b in l.values()]); assert l[1].short=='Razorhide'
# few shards; his first quest open; someone else's window; turned off
g.CNT[5075]=5; lua.execute('DONE={}'); t=strip(ns.BlessText()); assert 'First hand in' in t and 'Four shards each' in t
lua.execute('HID=0 LootlightBless.Hide=function() HID=HID+1 end NPC="Creature-0-1-1-1-99-00001"'); fire('GOSSIP_SHOW'); run(); assert g.HID==1 or not g.LootlightBless.shown
print('bless ok')
