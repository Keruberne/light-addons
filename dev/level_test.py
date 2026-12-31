src=open('beside_test.py').read().split("for q in (844,869")[0].replace("'Tauren',13","'Tauren',19")
exec(src)
def show(h):
    print('==',h,'|',ns.cur and ns.steps[ns.cur].title,ns.cur); [print('    ',r.state,r.goal.k,r.goal.q,r.goal.text) for r in ns.rows.values()] if ns.cur else 0; print('    hints',list(ns.hints.values()))
title=lambda: ns.steps[ns.cur].title
Gt=next(i for i,s in ns.steps.items() if s.title=='The Great Cat Spirit')
for i in range(1,Gt):
    for r in ns.steps[i].values():
        if hasattr(r,'q') and r.q: W.done[r.q]=True
for q in (6129,6130): W.done[q]=True
for q in (896,863,865): W.done[q]=None; W.on[q]=True; W.lines[q]=1; W.prog[q]='all'
ns.db.pos=Gt-1; at(51.7,30.5); upd(); show('level 19 in the Crossroads'); assert title()=='Ratchet'
hs=list(ns.hints.values()); assert any('At level 20: The Great Cat Spirit' in h for h in hs) and not any('Thunder Bluff flight' in h or 'Crossroads flight' in h for h in hs)
# he had pressed Skip in the old version
W.level=19; ns.db.skip[Gt]=True; ns.db.later=None; ns.checked=None; upd(); assert not ns.db.skip[Gt] and ns.db.later[Gt]==20 and title()=='Ratchet'
at(62.9,38); upd(); show('in Ratchet')
W.level=20; g.fire('PLAYER_LEVEL_UP',20); upd(); show('20 while handing in'); assert any('Level 20 reached: finish here' in h for h in ns.hints.values()); assert title()=='Ratchet'
for q in (896,863,865): W.done[q]=True; W.on[q]=None
for q in (1069,891): on(q,4 if q==891 else 1)
upd(); show('handed in, 20'); assert title()=='The Great Cat Spirit'
at(51.7,30.5); upd(); assert title()=='The Great Cat Spirit'
at(62.9,38); upd(); ns.Skip(); show('rather later: Skip'); assert 'Northwatch' in title(); upd(); assert 'Northwatch' in title(); ns.Back(); show('Back'); print(title())
ns.db.skip[Gt]=None; ns.db.pos=Gt; ns.hold=None; upd(); assert title()=='The Great Cat Spirit'
for q in (98340,98405,98342,98739,98362): W.done[q]=True
upd(); show('back from Moonglade'); assert not title() in('The Great Cat Spirit','Moonglade') and 'Northwatch' in title()
# not reached at all by the end of the section: then it is said
W.level=19; ns.level=19; W.done[98340]=None; [W.done.__setitem__(q,None) for q in (98405,98342,98739,98362)]
for i,s in ns.steps.items():
    if i>Gt:
        for r in s.values():
            if hasattr(r,'q') and r.q and not(98340<=r.q<=98739): W.done[r.q]=True; W.on[r.q]=None
ns.db.pos=Gt; upd(); show('all else done, still 19')
assert title()=='The Great Cat Spirit' and any('Reach level' in r.goal.text and r.state=='info' for r in ns.rows.values())
print('level ok')
