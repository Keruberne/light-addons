import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; ID=11143
I=dict(T['I']); I[ID]=('Nugget Slug','',12,0,0,'')
lua,g,ns,fire=mk('DRUID',19,I,{},('Staves',))
for i in I: g.ITEMS[i].price=0
g.ID=ID
lua.execute('''C_QuestLog=C_QuestLog or {} C_QuestLog.IsOnQuest=function() return false end C_QuestLog.IsQuestFlaggedCompleted=function(q) return q==3922 end
function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function() end} NOW=100 function GetTime() return NOW end
BAGS={[0]={{ID,2},{ID,1}}} DEL={} HAND=nil
C_Container={GetContainerNumSlots=function(b) return BAGS[b] and 16 or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2],isBound=true,isLocked=false} end,PickupContainerItem=function(b,s) HAND=s end}
function CursorHasItem() return HAND~=nil end function ClearCursor() HAND=nil end function GetCursorInfo() if HAND then return "item",WRONG or BAGS[0][HAND][1] end end
function DeleteCursorItem() DEL[#DEL+1]=HAND BAGS[0][HAND]=nil HAND=nil end
local mk=CreateFrame function CreateFrame(t,n,p,k) local f=mk(t,n) f.shown=true f.GetFrameLevel=function() return 1 end f.IsShown=function(s) return s.shown end f.Show=function(s) s.shown=true end f.Hide=function(s) s.shown=false end f.SetShown=function(s,v) s.shown=v and true or false end if t=="Button" then BT=BT or {} BT[#BT+1]=f end return f end
function BTN(x) for _,b in ipairs(BT) do if b.shown and b.text==x and b.e then return b end end end function RUN() local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end W.timers={}''')
ns.ShowBags('go'); b=g.BTN('Delete'); assert b; print(strip(b.e.text))
b.onOnClick(b); assert b.text=='Sure?' and len(g.DEL)==0
g.NOW=106; g.RUN(); assert g.BTN('Delete') and not g.BTN('Sure?') # too late: asks anew
b.onOnClick(b); assert len(g.DEL)==0; g.RUN(); b=g.BTN('Sure?'); b.onOnClick(b); print(strip(g.SAY[len(g.SAY)])); assert list(g.DEL.values())==[1]
g.RUN(); b=g.BTN('Delete'); assert b.e.slot==2 # the next pile asks again
g.WRONG=5; b.onOnClick(b); b.onOnClick(b); assert len(g.DEL)==1 and g.HAND is None and 'yourself' in g.SAY[len(g.SAY)]; g.WRONG=None
ns.db.scrap=False; ns.ShowBags('go'); assert not g.BTN('Delete')
# wanted by another quest that is still to do: not called safe
ns.db.scrap=True; ns.WantText=ns.WantText.replace('\n%d\t3922:15'%ID,'\n%d\t3922:15,357:4'%ID); v=ns.Keep(g.LK(ID),2); print(v.act,v.text); assert v.act=='ask' and 'wants it too' in v.text
ns.ShowBags('go'); assert not g.BTN('Delete')
print('scrap ok')
