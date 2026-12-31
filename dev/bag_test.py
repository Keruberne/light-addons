exec(open('hearth_test.py').read().split("\nlua,g,W,ns=start")[0])
lua,g,W,ns=start('WARLOCK','Orc',27); ns.db.paths=False; g.BIND='Orgrimmar'; ns.Choose('miscellaneous/cozy-sleeping-bag')
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; ns.db.pos=1; ns.Refresh()
lua.execute('AT(11)'); ns.db.taxi=lua.table_from({11:True,13:True,17:True}); r=look(); print(strip(ns.steps[ns.cur].title),'|',strip(g.BODY.text)[:150]); print(r); assert 'Hammerfall' in r[0]
lua.execute('local i=NS.Inns.Hammerfall W.x,W.y=i[2]+20,i[3]'); r=look(); print(r); assert 'Innkeeper Adegwa' in r[0]
g.BIND='Hammerfall'; g.fire('HEARTHSTONE_BOUND'); g.flush(); print('bound ->',strip(ns.steps[ns.cur].title)); assert ns.steps[ns.cur].title=='Into Loch Modan'
[ns.Reached() for _ in range(3)]; assert 'dam' in ns.steps[ns.cur].title
lua.execute('local w; for _,r in pairs(NS.rows) do if r.goal.k=="T" then w=NS.Points(r.goal) end end DAM=w W.c,W.x,W.y=1,1000,900'); r=look(); print('stone kept before the dam:',r[2]); assert 'Hearth' not in (r[2] or '')
W.on[79974]=None; W.done[79974]=True; W.on[79975]=True; W.prog[79975]='all'; lua.execute('W.c,W.x,W.y=0,DAM[1],DAM[2]'); ns.Refresh(); r=look(); print(strip(ns.steps[ns.cur].title),r); assert 'Hammerfall' in r[2] and g.ATTR.item=='item:6948'
# skipped: goes on to the dam
lua,g,W,ns=start('WARLOCK','Orc',27); g.BIND='Orgrimmar'; ns.Choose('miscellaneous/cozy-sleeping-bag')
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; ns.db.pos=1; ns.Refresh(); ns.picking=None; ns.Skip(); assert ns.steps[ns.cur].title=='Into Loch Modan'; print('skip ok')
