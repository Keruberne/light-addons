import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({1475:('Small Venom Sac','',7,11,0,''),2592:('Wool Cloth','',7,5,0,''),77:('Grey Bit','',7,11,0,''),78:('New Herb','',7,9,0,'')})
I[5020]=('Kolkar Booty Key','',13,0,0,'Use: Opens the Kolkar Booty chest.')
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',))
lua.execute('''function UnitClass() return "Druid","DRUID",11 end SK={[129]=true,[165]=true} C_SkillInfo={GetSkillLineInfoByID=function(l) return SK[l] and {rank=84,maxRank=150} or nil end}
W.timers={}''')
k=lambda i: (lambda v:(v.act,strip(v.text)))(ns.Keep(g.LK(i),1,False,False))
print(k(1475)); assert k(1475)==('keep','For your First Aid')      # from the table
RUN='local t=W.timers W.timers={} for _,f in ipairs(t) do f() end'
lua.execute('''R={{1,"Anti-Venom",true,{1475}},{2,"Wool Bandage",true,{2592}},{3,"Heavy Wool Bandage",true,{2592}},{4,"Third",true,{2592}},{5,"Not known",false,{78}}} WHO="First Aid"
C_TradeSkillUI={IsTradeSkillLinked=function() return LINK or false end,GetBaseProfessionInfo=function() return {professionName=WHO} end,GetAllRecipeIDs=function() return {1,2,3,4,5} end,
GetRecipeInfo=function(i) return {name=R[i][2],learned=R[i][3]} end,GetRecipeSchematic=function(i) local s={} for _,x in ipairs(R[i][4]) do s[#s+1]={reagents={{itemID=x}}} end return {reagentSlotSchematics=s} end}''')
lua.execute('LINK=true'); fire('TRADE_SKILL_SHOW'); lua.execute(RUN); assert ns.db.uses is None; lua.execute('LINK=nil')
for _ in range(5): fire('TRADE_SKILL_LIST_UPDATE')
lua.execute('assert(#W.timers==1)'); lua.execute(RUN)
print(k(1475),k(2592)); assert k(1475)==('keep','For your First Aid: Anti-Venom') and k(2592)[1]=='For your First Aid: Wool Bandage, Heavy Wool Bandage and 1 more'
print(k(78)); assert 'Not known' not in k(78)[1]
lua.execute('SK[129]=nil'); print(k(1475)); assert k(1475)[0]=='go'   # profession dropped
print(k(5020)); assert '44, 38' in k(5020)[1]
print('uses ok')
