exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
txt=lambda: lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then return v.text end end end)()')
W.done[844]=True; W.done[871]=True; W.on[844]=None; W.on[871]=None
on(872,3); on(845)
ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='The Zhevra'); at(51.5,30.8); upd()
show('your screenshot'); assert main().q!=845 and main().q!=872 and 845 in al()
at(45.6,26.6); upd(); show('at the pools')
for q in (870,848,867,855,850): W.prog[q]='all'; W.done[q]=True; W.on[q]=None
upd(); show('zebras alone'); assert main().q==845
ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Samophlange')
for q in(894,900,901,902,845,869,1492): W.done[q]=True; W.on[q]=None
at(52,13); upd(); show('the group quest I took'); assert main().q==872 and '(group)' in txt(); print(txt()[:400])
ns.db.groupLog=False; upd(); assert not main() or main().q!=872; ns.db.groupLog=True
W.on[872]=None; upd(); assert not main() or not main().group; show('not taken: left out')
W.done[875]=True; W.done[877]=True; W.done[881]=True; W.done[899]=True; W.done[4921]=True; W.done[903]=True; on(872,3); fin(872); show('ready'); assert any(r.goal.k=='T' and r.goal.q==872 for r in ns.rows.values())
W.on[872]=None; W.done[872]=None; W.on[5041]=None
ns.Scan(); print('group ok')
