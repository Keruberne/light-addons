"""Among the animals the arrow is a ring; outside it is an arrow again."""
import test
from test import *
test.MOCK+='''
FIGHT=false function InCombatLockdown() return FIGHT end
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...); if n=="PathlightFindButton" then
 local function guard() if FIGHT then error("ADDON_ACTION_BLOCKED") end end
 f.SetAttribute=function(s,k,v) guard() if k=="macrotext" then MT=v end end f.SetShown=function(s,v) guard() s.shown=v end f.SetScale=function() guard() end end return f end'''
def mk():
    global lua,g,W,ns
    lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.db.fly=False
    lua.execute('''A=PathlightArrow; local up=A.onOnUpdate for i=1,80 do local n,v=debug.getupvalue(up,i); if n=="dist" then D=v elseif n=="dest" then N=v elseif n=="tex" then T=v end end
    T.SetTexture=function(s,p) T.pic=p; return not OLD or not p:find("ring") end; T.SetRotation=function(s,r) T.rot=r end
    function F(n) for i=1,n do A.onOnUpdate(A,1/30) end end''')
    ns.Open('class/druid/cure-poison'); W.c=1
    for q in (6126,6127): W.done[q]=True
    W.on[6128]=True; W.lines[6128]=2; W.prog[6128]=lua.table(False,False); g.BAG[2449]=3
def at(px,py):
    F=lua.eval('NS.F[1413]'); W.x,W.y=F[4]+(F[5]-F[4])*py/100, F[2]+(F[3]-F[2])*px/100
def see(h):
    lua.execute('F(80)'); p=(g.T.pic or 'arrow').split('\\')[-1]; print('%-28s %-6s %s'%(h,p,g.D.text)); return p
mk(); at(54.1,42.0); ns.Refresh(); assert see('where he stood')=='ring' and 'quest area' in g.D.text and g.T.rot==0
mk_x=W.x
seen=[]
for d in range(0,400,10):
    W.x=mk_x-d; lua.execute('F(20)'); seen.append(g.T.pic.split('\\')[-1])
print(seen); 
at(52.0,30.4); assert see('Crossroads')=='arrow' and g.D.text.endswith(' m')
at(54.1,42.0); assert see('back')=='ring'
ns.db.ring=False; ns.Refresh(); assert see('option off')=='arrow'; ns.db.ring=True; ns.Refresh(); assert see('on')=='ring'
W.prog[6128]=lua.table(False,True); ns.Refresh(); assert see('horns done: shop')=='arrow' and "Hula" in g.N.text
# flicker at the edge
mk(); at(54.1,42.0); ns.Refresh(); see('again'); n=0; last=None; import math,random; random.seed(1)
P=ns.Points(next(r.goal for r in ns.rows.values() if r.state=='open')); P=[(P[i],P[i+1]) for i in range(1,15,2)]
W.x,W.y=max(P); W.x+=110
for i in range(300):
    W.x+=random.choice((-6,6)) if i%2 else 0; lua.execute('F(8)'); p=g.T.pic; n+=p!=last; last=p
