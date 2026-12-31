from test import *
import re
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
def run(title,cls,race,lvl,quests,db=None):
    lua,g,W,ns=new(cls,race,lvl,db)
    for q,(n,prog) in quests.items():
        W.on[q]=True; W.lines[q]=n; W.prog[q]=prog if prog=='all' else lua.table_from({i:True for i in prog})
    g.fire('PLAYER_LOGIN'); g.flush()
    print('\n##',title); [print('  ',strip(x)) for x in g.SAY.values()]
    print('   ->',ns.db.id,ns.cur,strip(ns.steps[ns.cur].title))
    for x in ns.rows.values(): print('     ',x.state,x.goal.k,x.goal.text)
    return lua,g,W,ns
# the screenshot: Orc warlock 21, Thork's level 12 quest at 0/8 0/8 1/3, place saved by the old version
r=run('screenshot','WARLOCK','Orc',21,{871:(3,[])},{'id':'horde/02-the-barrens','pos':13})
assert 871 not in [x.goal.q for x in r[3].rows.values() if x.state=='open']
r=run('mixed log','WARLOCK','Orc',21,{871:(3,[]),899:(1,[]),4921:(0,'all'),905:(1,[]),555555:(1,[])})
assert any(x.goal.q in(899,4921,905) for x in r[3].rows.values())
r[1].SAY=r[0].table(); r[1].SlashCmdList.PATHLIGHT('quests'); [print('   ',strip(x)) for x in r[1].SAY.values()]
r=run('grey ready','WARLOCK','Orc',21,{871:(0,'all')})
r=run('empty log','WARLOCK','Orc',21,{})
r=run('hunter 23, Hillsbrad quests','HUNTER','Tauren',23,{527:(2,[]),549:(2,[])})
# never sent to grey work at any level, whatever is in the log
import random
random.seed(1); lua,g,W,ns=start('WARLOCK','Orc',10); allq=[q for q in ns.Q]
for t in range(400):
    l=random.randint(6,58); lua,g,W,ns=lua,g,W,ns
    W.level=l; ns.level=l; W.on=lua.table(); W.prog=lua.table(); W.done=lua.table(); W.lines=lua.table()
    for q in random.sample([q for q in allq if abs(ns.Q[q]-l)<14],12): W.on[q]=True; W.lines[q]=random.randint(0,3); W.prog[q]='all' if W.lines[q]==0 or random.random()<.3 else lua.table()
    ns.Scan()
    if ns.cur:
        for x in ns.rows.values():
            if x.state=='open' and not x.goal['class']: assert not ns.grey(x.goal.q),(l,x.goal.text)
print('\n400 random logs: never sent to a grey quest')
