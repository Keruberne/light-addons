exec(open('fly_test.py').read().split("lua,g,W,ns=start")[0])
import re
s=open('Pathlight/Routes.lua',encoding='utf8').read(); print('Alliance leftovers:',len(re.findall(r'Alliance:|for Alliance',s)))
# flight path pick-up
lua,g,W,ns=start('WARLOCK','Orc',21)
for q in (1507,1508,65601,1509,1510): W.done[q]=True
W.on[1511]=True; W.prog[1511]='all'; ns.Open('class/warlock/incubus-horde')
g.LEARN(23,25); assert ns.db.taxi[25]
lua.execute('AT(77) W.x=W.x+500'); assert ns.travel is None or 'New' not in ns.travel; print('500 yd:',look())
lua.execute('W.x=W.x-300'); r=look(); print('200 yd:',r); assert 'New flight path' in r[2]
ns.Skip(); r=look(); print('skipped:',r[0]); assert 'New' not in (r[2] or '')
lua.execute('AT(80) W.x=W.x+100'); r=look(); assert 'Ratchet' in r[0]; g.ERR_NEWTAXIPATH='New flight path discovered!'; lua.execute('AT(80)'); g.fire('UI_INFO_MESSAGE',1,'x'); lua.execute('for _,f in ipairs(frames) do if f.ev and f.ev.UI_INFO_MESSAGE then f.onOnEvent(f,"UI_INFO_MESSAGE",1,ERR_NEWTAXIPATH) end end'); r=look(); print('taken:',r); assert ns.db.taxi[80]
# specials
from sim import play
def run(id,c,r,l):
    lua,g,W,ns=start(c,r,l); ns.Choose(id); out=[]
    for i in range(400):
        if not ns.cur: break
        x=next(x for x in ns.rows.values() if x.state=='open'); q=x.goal.q
        if not out or out[-1]!=strip(ns.steps[ns.cur].title): out.append(strip(ns.steps[ns.cur].title))
        if x.goal.k=='A':
            W.on[q]=True; m=max([y.num or 0 for st in ns.steps.values() for k,y in st.items() if isinstance(k,int) and y.k=='O' and y.q==q]+[0]); W.lines[q]=m; W.prog[q]='all' if not m else lua.table(); g.fire('QUEST_ACCEPTED',q)
        elif x.goal.k=='O': W.prog[q]='all'; g.fire('QUEST_LOG_UPDATE')
        else: W.on[q]=None; W.done[q]=True; g.fire('QUEST_TURNED_IN',q)
        g.flush()
    print('##',id,'finished' if not ns.cur else 'STUCK',len(out),out[:9])
for a in [('miscellaneous/cozy-sleeping-bag','WARLOCK','Orc',21),('miscellaneous/stalk-with-the-earthmother','DRUID','Tauren',10),('events/winter-veil','WARLOCK','Orc',21)]: run(*a)
lua,g,W,ns=start('WARLOCK','Orc',21); ns.Choose('miscellaneous/cozy-sleeping-bag')

