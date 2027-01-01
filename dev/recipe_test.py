import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({1:('Pattern: Fine Thing','',9,1,0,'Requires Leatherworking (90)'),2:('Pattern: Hard Thing','',9,1,0,'Requires Leatherworking (150)'),3:('Pattern: Known','',9,1,0,'Requires Leatherworking (50)\nAlready known'),4:('Plans: Sword','',9,4,0,'Requires Blacksmithing (100)'),5:('Recipe: Potion','',9,6,0,'')})
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',)); lua.execute('W.timers={} function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function(l) return l==165 and {rank=98,maxRank=150} or nil end} LootlightAccount={chars={}}')
def txt():
    P=g.LootlightFrame
    if not P.shown: return []
    return lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Draw,i) if n=="row" then for j=1,20 do local m,t=debug.getupvalue(v,j) if m=="rows" then local o={} for _,r in ipairs(t) do if r.shown then o[#o+1]=r.say.text end end return table.concat(o,"\\n") end end end end end)()')
def roll(i):
    g.SOUNDS=0; fire('START_LOOT_ROLL',i,60000); s=strip(txt() or ''); n=g.SOUNDS; fire('CANCEL_LOOT_ROLL',i); return s,n
lua.execute('HAVE={} C_Item.GetItemCount=function(i) return HAVE[i] or 0 end')
print(roll(1),roll(2),roll(3)); assert roll(1)==('NEED: new recipe for your Leatherworking',1) and roll(2)==('Need only if nobody can learn it now: for your Leatherworking, from skill 150 (you have 98)',0)
assert roll(3)==('Greed: you know it already',0); assert not g.LootlightFrame.shown
g.HAVE[1]=1; assert roll(1)==('Greed: you have one already, not learned yet',0); lua.execute('LOOT={1,3}'); fire('LOOT_OPENED'); assert not g.LootlightFrame.shown; g.HAVE[1]=None
lua.execute('LOOT={}'); fire('LOOT_CLOSED'); lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
assert roll(4)[0]=='' and roll(5)[0]==''
lua.execute('LootlightAccount.chars["Salvia-R"]={name="Salvia",class="Hunter",token="HUNTER",level=25,side="Horde",spec="bm",skills={[164]=true},gear={}}')
r=roll(4); print(r); assert r==('Greed: Salvia (hunter) has Blacksmithing',0)
lua.execute('W.now=W.now+60 LOOT={4,1,3}'); fire('LOOT_OPENED'); t=strip(txt()); print(t); assert t=='Keep it: Salvia (hunter) has Blacksmithing\nNew recipe for your Leatherworking'
lua.execute('LOOT={}'); fire('LOOT_CLOSED'); lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
assert any('New recipe' in x for x in g.SAY.values())
g.ITEMS[1].late=True; assert roll(1)[0]==''; g.ITEMS[1].late=None
ns.db.recipes=False; assert roll(1)[0]==''
# a recipe's tooltip: the game names the dish, the number says the recipe
ns.db.recipes=True; W=lua.globals()
lua.execute('for _,f in ipairs({"t"}) do GameTooltip[f]="" end')
g.GameTooltip.l=g.LK(118); g.GameTooltip.t=''; g.TIP(g.GameTooltip,lua.table_from({'id':1,'hyperlink':g.LK(1)})); t=strip(g.GameTooltip.t); print(t); assert 'Learn it, for your Leatherworking' in t and 'use' not in t.split('Learn')[0]
g.GameTooltip.t=''; g.TIP(g.GameTooltip,lua.table_from({'id':118})); t=strip(g.GameTooltip.t); print(t); assert 'To use' in t
lua.execute('TIP={} T={AddLine=function(s,t) TIP[#TIP+1]=t end} C_Item.GetItemCount=function(i,b) return b and 1 or 0 end'); ns.BagTip(g.T,g.LK(1),False); t=[strip(x) for x in g.TIP.values()]; print(t); assert t[0]=='You have 1 in the bank' and 'Learn it' in t[1]
lua.execute('TIP={} C_Item.GetItemCount=function(i,b) return 1 end'); ns.BagTip(g.T,g.LK(1),False); assert len(g.TIP)==1
print('recipe ok')
