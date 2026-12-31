exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
W.done[3921]=True; W.level=18; ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Ignition'); on(858,1); at(56.2,8.3); upd()
g.G1=main(); p=lua.eval('(function() local p=NS.Points(G1) return {p[1],p[2],p.z,p.up} end)()'); print(main().text,list(p.values())); assert list(p.values())==[1033,-3079,105.1,True]
lua.execute('for _,f in ipairs(frames) do if f.text and tostring(f.text):find("Lugwizzle") then L=(L or "")..f.text.." # " end end')
lua.execute('for i=1,30 do PathlightArrow.onOnUpdate(PathlightArrow,.1) end T="" for i=1,80 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="goalText" then T=v end if n=="dest" then T2=v.text end end'); print(repr(g.T),repr(g.T2)); assert 'higher up' in (g.T or '')+(g.T2 or '')
assert 'take the ramp' in ns.steps[ns.db.pos].note; print('rig ok')
