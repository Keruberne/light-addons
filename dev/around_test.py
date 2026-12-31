from test import *
def main(ns): return next(r.goal for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait)
def mk(on,roam=True):
    lua,g,W,ns=start('DRUID','Tauren',11)
    for q in (747,748,752,753,755,757,763,767,771,772,754,756,758,759,766,745,746,99080,743,749,751,764,765,844): W.done[q]=True
    for q in on: W.on[q]=True; W.lines[q]=1; W.prog[q]=lua.table()
    ns.db.roam=roam; ns.Scan(); return lua,g,W,ns
def show(ns,h): print('==',h,'|',ns.steps[ns.cur].title); [print('   ','ALONG' if r.along else '',r.state,r.goal.text) for r in ns.rows.values()]
lua,g,W,ns=mk([760,861]); show(ns,'your screenshot'); al=[r.goal.q for r in ns.rows.values() if r.along]
assert main(ns).q==760 and al==[861]
c=ns.cur; W.prog[760]='all'; g.fire('QUEST_LOG_UPDATE'); g.flush(); show(ns,'well done')
lua,g,W,ns=mk([760,861]); W.prog[861]='all'; ns.Refresh(); assert not any(r.along for r in ns.rows.values())
lua,g,W,ns=mk([760,861]); ns.Skip(); assert ns.steps[ns.cur].title!='Wildmane Water Well'; show(ns,'skip')
lua,g,W,ns=mk([760,861],False); assert not any(r.along for r in ns.rows.values())
lua,g,W,ns=mk([760]); assert not any(r.along for r in ns.rows.values())
lua,g,W,ns=mk([760,861]); lua.execute('local t=os.clock() for i=1,200 do NS.Find(NS.db.pos) end TM=(os.clock()-t)/200*1000'); print('ms per look %.2f'%g.TM)

def mk2(on,px,py,**k):
    global lua,g,W,ns
    lua,g,W,ns=new('DRUID','Tauren',11)
    lua.execute('''local o=C_Map.GetWorldPosFromMapPos local L={1,2479.167,-3675,266.666,-3835.416}
C_Map.GetWorldPosFromMapPos=function(m,v) if m==1412 then return 1,CreateVector2D(L[4]+(L[5]-L[4])*v.y,L[2]+(L[3]-L[2])*v.x) end return o(m,v) end''')
    W.x=266.666-41.0208*py; W.y=2479.167-61.5417*px; W.c=1
    g.fire('PLAYER_LOGIN'); g.flush(); ns.db.paths=False
    for q in (747,748,752,753,755,757,763,767,771,754,756,758,759,766,745,746,99080,743,749,751,764,765,844): W.done[q]=True
    for q in on: W.on[q]=True; W.lines[q]=1; W.prog[q]=lua.table()
    W.prog[760]='all'; W.prog[772]='all'; W.lines[772]=0
    ns.db.roam=k.get('roam',True); ns.Scan()
T=lambda: lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="title" then return v.text end end end)()')
mk2([760,861,772],40.9,28.1); show(ns,'second screenshot, Red Rocks still to come'); print('   hints:',list(ns.hints.values())); assert main(ns).q==772 and any(r.along and r.goal.q==861 for r in ns.rows.values()) and 'come back' in list(ns.hints.values())[-1]
# nothing left to do in the north: now the claws come first
for q in (833,773,775,776): W.done[q]=True
ns.Refresh(); show(ns,'no more work there'); print('   title:',T(),list(ns.hints.values())); assert main(ns).q==861 and 'Flatland Prowler' in T()
ns.Skip(); assert main(ns).q==772
mk2([760,861,772],40.9,28.1)
for q in (833,773,775,776): W.done[q]=True
W.prog[861]='all'; ns.Refresh(); assert main(ns).q==772 and ns.hunt is None
lua.execute('local t=os.clock() for i=1,200 do NS.Find(NS.db.pos) end TM=(os.clock()-t)/200*1000'); print('ms %.2f'%g.TM)
mk2([760,861,772],47,63); assert main(ns).q!=861; show(ns,'in the village')
mk2([760,861,772],40.9,28.1,roam=False); assert main(ns).q==772
# the cougars stay beside other work
mk2([756,96130,746,745],48.4,44.8); W.done[756]=None; W.done[746]=None; W.done[745]=None; W.lines[756]=2; W.lines[746]=1; W.lines[745]=3; ns.Scan(); show(ns,'cougars'); assert main(ns).q!=756
print('around ok')
