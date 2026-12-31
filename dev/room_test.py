import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({900081:('Poisoned Spider Fang','',15,0,0,''),900082:('Severed Talon','',15,0,0,'')})
lua,g,ns,fire=mk('DRUID',20,I,{},('Staves',))
for i in I: g.ITEMS[i].price=8
g.ITEMS[900082].price=90
lua.execute('''FREE=9 POP=0 RaidWarningFrame={} function RaidNotice_AddMessage() POP=POP+1 end
C_Container={GetContainerNumSlots=function(b) return b==0 and 54 or b==4 and 20 or 0 end,GetContainerNumFreeSlots=function(b) if b==0 then return FREE,0 elseif b==4 then return 20,1 end return 0,0 end,
 GetContainerItemInfo=function(b,s) if b==0 and s==1 then return {hyperlink=LK(900082),stackCount=1,quality=0} elseif b==0 and s==2 then return {hyperlink=LK(900081),stackCount=1,quality=0} end end}
function RUN() for i=1,3 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end end W.timers={}''')
def at(n):
    a=len(g.SAY); g.FREE=n; fire('BAG_UPDATE_DELAYED'); g.RUN(); r=[strip(x) for x in list(g.SAY.values())[a:] if 'bag' in x]; print(n,r); return r
assert not at(9); assert '5 free bag slots left. 2 junk to sell. Worth least' in at(5)[0] and 'Poisoned' in g.SAY[len(g.SAY)]
assert not at(4) and not at(3); assert len(at(2))==1; assert not at(1); p=g.POP; assert 'Your bags are full.' in at(0)[0] and g.POP==p+1
assert not at(1) and not at(0); assert not at(12); assert len(at(5))==1
ns.db.room=False; at(9); assert not at(0)
print('room ok')