print('switches in 300 little steps at the edge:',n); 
g.OLD=True; mk(); g.OLD=True; at(54.1,42.0); ns.Refresh(); assert see('not restarted')=='dot'
# an item used on the animals: the salve on the gazelles, from where he stood
mk()
for q in (6126,6127,6128): W.done[q]=True
W.on[6128]=None; W.on[6129]=True; W.lines[6129]=1; W.prog[6129]=lua.table(False); at(54.6,32.1); ns.Refresh(); assert see('gazelles')=='ring' and 'Salve' in g.N.text
at(53.7,13.4); assert see('further north')=='ring'
for p in ((54.2,29.5),(50,22),(45,20),(57,27),(48,30)): at(*p); assert see('inside the blue area %s,%s'%p)=='ring'
for p in ((52,50),(36,25),(46,75)): at(*p); assert see('outside %s,%s'%p)=='arrow'
# the button that targets them
at(54.2,29.5); lua.execute('F(20)'); b=g.PathlightFindButton; assert b.shown; print(repr(g.MT)); assert '/targetexact [noexists][dead] Sickly Gazelle' in g.MT
at(52,50); lua.execute('F(20)'); assert not b.shown
g.FIGHT=True; at(54.2,29.5); lua.execute('F(20)'); assert not b.shown; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert b.shown
g.FIGHT=True; ns.db.findButton=False; ns.Refresh(); lua.execute('F(20)'); assert b.shown; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert not b.shown
ns.db.findButton=True; ns.Refresh(); lua.execute('F(20)'); assert b.shown; ns.db.ring=False; ns.Refresh(); lua.execute('F(20)'); assert b.shown and see('ring off')=='arrow'
W.prog[6129]='all'; ns.Refresh(); lua.execute('F(20)'); assert not b.shown
# enemies to kill in a camp, from where he stood among the Water Seekers
lua,g,W,ns=start('DRUID','Tauren',19); ns.db.paths=False; ns.db.hearth=False; ns.db.fly=False
lua.execute('''A=PathlightArrow; local up=A.onOnUpdate for i=1,80 do local n,v=debug.getupvalue(up,i); if n=="dist" then D=v elseif n=="dest" then N=v elseif n=="tex" then T=v end end
T.SetTexture=function(s,p) T.pic=p; return true end; T.SetRotation=function(s,r) T.rot=r end function F(n) for i=1,n do A.onOnUpdate(A,1/30) end end''')
ns.Open('horde/02-the-barrens'); W.c=1; W.on[878]=True; W.lines[878]=3; W.prog[878]=lua.table(False,False,False)
ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Bramblescar'); at(45.5,54.6); ns.Refresh(); assert see('quilboar camp')=='ring' and 'Water Seeker' in g.N.text
at(45.2,58.4); assert see('Camp Taurajo')=='arrow'
# what new enemies of Forever drop, from where he stood: a ring, and the button that targets them
W.on[878]=None; W.done[878]=True; W.on[95774]=True; W.lines[95774]=1; W.prog[95774]=lua.table(False)
ns.db.pos=next(i for i,s in ns.steps.items() if "Olgra's Adornments" in s.title); at(48.4,52.1); ns.Refresh(); assert see('Razormane Raiders')=='ring' and 'Olgra' in g.N.text and '/targetexact [noexists][dead] Razormane Raider' in g.MT
at(51.7,30.5); assert see('Crossroads again')=='arrow'
# the zhevras live all round the Crossroads, not in it
W.on[95774]=None; W.done[95774]=True; W.on[882]=True; W.lines[882]=1; W.prog[882]=lua.table(False)
ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Ishamuhale'); at(51.8,30.5); ns.Refresh(); assert see('zhevras, in the Crossroads')=='arrow' and 'Zhevra' in g.N.text
at(54.5,30.5); assert see('outside the town')=='ring'
# every hunt of every section: a name, a macro short enough, and quick enough
import time,re
n=0; T=time.time(); worst=0
for cls,race in (('DRUID','Tauren'),('WARLOCK','Orc'),('HUNTER','Troll')):
  lua,g,W,ns=start(cls,race,30); lua.execute('''N,LONG,NOF=0,0,0 for id in pairs(NS.G) do for _,s in ipairs(NS.Parse(id) or {}) do for _,o in ipairs(s) do if o.k=="O" then local h=NS.Hunt(o) if h then N=N+1 assert(#h.names>0 and #h>=2) NS.FindButton(h.names) LONG=math.max(LONG,#(MT or "")) end end end end end'''); print(cls,'hunts',g.N,'longest macro',g.LONG); assert g.LONG<=255
lua,g,W,ns=start('DRUID','Tauren',30); lua.execute('''local w; for _,s in ipairs(NS.Parse("class/druid/cure-poison")) do for _,o in ipairs(s) do if o.q==6129 and o.k=="O" then w=o end end end NS.Hunt(w) local t=os.clock() for i=1,20000 do NS.Among(w,-500+i%50,-2600,300,false) end US=(os.clock()-t)/20000*1e6 w.hunt=nil t=os.clock() NS.Hunt(w) FIRST=(os.clock()-t)*1000'''); print('a check %.1f us, first look %.1f ms'%(g.US,g.FIRST))
print('ring ok')
# three kinds give the wings: all three are looked for
T3=lua.table_from(['Greater Thunderhawk','Thunderhawk Hatchling','Thunderhawk Cloudscraper']); ns.FindButton(T3); print(repr(g.MT),len(g.MT)); assert all(x in g.MT for x in T3.values()) and len(g.MT)<=255 and g.MT.endswith('[exists,nodead] !1')
print('three ok')
