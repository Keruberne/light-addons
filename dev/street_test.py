import re,math
src=open('pass_test.py').read().split("lua,g,W,ns=start('DRUID','Tauren',16)")[0]; exec(src)
lua,g,W,ns=start('DRUID','Tauren',22); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.books=False; ns.db.fly=False; W.c=1
lua.execute('function UnitOnTaxi() return false end')
def walk(city,start,target,outmap):
    """follows the arrow; -> points of the way, the texts"""
    global now
    x,y=start; now=None; T=lua.table(*target[1:]); T['c']=target[0]; T['map']=outmap; pts=[]; said=[]; n=0; above=False
    b=ns.F[city]
    while n<900:
        n+=1; up=None
        inside=b[5]<x<b[4] and b[3]<y<b[2]
        g.MAPNOW=city if inside and not above else OUT
        r=ns.Leg(x,y,target[0],T,now); leg=r[0] if isinstance(r,tuple) else r
        now=leg; t=(leg[1],leg[2]) if leg else (target[1],target[2])
        k=strip(leg.text) if leg else 'straight'
        if not said or said[-1][0]!=k: said.append((k,round(x),round(y),leg and leg.key))
        d=math.dist((x,y),t); pts.append((x,y))
        if not leg or not leg.street: break
        if d<7 and 'take the lift' in k: above=True # up or down: another map from there
        s=min(7,d); x+=(t[0]-x)/max(d,.01)*s; y+=(t[1]-y)/max(d,.01)*s
    L=sum(math.dist(a,b) for a,b in zip(pts,pts[1:])); return pts,said,L,n
OUT=1411
me=(1873.5,-4527.7); spl=(1,2300,-2550)
W.level=28; ns.level=28
p,s,L,n=walk(1454,me,spl,1440); print(len(p),round(L),[(a,b,c) for a,b,c,_ in s]); assert 'Way out of Orgrimmar / the west gate' in s[0][0] and 1300<L<1800 and n<900
# never through a wall: always close to a place the router walked
S=ns.Streets[1454]; N=[tuple(map(float,q.split(',')[:2])) for q in S[6][4].split(';')]
off=max(min(math.dist(a,q) for q in N) for a in p); print('farthest off the streets %.0f'%off); assert off<17
# at 22 the east of Ashenvale is for those who can sneak; the others go by the Barrens
def way_(cls,l):
    W['class']=cls; ns['class']=cls; W.level=l; ns.level=l; g.MAPNOW=1454; T=lua.table(2300,-2550); T['c']=1; T['map']=1440; r=ns.Leg(me[0],me[1],1,T,None); r=r if isinstance(r,tuple) else (r,None)
    print(cls,l,strip(r[0].under.text),'|',r[1]); return strip(r[0].under.text),r[1] or ''
for fly in (False,True):
    ns.db.fly=fly; ns.db.taxi=lua.table_from({23:True,25:True}); ns.db.taxiSeen=lua.table_from({1:True})
    if fly: ns['class']='MAGE'; ns.level=22; T=lua.table(2300,-2550); T['c']=1; T['map']=1440; r=ns.Leg(me[0],me[1],1,T,None); continue # only: no error
    t,s_=way_('DRUID',22); assert 'Ashenvale' in t and 'Prowl' in s_
    t,s_=way_('ROGUE',18); assert 'Ashenvale' in t and 'Stealth' in s_
    t,s_=way_('DRUID',18); assert 'Barrens' in t
    t,s_=way_('MAGE',22); assert 'Barrens' in t and not s_
    t,s_=way_('MAGE',28); assert 'Ashenvale' in t and not s_
# in a group everybody has to sneak
lua.execute('GR={} local uc,ul=UnitClass,UnitLevel function UnitExists(u) return GR[u]~=nil end function UnitClass(u) if GR[u] then return GR[u][1],GR[u][1] end return uc(u) end function UnitLevel(u) if GR[u] then return GR[u][2] end return ul(u) end')
ns.db.fly=False
g.GR.party1=lua.table('ROGUE',20); t,s_=way_('DRUID',22); assert 'Ashenvale' in t
g.GR.party2=lua.table('MAGE',20); t,s_=way_('DRUID',22); assert 'Barrens' in t and not s_
g.GR.party2=lua.table('DRUID',18); t,s_=way_('DRUID',22); assert 'Barrens' in t
g.GR=lua.table(); t,s_=way_('DRUID',22); assert 'Ashenvale' in t
ns.db.fly=False; W['class']='DRUID'; ns['class']='DRUID'; W.level=22; ns.level=22
# to the zeppelins or Durotar: the main gate
p,s,L,n=walk(1454,me,(1,1000,-4600),1411); print(round(L),[(a,b,c) for a,b,c,_ in s]); assert 'main gate' in s[0][0] and L<700
# inside the city, or switched off: no gate
g.MAPNOW=1454; T=lua.table(1700,-4400); T['c']=1; T['map']=1454; assert not (ns.Leg(me[0],me[1],1,T,None) or [None])[0]
# all over the city
import random; random.seed(3); ok=0; bad=[]
for q in random.sample(N[:],120):
    if not(1400<q[0]<2250 and -5050<q[1]<-3900): continue
    p,s,L,n=walk(1454,q,(1,1000,-4600),1411); ok+=n<900
    if n>=900: bad.append(q)
print('from',ok,'places out; stuck:',bad); assert not bad
# Thunder Bluff by the lifts, the Undercity
OUT=1412; lua.execute('Z=nil')
p,s,L,n=walk(1456,(-1200,20),(1,-2300,-400),1412); print(round(L),[(a,b,c) for a,b,c,_ in s][:6],n); assert any('take the lift' in a for a,_,_,_ in s) and n<900 and L<700
p,s,L,n=walk(1456,(-1200,20),(1,-300,-2600),1413); print(round(L),[(a,b,c) for a,b,c,_ in s][:6],n); assert n<900 and L<700
OUT=1420; W.c=0; p,s,L,n=walk(1458,(1595,240),(0,2270,290),1420); print(round(L),[(a,b,c) for a,b,c,_ in s][:8],n); assert n<900 and L<900 and any('take the lift' in a for a,_,_,_ in s)
lua.execute('local T={1000,-4600,c=1,map=1411} MAPNOW=1454 NS.Leg(1873,-4527,1,T) local t=os.clock() for i=1,300 do NS.Leg(1873+i/10,-4527,1,T) end MS=(os.clock()-t)/300*1000 collectgarbage() KB=collectgarbage("count")'); print('%.2f ms a look, %.0f KB'%(g.MS,g.KB))
print('street ok')
