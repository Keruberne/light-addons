"""In which order to take the talents of the druid's "bear and cat" plan (EXTRA in live.py).
The talents themselves are the published hybrid (Method, November 2026: with Lacerate, Primal Bite, Feral Instinct, Thick Hide,
without Furor and Shredding Attacks). No guide gives the order for levelling: this tries orders and keeps the one that is strongest
over all levels from 10 to 60. A small sum, not a simulation of fights: (cat damage, bear damage, bear toughness) in per cent a point.
Published numbers where there are any, times the share of the damage they touch; * is our own estimate.
Furor, Shredding Attacks and Shifting Power count as nothing here, so the pure cat is better than this sum says."""
import random,math,sys
from live import live
G={ # a point: cat damage, bear damage, bear toughness
'Ferocity':(2,2,0),          # a point less Energy or Rage for Claw, Rake, Maul, Swipe
'Feral Swiftness':(1,0,2),   # 2% dodge; 15% faster as a cat*
'Savage Fury':(3,3,0),       # 5% on abilities, about 60% of the damage*
'Sharpened Claws':(2.6,2.6,0),# 3% crit
'Predatory Strikes':(2,2,0), # attack power by level*
'Blood Frenzy':(2,2,0),      # a second combo point, 5 Rage on a crit*
'Feral Charge':(3,1,0),      # less walking between enemies*
'Lacerate':(0,10,0),         # *
'Leader of the Pack':(2.6,2.6,0),'Natural Instinct':(1.8,1.8,0), # 3% crit; 10% on the crits
'Rend and Tear':(2.4,1.8,0), # 3% on bleeding enemies; as a bear only with Lacerate
'Primal Bite':(0,8,0),       # *
'Thick Hide':(0,0,1.9),      # one armour a level in front of the form's own factor: about 1.9% less damage at level 24
'Feral Instinct':(0,2.5,0),  # 10% on Swipe, a quarter of the damage*
'Heart of the Wild':(.8,0,3),# 2% Strength, 4% Stamina
'Naturalist':(2,2,0),'Genesis':(.6,.4,0),"Nature's Reach":(2,2,0),"Nature's Majesty":(1.8,1.8,0)}
WANT={'Ferocity':5,'Feral Swiftness':2,'Savage Fury':2,'Sharpened Claws':2,'Predatory Strikes':3,'Blood Frenzy':1,'Feral Charge':1,'Lacerate':1,
'Leader of the Pack':1,'Natural Instinct':2,'Rend and Tear':5,'Primal Bite':1,'Thick Hide':3,'Feral Instinct':3,'Heart of the Wild':5,'Naturalist':5,'Genesis':5,"Nature's Reach":2,"Nature's Majesty":2}
_,T=live('DRUID')
def ok(o):
    col={1:0,2:0,3:0}; h={}
    for n in o:
        t=T[n]
        if col[t['tree']]<5*(t['row']-1) or t['pre'] and not any(h.get(p,0)>=T[p]['max'] for p in t['pre']): return False
        col[t['tree']]+=1; h[n]=h.get(n,0)+1
    return True
def power(h):
    c=b=t=1
    for n,k in h.items():
        x,y,z=G.get(n,(0,0,0))
        if n=='Rend and Tear' and not h.get('Lacerate'): y=0
        c*=1+x*k/100; b*=1+y*k/100; t*=1+z*k/100
    return c,b,t
def score(h,w=.5):
    c,b,t=power(h); return w*math.log(c)+(1-w)*(math.log(b)+math.log(t))/2
def area(o,w=.5):
    h={}; s=0
    for n in o: h[n]=h.get(n,0)+1; s+=score(h,w)
    return s
def best(w=.5,seed=1,steps=40000):
    R=random.Random(seed); o=[n for l in START.split(', ') for n in [l.rsplit(' ',1)[0]]*int(l.rsplit(' ',1)[1])]
    assert ok(o) and all(o.count(n)==k for n,k in WANT.items()) and len(o)==51
    cur=area(o,w); top,to=cur,o[:]
    for i in range(steps):
        p=o[:]; a=R.randrange(7,51); x=p.pop(a); p.insert(R.randrange(7,51),x)
        if p==o or not ok(p): continue
        v=area(p,w)
        if v>cur or R.random()<math.exp((v-cur)/(.02*(1-i/steps)+1e-6)): o,cur=p,v
        if cur>top: top,to=cur,o[:]
    return top,to
START="Ferocity 5, Feral Swiftness 2, Feral Instinct 3, Thick Hide 3, Savage Fury 2, Sharpened Claws 2, Feral Charge 1, Predatory Strikes 3, Lacerate 1, Blood Frenzy 1, Leader of the Pack 1, Natural Instinct 2, Rend and Tear 5, Primal Bite 1, Heart of the Wild 5, Naturalist 5, Genesis 5, Nature's Reach 2, Nature's Majesty 2"
def short(o):
    r=[]
    for n in o:
        if r and r[-1][0]==n: r[-1][1]+=1
        else: r.append([n,1])
    return ', '.join('%s %d'%tuple(x) for x in r)
def at(line,k): # a plan of live.py, after k points
    h={}
    for x in line.split(', '):
        n,to=x.rsplit(' ',1)
        while h.get(n,0)<int(to) and sum(h.values())<k: h[n]=h.get(n,0)+1
    return h
if __name__=='__main__':
    for w in(.35,.5,.65): v,o=max(best(w,s) for s in(1,2,3)); print(w,round(v,3),short(o))
    import live as L
    for name,line in(('cat',L.NEW['DRUID','feral']),('bear',next(x[3] for x in L.EXTRA['DRUID'] if x[0]=='bear')),*((x[0],x[3]) for x in L.EXTRA['DRUID'] if x[0]=='both')):
        for lv in(23,30,40,60): print(name,lv,['%+.0f%%'%(100*x-100) for x in power(at(line,lv-9))])
