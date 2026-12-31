from test import *
lua,g,W,ns=new('DRUID','Tauren',13); lua.execute('INST=false function IsInInstance() return INST,INST and "party" or "none" end'); g.fire('PLAYER_LOGIN'); g.flush()
ns.Open('horde/02-the-barrens'); g.flush(); ns.Refresh()
win=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="win" then return v end end end)()'); A=g.PathlightArrow
def go(i): g.INST=i; g.fire('PLAYER_ENTERING_WORLD'); g.flush()
now=lambda:(bool(win.shown),bool(A.shown)); path=lambda:(g.SlashCmdList.PATHLIGHT(''),g.flush())
start=now(); print('outside',start); assert start[0]
go(True); print('inside',now()); assert now()==(False,False)
g.fire('QUEST_LOG_UPDATE'); g.flush(); assert now()==(False,False)
path(); assert win.shown; path(); assert not win.shown and ns.db.shown
path(); go(False); assert now()==start; go(True); assert not win.shown       # called up once only
go(False); assert now()==start; path(); assert not win.shown; go(True); go(False); assert not win.shown; path(); assert now()==start
go(True); ns.db.hideIn=False; ns.Refresh(); assert win.shown; ns.db.hideIn=True; ns.Refresh(); assert not win.shown
d=next(k for k,v in ns.G.items() if v.cat=='Dungeon') if ns.G else None
if d: ns.Open(d); ns.Refresh(); print('own list of',d,win.shown); assert win.shown
print('inside ok')
