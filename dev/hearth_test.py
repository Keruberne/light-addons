exec(open('fly_test.py').read().split("lua,g,W,ns=start")[0].replace("import re,test","import re,test\n"))
test.MOCK+='''
BIND="Hammerfall" function GetBindLocation() return BIND end CDS,CDL=0,0 C_Container={GetItemCooldown=function() return CDS,CDL end} BAG[6948]=1
C_Item=nil ATTR={} local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) if n=="PathlightItemButton" then f.SetAttribute=function(s,k,v) ATTR[k]=v end end return f end'''
lua,g,W,ns=start('WARLOCK','Orc',27); ns.db.paths=False
import math
camp=None; ns.Open('miscellaneous/cozy-sleeping-bag')
for s in ns.steps.values():
    for k,x in s.items():
        if isinstance(k,int) and x.k=='T' and x.who=='Messenger Bag': camp=ns.Points(x); eagle=x.q
        if isinstance(k,int) and x.k=='W' and 'Fallen cart' in x.text: cart=ns.Points(x)
        if isinstance(k,int) and x.k=='T' and x.who=='Carved Figurine': dam=ns.Points(x)
d=lambda a,b,c,e: math.hypot(a-c,b-e)*.9144
for n in('Hammerfall','Tarren Mill'):
    i=ns.Inns[n]; print(n,'to the cart %.0f m, to the camp %.0f m'%(d(i[2],i[3],cart[1],cart[2]),d(i[2],i[3],camp[1],camp[2])))
print('dam to camp %.0f m'%d(dam[1],dam[2],camp[1],camp[2]))
for s in ns.steps.values():
    for k,x in s.items():
        if isinstance(k,int) and x.k in'AT' and x.q!=eagle: W.done[x.q]=True
        if isinstance(k,int) and x.who=='Hastily Rolled-Up Satchel': last=x.q
W.done[last]=None
for s in ns.steps.values():
    for k,x in s.items():
        if isinstance(k,int) and x.k=='A' and x.text=='This Must Be The Place': W.done[x.q]=None
W.on[eagle]=True; W.prog[eagle]='all'; W.c,W.x,W.y=dam.c,dam[1],dam[2]; ns.db.pos=1; ns.Refresh()
r=look(); print('after the dam, bound at Hammerfall:',r); assert 'Hammerfall' in r[2] and g.ATTR.item=='item:6948' and g.PathlightItemButton.shown
g.CDS,g.CDL=1000,3600; r=look(); print('on cooldown:',r); assert 'Hearth' not in (r[2] or '') and not g.PathlightItemButton.shown
g.CDS,g.CDL=0,0; g.BIND='Tarren Mill'; r=look(); print('bound at Tarren Mill:',r[2]); g.BIND='Orgrimmar'; r=look(); print('bound at Orgrimmar:',r[2]); assert 'Hearth' not in (r[2] or '')
g.BIND='Hammerfall'; look(); i=ns.Inns['Hammerfall']; W.x,W.y=i[2],i[3]; r=look(); print('landed:',r); assert 'Hearth' not in (r[2] or '') and not g.PathlightItemButton.shown
ns.db.hearth=False; W.x,W.y=dam[1],dam[2]; assert 'Hearth' not in (look()[2] or '')
# mass hand-in: many finished quests for the Crossroads, player at Ratchet or south of Taurajo
lua,g,W,ns=start('WARLOCK','Orc',21); ns.db.paths=False; g.BIND='The Crossroads'
for q in (899,4921): W.on[q]=True; W.prog[q]='all'; W.lines[q]=0
ns.Scan(); 
for dist in (300,700,1000,1500,2500):
    lua.execute('W.c,W.x,W.y=1,-406.9-%d,-2645.4'%dist); print('  two hand-ins, %d m away:'%(dist*.9144),look()[2])
W.on[899]=None; ns.Refresh()
for dist in (1000,1500,2500):
    lua.execute('W.c,W.x,W.y=1,-406.9-%d,-2645.4'%dist); print('  one hand-in, %d m away:'%(dist*.9144),look()[2])
