import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({1:('Raptor Punch','',0,3,0,'Use: Increases your Intellect by 4 and decreases your Stamina by 5 for 5 min.'),2:('Elixir of Minor Agility','',0,2,2,'Use: Increases Agility by 4 for 1 hr.'),3:('Scroll of Spirit','',0,4,1,"Use: Increases the target's Spirit by 3 for 30 min."),4:('Scroll of Stamina','',0,4,5,"Use: Increases the target's Stamina by 4 for 30 min."),5:('Arcane Elixir','',0,2,10,'Use: Increases spell damage by up to 20 for 30 min.'),6:('Healing Potion','',0,1,3,'Use: Restores 140 to 180 health.'),7:('Bread','',0,5,1,'Use: Restores 61 health over 18 sec. If you spend at least 10 seconds eating you will become well fed and gain 2 Stamina and Spirit for 15 min.'),8:('Firewater','',0,2,10,'Use: Increases attack power by 35 and size for 20 min.'),9:('Ogre Elixir','',0,2,10,"Use: Increases the player's Strength by 8 for 1 hr."),10:('Volatile Rum','',0,3,0,'Use: Increases your Stamina by 10 and decreases your Intellect by 5 for 15 min.')})
def go(c,lv=18,want={}):
    lua,g,ns,fire=mk(c,lv,I,{}); 
    for i in range(1,11): g.ITEMS[i].price=88
    print(c,ns.Spec().name)
    for i in range(1,11):
        v=ns.Keep(g.LK(i),1,False,False); print('   %-24s %-5s %s'%(I[i][0],v.act,strip(v.text)))
        if i in want: assert v.act==want[i],(c,I[i][0])
    return lua,g,ns
lua,g,ns=go('DRUID',18,{1:'go',2:'keep',3:'go',4:'keep',5:'go',6:'keep',7:'keep',8:'keep',9:'keep',10:'keep'})
ns.db.spec='bear'; assert ns.Keep(g.LK(1),5,False,False).act=='go'
lua.execute('RW={NS.Rewards({{link=LK(1),count=5},{link=LK(2),count=1}})} RT="" for _,v in ipairs(RW) do if type(v)=="table" then for _,r in ipairs(v) do RT=RT..tostring(r.v and r.v.text).." # " end end end'); print('rewards:',strip(g.RT)); assert 'Does nothing for Bear tank' in g.RT
lua.execute('LootlightAccount={chars={["Zug-R"]={name="Zug",class="Mage",token="MAGE",level=12,side="Horde",spec="frost",skills={},gear={}}}}'); v=ns.Keep(g.LK(1),5,False,False); print(v.act,strip(v.text)); assert v.act=='send' and 'Zug' in v.text
ch=lambda n,c,t,l,s:'["%s-R"]={name="%s",class="%s",token="%s",level=%d,side="Horde",spec="%s",skills={},gear={}},'%(n,n,c,t,l,s)
S=ch('Salvia','Hunter','HUNTER',25,'ranged'); D=ch('Dorn','Warlock','WARLOCK',21,'caster')
lua.execute('LootlightAccount={chars={'+S+'}}'); v=ns.Keep(g.LK(1),5,False,False); print(v.act,strip(v.text)); assert v.act=='go'
lua.execute('LootlightAccount={chars={'+S+D+'}}'); v=ns.Keep(g.LK(1),5,False,False); print(v.act,strip(v.text)); assert v.act=='send' and 'Dorn' in v.text
K=ch('Karlow','Mage','MAGE',10,'any')
lua.execute('LootlightAccount={chars={'+S+D+K+'}}'); v=ns.Keep(g.LK(1),5,False,False); print(strip(v.text)); assert 'Karlow (mage) or Dorn (warlock) can use it' in v.text and 'Salvia' not in v.text
go('DRUID',23,{2:'keep'}); go('DRUID',50,{2:'go'})
go('HUNTER',20,{1:'go',2:'keep',3:'go',4:'keep',5:'go',8:'keep',9:'go'})
go('MAGE',18,{2:'go',9:'go',8:'go',5:'keep',3:'keep',6:'keep',1:'keep'}); go('WARRIOR',18,{1:'go',5:'go',9:'keep',2:'keep'}); go('SHAMAN',18)
# a stronger one of the same kind: the weaker goes to another character who can use it, and stays when there is none
I.update({20:('Elixir of Agility','',0,2,18,'Use: Increases Agility by 15 for 1 hr.'),21:('Elixir of Strength','',0,2,18,'Use: Increases Strength by 15 for 1 hr.'),22:('Elixir of Greater Agility','',0,2,40,'Use: Increases Agility by 25 for 1 hr.')})
lua,g,ns,fire=mk('DRUID',23,I,{})
lua.execute('BG={} C_Container={GetContainerNumSlots=function(b) return b==0 and 16 or 0 end,GetContainerItemInfo=function(b,s) return BG[s] and {hyperlink=LK(BG[s])} end}')
A=ch('Salvia','Hunter','HUNTER',12,'ranged')
def see(who,*bag):
    lua.execute('LootlightAccount={chars={'+who+'}}'); g.BG=lua.table(*bag); v=ns.Keep(g.LK(2),1,False,False); print('  ',bag,v.act,strip(v.text)); return v
v=see(A,2,20); assert v.act=='send' and 'Salvia' in v.text and 'You have a stronger one: Elixir of Agility' in v.text
assert see('',2,20).act=='keep' and see(A,2).act=='keep' and see(A,2,21).act=='keep' and see(A,2,22).act=='keep'
g.BG=lua.table(2,20); assert ns.Keep(g.LK(20),1,False,False).act=='keep'
print('boost ok')
