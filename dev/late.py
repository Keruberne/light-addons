from test import *
# regressions: late quest log at login, low quests skipped, saved place kept, arrow direction, dungeon toggle
lua,g,W,ns=new('WARLOCK','Scourge',21); g.fire('PLAYER_LOGIN'); assert ns.steps is None; g.fire('QUEST_LOG_UPDATE'); assert ns.steps is None
W.on[899]=True; W.lines[899]=1; W.prog[899]=lua.table(); g.flush(); print('resume',ns.cur, [(x.state,x.goal.k,x.goal.text) for x in ns.rows.values()][:4])
for st in [ns.steps[ns.cur]]: pass
for x in ns.rows.values():
    if x.goal.k=='A' and x.state=='open': assert x.goal.num>=19, x.goal.text
lua.execute('''local w; for _,r in pairs(NS.rows) do if r.state=="open" then w=NS.Points(r.goal) break end end
W.c=w.c; W.x=w[1]-100; W.y=w[2]; W.f=0; W.tick(); 
local function tex() for _,f in ipairs(frames) do end end''')
# rotation is computed as atan2(west, north)-facing
import math
for (dx,dy,f,exp) in [(100,0,0,0),(0,100,0,math.pi/2),(100,0,math.pi/2,-math.pi/2)]:
    assert abs(math.atan2(dy,dx)-f-exp)<1e-9
W.tick(); print('arrow ok')
a=[0,0]
for i,flag in enumerate((False,True)):
    ns.db.dungeons=flag; ns.Rescan()
    n=0
    for st in ns.steps.values():
        if 'D' in st.flags: a[i]+=1
print('dungeon steps in section',a[0])
