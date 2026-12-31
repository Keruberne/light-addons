from test import *
# play a character through every section
def play(cls,race,level=1,maxsteps=9000,xp=None):
    lua,g,W,ns=start(cls,race,level)
    for q in(): pass
    done=collections.Counter(); secs=[]; low=0; lastsec=None; stuck=0
    # objective lines per quest from the data
    for i in range(maxsteps):
        sid=ns.db.id
        if sid!=lastsec: secs.append((sid,W.level)); lastsec=sid
        if not ns.cur:
            n=ns.G[sid].n
            if not n: break
            W.level=max(W.level,ns.G[sid].b); ns.level=W.level
            ns.Open(n); continue
        r=next(x for x in ns.rows.values() if x.state=='open' and not x.along and not x.wait); o=r.goal; q=o.q
        if o.k=='A':
            assert not W.on[q] and not W.done[q]
            if o.num and W.level-o.num>5 and not o['class']: raise Exception('low quest %s at %d'%(o.text,W.level))
            W.on[q]=True; W.prog[q]=lua.table(); 
            # lines: highest objective index among steps for this quest
            m=0
            for st in ns.steps.values():
                for k,x in st.items():
                    if isinstance(k,int) and x.k=='O' and x.q==q: m=max(m,x.num or 1)
            if m: W.lines[q]=m
            else: W.prog[q]='all'
            g.fire('QUEST_ACCEPTED',q)
        elif o.k=='C':
            g.BAG[o.item]=99; g.fire('BAG_UPDATE_DELAYED')
        elif o.k=='O':
            if o.num: W.prog[q][o.num]=True
            else: W.prog[q]='all'
            g.fire('QUEST_LOG_UPDATE')
        else:
            W.on[q]=None; 
            if i%3: W.done[q]=True   # sometimes the server flag lags
            g.fire('QUEST_TURNED_IN',q); g.flush(); W.done[q]=True
            done['turnin']+=1
        done[o.k]+=1; g.flush()
        # levels follow the section
        G_=ns.G[sid]; prog=(ns.cur or len(ns.steps))/max(1,len(ns.steps))
        nl=max(W.level,int(G_.a+(G_.b-G_.a)*prog))
        if nl>W.level: W.level=nl; g.fire('PLAYER_LEVEL_UP',nl); g.flush()
        pass
    left=[q for q in W.on]
    return done,secs,W.level,len(left),i
for c,r in [('DRUID','Tauren'),('WARLOCK','Scourge'),('HUNTER','Tauren'),('SHAMAN','Orc'),('ROGUE','Troll'),('DRUID','Skyborne')]:
    t=time.time(); d,s,l,left,i=play(c,r); print(c,r,dict(d),'end level',l,'unfinished in log',left,'iters',i,'sections',len(s),'%.1fs'%(time.time()-t))
