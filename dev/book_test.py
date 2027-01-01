import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I']); I[208800]=('Baxtan: On Destructive Magics','',15,0,0,'')
lua,g,ns,fire=mk('DRUID',20,I,{},('Staves',))
lua.execute('FAC="Horde" function UnitFactionGroup() return FAC,FAC end DONE={} C_QuestLog=C_QuestLog or {} local o=C_QuestLog.IsQuestFlaggedCompleted C_QuestLog.IsQuestFlaggedCompleted=function(q) return DONE[q] or o and o(q) or false end OUT={} print=function(t) OUT[#OUT+1]=t end Z="Ratchet" function GetRealZoneText() return Z end CNT={[208800]=1} C_Item.GetItemCount=function(i) return CNT[i] or 0 end')
v=ns.Keep(g.LK(208800),1,True); print(v.act,v.text); assert v.act=='keep' and 'Owen Thadd in the Undercity' in v.text
run=lambda: lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
said=lambda: [strip(x) for x in g.OUT.values() if 'library' in x]
fire('ZONE_CHANGED_NEW_AREA'); run(); assert not said()
lua.execute('Z="Undercity"'); fire('ZONE_CHANGED_NEW_AREA'); run(); fire('ZONE_CHANGED_NEW_AREA'); run(); print(said()); assert len(said())==1 and '1 library book, in your bags or bank' in said()[0]
lua.execute('Z="Tirisfal Glades"'); fire('ZONE_CHANGED_NEW_AREA'); run(); lua.execute('Z="Undercity" DONE[79097]=true'); fire('ZONE_CHANGED_NEW_AREA'); run(); assert len(said())==1
# in the city: under Use now, with how far it is to the reward
lua.execute('Z="Undercity" DONE={}'); v=ns.Keep(g.LK(208800),1,True); print(v.act,v.text); assert v.act=='use' and 'you are in the right city' in v.text and '0 handed in, 10 more' in v.text
n=0
for q in list(ns.Books.values())[:9]: 
    if q!=79097: g.DONE[q]=True; n+=1
v=ns.Keep(g.LK(208800),1,True); assert '%d handed in, %d more'%(n,10-n) in v.text; w=ns.Librarian()[2]; assert w.map==1458 and w.name=='Owen Thadd'
print('book ok')
