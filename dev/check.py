from test import *
import re,glob,os
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
def show(c,r,l,**k):
    lua,g,W,ns=start(c,r,l,**k)
    body=[f.text for f in []]
    print('\n##',c,r,l,'->',ns.db.id,'step',ns.cur,'of',len(ns.steps), '|',strip(ns.steps[ns.cur].title) if ns.cur else None)
    for h in ns.hints.values(): print('  >',h)
    for x in ns.rows.values(): print('  ',x.state,x.goal.k,x.goal.num,x.goal.text,'|',x.goal.who)
    return lua,g,W,ns
for a in [('WARLOCK','Scourge',21),('HUNTER','Tauren',23),('DRUID','Tauren',1)]: r=show(*a)
lua,g,W,ns=r
# UI interactions
for cmd in ['arrow','arrow','tips','dungeons','dungeons','group','group','low 3','low x','rescan','level','help','','','memory']: g.SlashCmdList.PATHLIGHT(cmd); 
ns.ToggleMenu(); ns.ToggleMenu(); ns.ToggleMenu(); ns.Skip(); a=ns.cur; ns.Skip(); ns.Back(); assert ns.cur==a; ns.Back()
for id in ns.G: 
    ns.Open(id)
# points
bad=0;n=0
for id in ns.G:
    ns.Open(id)
    for st in ns.steps.values():
        for k,x in st.items():
            if isinstance(k,int) and x.k!='N':
                n+=1; w=ns.Points(x)
                if not w or not w[1]: bad+=1; miss=(id,x.k,x.text,x.mapf)
print('quest goals',n,'without a place',bad, miss if bad else '')
# arrow: target due north (+x) facing north => rot 0; due west => +90deg
lua.execute('''NS.Open("horde/02-the-barrens")''')
w=None
for f in g.frames.values(): pass
# alliance + unknown
l2=new('DRUID','NightElf',5); l2[1].W.faction='Alliance'; l2[1].fire('PLAYER_LOGIN'); l2[1].flush(); print(l2[1].W.said); l2[1].SlashCmdList.PATHLIGHT('level')
# idle cost
lua,g,W,ns=start('WARLOCK','Scourge',21)
W.calls=0; import time
lua.execute('''local t=os.clock(); for i=1,20000 do W.x=W.x+1; if W.tick then W.tick() end end TM=(os.clock()-t)/20000*1e6
t=os.clock(); for i=1,2000 do W.tick() end TI=(os.clock()-t)/2000*1e6
W.calls=0; t=os.clock(); for i=1,500 do NS.Refresh() end TR=(os.clock()-t)/500*1e6; CR=W.calls/500''')
print('tick moving %.1f us, still %.1f us, refresh %.0f us with %d quest calls'%(g.TM,g.TI,g.TR,g.CR))
lua.execute('collectgarbage() collectgarbage()'); full=lua.eval('collectgarbage("count")')
L0=L.LuaRuntime(); L0.execute(MOCK); L0.execute('collectgarbage()'); b=L0.eval('collectgarbage("count")')
print('Pathlight running: %.2f MB'%((full-b)/1024))
# Polestar: compiled code + data, chunks held but never run (a floor)
A='/home/claude/src/polestar/addon/'
def floor(dirs):
    lu=L.LuaRuntime(); lu.execute('K={}'); f=lu.eval('function(s) local c,e=loadstring(s) if c then K[#K+1]=c end return e end')
    tot=0
    for d in dirs:
        for p in glob.glob(A+d+'/**/*.lua',recursive=True):
            s=open(p,encoding='latin1',newline='').read(); tot+=len(s); e=f(s)
            if e: print('err',p,e)
    lu.execute('collectgarbage() collectgarbage()'); return tot/1e6, lu.eval('collectgarbage("count")')/1024
for d in (['Polestar'],['Polestar_Guides','Polestar_Guides_Horde'],['Polestar_Nav','Polestar_Nav_EK'],['Polestar_Nav_Kalimdor']): print(d,'source %.1f MB, compiled %.1f MB'%floor(d))
print('Pathlight source %.2f MB'%(sum(os.path.getsize(p) for p in glob.glob('Pathlight/*.lua'))/1e6))
