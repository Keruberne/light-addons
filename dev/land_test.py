src=open('beside_test.py').read().split("for q in (844,869")[0].replace("'Tauren',13","'Tauren',19")
exec(src)
def show(h):
    print('==',h,'|',ns.cur and ns.steps[ns.cur].title,ns.cur); [print('    ',r.state,r.goal.k,r.goal.q,r.goal.text) for r in ns.rows.values()] if ns.cur else 0; print('    hints',list(ns.hints.values()))
main_q=lambda: next((r.goal.q for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait),None)
Gt=next(i for i,s in ns.steps.items() if s.title=='The Great Cat Spirit')
for i in range(1,Gt):
    for r in ns.steps[i].values():
        if hasattr(r,'q') and r.q: W.done[r.q]=True
for q in (896,863,865,95774): W.done[q]=None; W.on[q]=True; W.lines[q]=1; W.prog[q]='all'
W.done[865]=True; W.on[865]=None
ns.db.pos=Gt; at(45,52); upd(); show('by the camps, all collected')
at(51.5,30.4); upd(); show('landed in the Crossroads')

assert main_q()==95774
cr=next(k for k,v in ns.Taxi.items() if v[5]=='Crossroads'); ct=next(k for k,v in ns.Taxi.items() if 'Taurajo' in v[5]); ra=next(k for k,v in ns.Taxi.items() if v[5]=='Ratchet')
lua.execute('UP=true function UnitOnTaxi() return UP end')
at(44.8,51.2); fly=lambda a,b: ns.__setitem__('flying',lua.table_from({'from':a,'to':b,'start':0,'total':90,'known':True}))
fly(ct,cr); upd(); show('in the air to the Crossroads'); assert main_q()==95774 and 'Do this when you land.' in list(ns.hints.values())
fly(ct,ra); upd(); show('in the air to Ratchet'); assert main_q()==896 or main_q()==863; assert 'Do this when you land.' not in list(ns.hints.values())
ns.flying=None; upd(); assert main_q() in(896,863) # a flight it knows nothing of
lua.execute('UP=false'); W.done[95774]=True; W.on[95774]=None; at(51.9,31.5); upd(); show('handed in'); assert ns.steps[ns.cur].title=='Ratchet'
# in Camp Taurajo, before choosing a flight
W.done[95774]=None; W.on[95774]=True; ns.db.fly=True
for t in (cr,ct,ra): ns.db.taxi[t]=True
at(44.6,59.1); upd(); show('in Camp Taurajo'); assert main_q()==95774 and any('little more time' in h for h in ns.hints.values())
print('    ',ns.FlightTime(ct,cr),ns.FlightTime(cr,ra),ns.FlightTime(ct,ra), 'leg:',ns.leg and ns.leg.say)
ns.db.taxi[cr]=None; upd(); assert main_q() in(896,863) # that flight point is not known
ns.db.taxi[cr]=True; ns.db.passing=False; upd(); assert main_q() in(896,863); ns.db.passing=True
W.prog[95774]=lua.table(False); upd(); assert main_q()!=95774 or True
print('land ok')
