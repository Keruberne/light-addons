import lupa.lua51 as L, sys, time, collections
MOCK=r'''
time=os.time W={level=1,on={},done={},prog={},now=0,timers={},x=0,y=0,c=1,f=0,calls=0}
local function obj(k) local o={}; o.shown=true
 return setmetatable(o,{__index=function(t,m)
  if m=="IsShown" then return function(s) return s.shown end end
  if m=="Show" then return function(s) s.shown=true end end
  if m=="Hide" then return function(s) s.shown=false end end
  if m=="SetShown" then return function(s,v) s.shown=v and true or false end end
  if m=="SetText" then return function(s,v) s.text=v end end
  if m=="SetFormattedText" then return function(s,f,...) s.text=f:format(...) end end
  if m=="SetRotation" then return function(s,v) s.rot=v end end
  if m=="GetStringHeight" then return function() return 10 end end
  if m=="CreateTexture" or m=="CreateFontString" then return function() return obj() end end
  if m=="SetScript" or m=="HookScript" then return function(s,e,f) s["on"..e]=f end end
  if m=="RegisterEvent" or m=="RegisterUnitEvent" then return function(s,e) s.ev=s.ev or {}; s.ev[e]=true end end
  if m=="GetPoint" then return function() return "CENTER",nil,"CENTER",1,2 end end
  if m:match("^[A-Z]") then return function() end end end}) end
frames={}
function CreateFrame(t,n) local f=obj(); frames[#frames+1]=f; if n then _G[n]=f end; return f end
UIParent=obj(); SlashCmdList={}
function print(...) W.said=table.concat({...}," ") end
C_Timer={After=function(d,f) W.timers[#W.timers+1]=f end,NewTicker=function(d,f) W.tick=f; return {Cancel=function() W.tick=nil end} end}
function UnitClass() return W.class,W.class end function UnitRace() return W.race,W.race end
function UnitLevel() return W.level end function UnitFactionGroup() return W.faction or "Horde" end
BAG={} function GetItemCount(i) return BAG[i] or 0 end
function UnitPosition() return W.x,W.y,0,W.c end function GetPlayerFacing() return W.f end
function CreateVector2D(x,y) return {x=x,y=y,GetXY=function(s) return s.x,s.y end} end
C_Map={GetWorldPosFromMapPos=function(m,v) local b=NS.F[m]; if not b then return end return b[1],CreateVector2D(b[4]+(b[5]-b[4])*v.y,b[2]+(b[3]-b[2])*v.x) end,GetMapInfo=function(m) return {name="Map"..m} end}
C_QuestLog={IsOnQuest=function(q) W.calls=W.calls+1 return W.on[q] or false end,IsQuestFlaggedCompleted=function(q) W.calls=W.calls+1 return W.done[q] or false end,
 IsComplete=function(q) return W.on[q] and W.prog[q]=="all" end,
 GetQuestObjectives=function(q) if not W.on[q] or W.prog[q]=="all" and not W.lines[q] then return nil end local t={} for i=1,(W.lines[q] or 0) do local f=W.prog[q]=="all" or W.prog[q][i] or false; t[i]={text="obj"..i,finished=f,numFulfilled=f and 1 or 0,numRequired=1} end return t end}
W.lines={}
C_QuestLog.GetNumQuestLogEntries=function() L={} for q in pairs(W.on) do L[#L+1]=q end table.sort(L) return #L+1 end
C_QuestLog.GetInfo=function(i) if i==1 then return {isHeader=true,title='Zone'} end return {questID=L[i-1],title='q'..L[i-1]} end
function GetTime() return W.now end function IsShiftKeyDown() return W.shift end
SAY={}
function print(...) SAY[#SAY+1]=table.concat({...},' ') W.said=SAY[#SAY] end
function fire(e,a) for _,f in ipairs(frames) do if f.ev and f.ev[e] and f.onOnEvent then f.onOnEvent(f,e,a) end end end
function flush() local n=0 while #W.timers>0 do local t=W.timers; W.timers={}; for _,f in ipairs(t) do f() end n=n+1 assert(n<50) end end
'''
def new(cls,race,level,db=None):
    lua=L.LuaRuntime(unpack_returned_tuples=True)
    lua.execute(MOCK); g=lua.globals(); W=g.W; W['class']=cls; W['race']=race; W['level']=level
    lua.execute('NS={}')
    for f in('Menu','Routes','Walk','Ways','Ground','Caves','Roam','Faces','Stand','Engine','Map','Travel','Party','Auto','Item','Rare','Plates','Beacon','Notes','UI','Options'):
        lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Pathlight",NS) end')(open('Pathlight/%s.lua'%f,encoding='utf8').read(),f)
    if db: g.PathlightDB=lua.table_from(db)
    return lua,g,W,g.NS
def start(*a,**k):
    r=new(*a,**k); r[1].fire('PLAYER_LOGIN'); r[1].flush(); return r
