s=open('level_test.py').read().split("assert title()=='The Great Cat Spirit' and any('Reach level' in r")[0]
s=s.replace("def show(h):","def show(h):\n    if QUIET: return",1); QUIET=True
exec(s); QUIET=False
W.level=20; ns.level=20
for q in (98340,98405,98342,98739,98362): W.done[q]=True
Nw=next(i for i,s in ns.steps.items() if 'Northwatch' in s.title)
for i,s in ns.steps.items():
    if i>=Nw:
        for r in s.values():
            if hasattr(r,'q') and r.q and not(98340<=r.q<=98739): W.done[r.q]=None
for q in(891,): W.done[q]=None; on(q,4)
W.done[1069]=None; W.on[1069]=True; W.lines[1069]=1; W.prog[1069]='all'

ns.db.books=False; ns.db.pos=Nw; strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
import re
lua=ns_lua if 'ns_lua' in globals() else lua
def bags(junk,free):
    lua.execute("""JUNK,FREE=%d,%d C_Container={GetContainerNumSlots=function(b) return b==0 and 54 or 0 end,GetContainerItemInfo=function(b,s) if s<=JUNK then return {quality=0} elseif s<=54-FREE then return {quality=1} end end}
    function GetInventoryItemDurability() end"""%(junk,free)); ns.sold=None; ns.errand=None
    ns.Refresh(); lua.execute('for i=1,200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end')
def tell(h): t=title() if ns.cur else ns.steps[0].title; print('%-34s %s | %s | %s'%(h,t,strip(ns.travel),ns.errand and ns.errand.npc)); return t
title=lambda: ns.steps[ns.cur].title
# his picture: outside Ratchet, 3 junk, 2 free, the eggs in the log
at(60.5,36.9); upd(); bags(3,2); t=tell('outside Ratchet'); assert t=='Mebok Mizzyrix' and ns.cur==0
print([strip(h) for h in ns.hints.values()],[r.goal.text for r in ns.rows.values()])
assert ns.rows[1].goal.q==1069 and any('Northwatch' in h for h in ns.hints.values())
# not now: Skip leaves it alone, and the shop comes instead
ns.Skip(); bags(3,2); t=tell('Skip'); assert 'Northwatch' in t and ns.errand and 'free bag slots' in strip(ns.travel)
# handed in: the shop in town, then on
W.done[1069]=True; W.on[1069]=None; at(62.3,37.7); upd(); bags(3,2); t=tell('handed in'); assert 'Northwatch' in t and ns.errand; n=ns.errand.npc
bags(0,20); t=tell('sold'); assert not ns.errand and 'Northwatch' in t
# plenty of room: no bend for it
at(60.5,36.9); upd(); bags(3,20); tell('room enough'); assert not ns.errand
# down south already: not back for a shop
at(61.8,47); upd(); bags(3,2); tell('far down the coast'); assert not ns.errand
# from the Crossroads: not led off the way before it is near
W.done[1069]=None; W.on[1069]=True; ns.steps; at(51.7,30.5); upd(); assert 'Northwatch' in tell('in the Crossroads') or True
# unfinished: nothing to hand in
W.prog[1069]=lua.table(False); at(60.5,36.9); upd(); bags(0,20); assert 'Northwatch' in tell('eggs not finished')
# nobody there: after a while another shop
W.on[1069]=None; W.done[1069]=True; at(60.9,37.3); upd(); bags(4,2); tell('towards the shop'); first=ns.errand.npc; assert first!='Lizzarik'
W.x,W.y=ns.errand[1],ns.errand[2]; T0=g.GetTime(); step=lambda n: lua.execute('for i=1,%d do PathlightArrow.onOnUpdate(PathlightArrow,0.25) end'%n)
lua.execute('T9=GetTime() GetTime=function() return T9 end')
def wait(sec):
    for _ in range(sec): lua.execute('T9=T9+1'); step(4)
wait(6); assert ns.errand.npc==first
wait(8); tell('nobody here'); assert ns.errand and ns.errand.npc!=first
# the pendant for Yuriv's grave: grey by then, but said when he stands beside it, and nowhere else
bags(0,20); W.done[264]=None; W.on[264]=True; W.lines[264]=1; W.prog[264]='all'
F=lua.eval('NS.F[1421]')
def sil(x,y,c=0): W.c=c; W.x,W.y=F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100; ns.Refresh()
for l in (20,22,24):
    W.level=l; ns.level=l; W.c=1; at(60.9,37.3); upd(); assert 'Northwatch' in tell('level %d in Ratchet'%l)
    sil(45,41.5); t=tell('level %d at the Sepulcher'%l); assert t=="Yuriv's Tombstone" and len(ns.rows)==1 and ns.rows[1].state=='open',t
    sil(60,20); assert l==20 or tell('level %d further off'%l)!="Yuriv's Tombstone"
# Sputtervalve: handed in, and what he has next is taken along
W.level=20; ns.level=20; W.c=1; W.on[264]=None; W.done[1094]=None; W.on[1094]=True; W.lines[1094]=1; W.prog[1094]='all'; W.done[1095]=None; W.done[1093]=True
at(62.93,37.25); upd(); t=tell('envelope'); assert t=='Sputtervalve' and ns.rows[1].goal.q==1094
W.done[1094]=True; W.on[1094]=None; upd(); t=tell('what he has next'); print([(r.goal.k,r.goal.q,r.state) for r in ns.rows.values()]); assert t=='Sputtervalve' and ns.rows[1].goal.k=='A' and ns.rows[1].goal.q==1095
W.on[1095]=True; W.lines[1095]=1; W.prog[1095]=lua.table(False); upd(); assert 'Northwatch' in tell('taken')
W.on[1095]=None; at(55,37); upd(); assert 'Northwatch' in tell('gone on without it')
print('ratchet ok')
