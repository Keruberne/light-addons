from test import *
lua,g,W,ns=new('DRUID','Tauren',16); g.fire('PLAYER_LOGIN'); g.flush()
print('Dendrite',ns.StandAt('Dendrite Starblaze',1,8022,-2682),'| nobody:',ns.StandAt('Nobody At All',1,0,0),'| far:',ns.StandAt('Dendrite Starblaze',1,0,0))
assert ns.StandAt('Dendrite Starblaze',1,8022,-2682)==(8020,-2679,524.5,True) and ns.StandAt('Dendrite Starblaze',1,0,0)[0] is None and ns.StandAt('Nobody',1,0,0) is None
first=open('Pathlight/Stand.lua').read().split('[==[')[1].strip().split('\n')[0].split('\t'); c,x,y=first[1].split(',')[:3]; assert ns.StandAt(first[0],int(c),float(x),float(y))[0]==float(x),first
n=e=0
for id,G in ns.G.items() if ns.G else []: pass
ns.Open('class/druid-aquatic') if ns.G and ns.G['class/druid-aquatic'] else None
import re
ids=[k for k in re.findall(r'^G\["([^"]+)"\]',open('Pathlight/Routes.lua').read(),re.M) if 'aquatic' in k.lower() or 'druid' in k.lower()]; print(ids[:6])
for i in ids:
    ns.Open(i); g.flush()
    for s in ns.steps.values():
        for x in range(1,len(s)+1):
            q=s[x]
            if q and q.who=='Dendrite Starblaze' and ns.Points(q): w=ns.Points(q); n+=1; assert (w[1],w[2],w.z,w.up)==(8020,-2679,524.5,True)
print('goals at Dendrite',n); assert n
lua.execute('local a=collectgarbage("count") local t=os.clock() for i=1,2000 do NS.StandAt("Zengu",0,-948,-3524) end TM=(os.clock()-t)/2000*1e3'); print('one look-up %.3f ms'%g.TM)
# what stands under the arrow
def at(c,x,y): W.c,W.x,W.y=c,x,y
at(1,8030,-2690); ns.db.hearth=False; ns.Refresh(); lua.execute('for i=1,30 do PathlightArrow.onOnUpdate(PathlightArrow,.1) end for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v end end'); 
import re as r2
sec=open('Pathlight/Routes.lua').read().split('G["class/druid/aquatic-form"]')[1].split(']==]')[0]; q=int(r2.search(r'^T\t(\d+)\t[^\n]*Dendrite',sec,r2.M)[1])
W.on[q]=True; W.prog[q]='all'; ns.Open('class/druid/aquatic-form'); g.fire('QUEST_LOG_UPDATE'); g.flush(); ns.db.glade=False; ns.Refresh()
lua.execute('for i=1,30 do PathlightArrow.onOnUpdate(PathlightArrow,.1) end'); print(repr(g.DE.text)); assert 'Dendrite Starblaze |cff7fd4ff(higher up)|r' in g.DE.text
print('stand ok')
