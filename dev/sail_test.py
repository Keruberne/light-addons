"""One ride, then the countdown: against ships that sail their real rounds."""
import math,random,test
from test import *
test.MOCK+='''
SPEED=0 FALL=false function GetUnitSpeed() return SPEED end function IsFalling() return FALL end
EPOCH=1798580000.37 function GetServerTime() return math.floor(EPOCH+W.now) end
RESET=200000 C_DateAndTime={GetSecondsUntilWeeklyReset=function() return RESET-W.now end}
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''
R={'Frezza':(356.284,1331,-4649.6,1,2064,288.6,0,130.0),'Snurk Bucksquick':(303.463,1354,-4642.7,1,-12441.2,215.2,0,88.0),'Hin Denburg':(333.044,2054.7,241.6,0,-12417.8,208.2,0,101.0)}
PH={'Frezza':77.7,'Snurk Bucksquick':200.1,'Hin Denburg':31.4}
def ship(n,t): # 0..60 docked at A, trip, docked at B, trip back; the middle of a trip is a jump
    cyc,ax,ay,ac,bx,by,bc,trip=R[n]; p=(t-PH[n])%cyc; back=cyc-120-trip
    def path(x0,y0,c0,x1,y1,c1,T,s):
        v=12.0; acc=4.0; d=lambda q: v*q*q/(2*acc) if q<acc else v*(q-acc/2)
        far=abs(x0-x1)>3000 or c0!=c1
        return (x0+8+d(s),y0,c0) if s<T/2 else (x1+8+d(T-s),y1,c1)
    if p<60: return ax+8,ay,ac
    if p<60+trip: return path(ax,ay,ac,bx,by,bc,trip,p-60)
    if p<120+trip: return bx+8,by,bc
    return path(bx,by,bc,ax,ay,ac,back,p-120-trip)
def left(n,side,t): # the truth: seconds until it leaves
    cyc=R[n][0]; e=60 if side==2 else 120+R[n][7]; return (PH[n]+e-t)%cyc or cyc
def mk():
    global lua,g,W,ns,L
    lua,g,W,ns=start('DRUID','Tauren',20); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; W.now=1000.0; g.EPOCH=1798580000.37
def step(dt=0.25): W.now+=dt; return ns.SailWatch()
def ride(n,side,walk=False,jump=False,wander=False):
    a=R[n]; d=(a[1],a[2],a[3]) if side==2 else (a[4],a[5],a[6]); e=(a[4],a[5],a[6]) if side==2 else (a[1],a[2],a[3])
    W.x,W.y,W.c=d; g.SPEED=0
    while not(5<left(n,side,W.now)<40): step(1)
    g.SPEED=7; 
    for i in range(4): W.x+=2; step()
    g.SPEED=0; t=0
    while True:
        x,y,c=ship(n,W.now); nxt=left(n,side,W.now)
        W.x,W.y,W.c=x,y+(math.sin(W.now)*4 if walk else 0),c; g.SPEED=2.5 if walk else 0
        prev=c; step(); t+=0.25
        if jump and c==e[2] and math.hypot(x-e[0],y-e[1])<250 and t>60: g.SPEED=0; g.FALL=True; [step() for _ in range(8)]; g.FALL=False; g.SPEED=4.7; [step() for _ in range(120)]; g.SPEED=0; W.x,W.y=e[0]+30,e[1]; [step() for _ in range(40)]; break
        if t>60 and c==e[2] and math.hypot(x-e[0]-8,y-e[1])<0.01: 
            [step() for _ in range(12)]; break
def err(n,side):
    v=ns.Sails(n,side); 
    if v is None: return None
    q,guess=v; tr=left(n,side,W.now); d=(q-tr+R[n][0]/2)%R[n][0]-R[n][0]/2; return round(d,2),bool(guess)
for n in R:
    for s in (2,3):
        mk(); assert err(n,s) is None; ride(n,s); a=[err(n,2),err(n,3)]; W.now+=86400*2; b=[err(n,2),err(n,3)]
        print('%-17s from side %d: off by'%(n,s-1),a,'two days on',b); assert all(abs(q[0])<1.6 and not q[1] for q in a+b); assert all(err(o,2) is None for o in R if o!=n)
mk(); ride('Snurk Bucksquick',2,jump=True); a=[err('Snurk Bucksquick',2),err('Snurk Bucksquick',3)]; print('jumped off before the tower:',a); assert abs(a[0][0])<1.6 and a[1][1]
mk(); ride('Frezza',2,walk=True); print('walking about on deck:',err('Frezza',2)); assert err('Frezza',2) is None
import re
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
def look():
    g.F(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="dist" then DI=v end end'); return strip(g.DE.text),strip(g.DI.text)
# the arrow text
mk(); ride('Frezza',2)
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; g.BAG[2459]=3; ns.Open('miscellaneous/cozy-sleeping-bag'); W.c,W.x,W.y=1,1331-100,-4649.6; g.F(130)
seen=set()
for i in range(400):
    W.now+=1; g.F(40); t=strip(look()[0]) if 'strip' in globals() else look()[0]; seen.add(re.sub(r'\d+:\d\d','m:ss',t))
print(look()); print(seen); assert any('comes in m:ss' in x for x in seen) and any('here, leaves in m:ss' in x for x in seen)
ns.db.sailTime=False; g.F(130); assert 'comes' not in look()[0] and 'leaves' not in look()[0]; ns.db.sailTime=True
# after the weekly restart it is forgotten
W.now=210000; g.RESET=210000+604800-9000; assert err('Frezza',2) is None; print('sail ok')
