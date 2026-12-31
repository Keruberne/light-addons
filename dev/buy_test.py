from test import *
lua,g,W,ns=start('DRUID','Tauren',12)
ns.db.paths=False
lua.execute('''A=PathlightArrow; local up=A.onOnUpdate for i=1,80 do local n,v=debug.getupvalue(up,i); if n=="dist" then D=v elseif n=="dest" then N=v end end
function F(n) for i=1,n do A.onOnUpdate(A,1/30) end end''')
def tb(px,py):
    F=lua.eval('NS.F[1456]') ; return F[4]+(F[5]-F[4])*py/100, F[2]+(F[3]-F[2])*px/100
def see(h):
    g.fire('BAG_UPDATE_DELAYED'); g.flush(); lua.execute('F(80)'); r=lua.eval('N.text'); print(h,'=>',r.split('|t ')[-1].replace('\n',' / ')); return r
W.on[97485]=True; W.lines[97485]=1; W.prog[97485]=lua.table(); W.done[844]=True
for q in (5926,98436): W.done[q]=True
W.c=1; W.x,W.y=tb(57,40)
i=next(i for i,s in ns.steps.items() if s.title=='Traditions of the Bluff'); ns.db.pos=i
# the second quest of the step is taken too
for j in range(1,20):
    o=ns.steps[i][j]
    if o is None: break
    if o.k=='A': W.on[o.q]=True; W.lines[o.q]=W.lines[o.q] or 1; W.prog[o.q]=W.prog[o.q] or lua.table()
ns.Refresh()
for r in ns.rows.values(): print('  ',r.state,r.goal.k,r.goal.text,r.goal.who)
assert 'Bundle of Herbs' in see('start') and ns.ItemCount(278079)==0
W.x,W.y=tb(49.2,40); g.BAG[278079]=1; a=see('herbs bought'); assert 'Cedar' in a and 'Nata Dawnstrider' in a
g.BAG[278080]=1; W.x,W.y=tb(45.5,39); assert 'Sinew' in see('twigs bought')
# out of order: the flint first
g.BAG[278083]=1; assert 'Sinew' in see('flint bought early')
lua.execute('UPV=function(f,n) for i=1,80 do local k,v=debug.getupvalue(f,i) if k==n then return v end end end')
btn=lambda: [x for x in [lua.eval('(function() local u=UPV(NS.ItemButton,"update") return UPV(u,"current") end)()')] if x]
assert btn()==["npc:Mahu"], btn()
g.BAG[278081]=1; r=see('all four'); assert r.split('|t ')[-1].startswith('Use Bundle of Herbs'); print('  button:',btn()); assert btn()==[278079]
W.prog[97485]='all'; 
for k in (278079,278080,278081,278083): g.BAG[k]=0
g.fire('QUEST_LOG_UPDATE'); r=see('incense made'); print('  now:',ns.cur and ns.steps[ns.cur].title); assert 'Use Bundle' not in r and 'Buy' not in r
print('buy ok')
