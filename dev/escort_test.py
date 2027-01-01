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
print('escort ok')
