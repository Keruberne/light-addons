s=open('jin_test.py').read(); exec(s[:s.index("V=[i for i,s in")])
import re
g.UnitOnTaxi=None; W.done[1060]=True; W.on[1060]=None; W.done[1483]=True; W.on[1483]=None; W.done[1069]=True; W.on[1069]=None; W.done[6461]=None
on(6461,2); W.prog[6461]=lua.table(False,True); W.done[1093]=True; W.on[1094]=True; W.lines[1094]=0; W.prog[1094]='all'
win=lambda: re.sub(r'\|c........|\|r|\|T[^|]*\|t','',lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then return v.text end end end)()') or '')
lua.execute('FREE=9 C_Container=C_Container or {} C_Container.GetContainerNumSlots=function(b) return b==0 and 54 or 0 end C_Container.GetContainerNumFreeSlots=function(b) return b==0 and FREE or 0,0 end')
ns.db.pos=R; sat(53.7,73.4); upd(); show('room in the bags'); assert main_q()==6461
g.FREE=1; upd(); show('one free slot'); print(win())
assert main_q()==6461 and 'Only 1 free bag slot.' in win() and 'Killing needs no room' in win() and 'After that: Northwatch Hold' in win()
# something to collect does need room, and then it is said why
W.done[6461]=True; W.on[6461]=None; W.done[1069]=None; on(1069,1); sat(61.9,61.8); upd(); show('eggs, one free slot'); print(win()[:300]); assert 'Only 1 free bag slot. Sell' in win() and 'Killing' not in win()
g.FREE=9; upd(); show('eggs, room again'); assert main_q()==1069 and 'bags' not in win()
g.FREE=0; upd(); print(win()[:80]); assert 'Your bags are full. Sell' in win()
print('bags ok')
