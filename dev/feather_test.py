"""The Angry Scytheclaws: three feathers for three nests, and the target button for the raptors that drop them."""
exec(open('hearth_test.py').read().split("\nlua,g,W,ns=start")[0])
lua,g,W,ns=start('DRUID','Tauren',17); ns.db.paths=False; ns.Open('horde/02-the-barrens')
W.on[905]=True; W.on[865]=True
O=lambda a,b,c: lua.execute('W.prog[905]=nil local o=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) if q==905 then return {{text="%d/1 Visit Blue Raptor Nest",finished=%s,numRequired=1,numFulfilled=%d},{text="%d/1 Yellow",finished=%s,numRequired=1,numFulfilled=%d},{text="%d/1 Red",finished=%s,numRequired=1,numFulfilled=%d}} end return o(q) end'%(a,str(a==1).lower(),a,b,str(b==1).lower(),b,c,str(c==1).lower(),c))
j=next(i for i in range(1,len(ns.steps)+1) if ns.steps[i].title=='Raptor nests'); ns.db.pos=j
W.c,W.x,W.y=1,-1787,-2750; lua.execute('MAPNOW=1413')
def rows():
    ns.Refresh(); return [(r.state,(r.obj.text if r.obj else None) or r.goal.text) for r in ns.rows.values()]
O(0,0,0); g.BAG[5165]=1; r=rows(); print(r[:3]); assert r[0][0]=='open' and '1/3' in r[0][1]
goal=ns.rows[1].goal; h=ns.Hunt(goal); print(list(h.names.values()),len(h)//2,goal.area); assert 'Sunscale Scytheclaw' in list(h.names.values())
GOT=lua.table(); lua.execute('BTN=nil local o=NS and NS.FindButton'); lua.eval('function(n) local o=n.FindButton n.FindButton=function(l) BTN=l return o(l) end end')(ns)
g.F(300); print('button:',g.BTN and list(g.BTN.values())); assert g.BTN and 'Sunscale Scytheclaw' in list(g.BTN.values())
g.BAG[5165]=3; assert rows()[0][0]=='done'
O(1,0,0); g.BAG[5165]=1; r=rows(); print(r[:2]); assert '1/2' in r[0][1]; g.BAG[5165]=2; assert rows()[0][0]=='done'
O(1,1,0); g.BAG[5165]=1; assert rows()[0][0]=='done'; g.BAG[5165]=0; assert rows()[0][0]=='open'
O(1,1,1); assert not any(s=='open' and 'Feather' in t for s,t in rows()); 
print([ns.Odds(x) for i in range(1,len(ns.steps)+1) for k,x in ns.steps[i].items() if isinstance(k,int) and x.k in 'OC' and ns.Odds(x)][:14]); assert ns.Odds(goal)=='drops about 1 in 2'
O(0,0,0); g.BAG[5165]=1; ns.db.pos=j; ns.Refresh(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then BODY=v end end'); import re; t=re.sub(r'\|c........|\|r','',g.BODY.text); print(t[:330]); assert '1/3 Sunscale Feather' in t and '1 in 2' in t
print('feather ok')
