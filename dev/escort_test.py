exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
i=next(i for i,s in ns.steps.items() if s.title=='Ignition'); n=ns.steps[i].note; print(n); assert n.startswith("Wizzlecrank's Shredder stands") and "Is Wizzlecrank's Shredder gone?" in n
l=[(s.title,s.note.split('Is ')[-1][:30]) for s in ns.steps.values() if s.note and 'gone? Then' in s.note]; print(l); assert {a for a,_ in l}=={'Ignition','Free From the Hold','Kaya Flathoof'}
W.done[3921]=True; ns.db.pos=i; at(56.5,7.3); upd(); assert main().q==858
# under way with Gilthares, bags full, the shops of Ratchet near: nothing draws the arrow away
import re
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
j=next(i for i,s in ns.steps.items() if any(hasattr(r,'q') and r.k=='O' and r.q==898 for r in s.values()))
lua.execute("C_Container={GetContainerNumSlots=function(b) return b==0 and 54 or 0 end,GetContainerItemInfo=function(b,s) return {quality=s<6 and 0 or 1} end} function GetInventoryItemDurability() end")
W.level=21; ns.level=21; ns.db.sell=True; ns.db.books=True
def look(h,x,y): ns.db.pos=j; at(x,y); upd(); lua.execute('for i=1,200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end'); print('%-10s %s | %s | %s'%(h,strip(ns.travel),ns.errand and ns.errand.npc,ns.cur))
on(898,1); look('on the way',63.2,42.6); assert not ns.errand and not ns.book and 'Stay close to Gilthares Firebough' in ns.travel
W.on[1069]=True; W.lines[1069]=1; W.prog[1069]='all'; look('in Ratchet',62.4,38.6); assert not ns.errand and not ns.book and ns.cur==j; W.on[1069]=None
W.prog[898]='all'; look('he is safe',62.4,38.6); assert 'Stay close' not in (ns.travel or '') and ns.errand
# Va'xug stays behind: it is the Eye that is led
ns.Open('horde/05-stonetalon-mountains'); j=next(i for i,s in ns.steps.items() if s.title=='A Void Path'); on(98252,1); assert ns.Escort(j)=='Eye of Kilrogg' and ns.steps[j].note.startswith('Lead the Eye of Kilrogg out')
# somebody is out with another player: Skip there, and five minutes later the arrow leads back
ns.Open('horde/05-stonetalon-mountains'); j=next(i for i,s in ns.steps.items() if any(hasattr(r,'q') and r.k=='A' and r.q==6641 for r in s.values()))
for r in ns.steps[j].values():
    if hasattr(r,'q') and r.k=='A' and r.q!=6641: W.done[r.q]=True
W.level=22; ns.level=22; ns.db.paths=False; ns.db.sell=False; lua.execute('NOW=1000 function time() return NOW end MY=0 C_Map.GetBestMapForUnit=function() return 1440 end'); g=lua.globals()
def az(px,py): F=lua.eval('NS.F[1440]'); W.c=1; W.x,W.y=F[4]+(F[5]-F[4])*py/100,F[2]+(F[3]-F[2])*px/100
ns.db.taxi=lua.eval('setmetatable({},{__index=function() return true end})')
az(11.98,34.6); ns.db.pos=j; ns.db.skip=lua.table(); upd(); assert ns.cur==j,(ns.cur,j); print([ (r.goal.k,r.goal.text,r.state) for r in ns.rows.values()])
def upd2(): ns.errand=None; ns.Refresh()
for q in(216,6462,6482): W.done[q]=True
# everything left is far off: no flight for five minutes, the arrow stays; Skip again goes on
ns.errand=None; ns.Skip(); print('after Skip',ns.cur,ns.db.away and ns.db.away.wait); assert ns.cur==j and ns.db.away.wait and not ns.db.skip[j]
ns.ShowTip=None; g.NOW=1100; upd2(); assert ns.cur==j
ns.errand=None; ns.Skip(); assert ns.cur!=j and not ns.db.away; k=ns.cur; g.NOW=1900; upd2(); assert ns.cur==k
# he comes back before that: the button waits anew
ns.db.skip=lua.table(); ns.db.pos=j; g.NOW=2000; upd2(); ns.Skip(); assert ns.db.away.wait; g.NOW=2301; upd2(); assert ns.cur==j and not ns.db.away
# something to do near by: there first, and then back
near=ns.Near; ns.Skip(); assert ns.db.away.wait; ns.db.away=None; lua.execute('REAL=NS.Near function NS.Near(g,w) return true end')
ns.errand=None; ns.Skip(); assert ns.cur!=j and not ns.db.away.wait and ns.db.skip[j]; g.NOW=2500; upd2(); assert ns.cur!=j
g.NOW=2602; upd2(); assert ns.cur==j and not ns.db.away
ns.errand=None; ns.Skip(); assert ns.cur!=j; lua.execute('NS.Near=REAL'); upd2(); assert ns.cur==j and ns.db.away.wait # that is done: waiting here
ns.db.away=None; lua.execute('NS.Near=function() return true end'); ns.errand=None; ns.Skip(); lua.execute('NS.Near=REAL'); az(60,60); upd2(); assert ns.cur!=j; g.NOW=3600; upd2(); assert ns.cur!=j and not ns.db.away # far away by now: left alone
print('escort ok')
