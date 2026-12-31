import lupa.lua51 as L, collections, sys
A='/home/claude/src/polestar/addon/'
lua=L.LuaRuntime(unpack_returned_tuples=True)
G=[]
lua.globals().py_reg=lambda t: G.append(t)
lua.execute('Polestar={RegisterGuide=function(t) py_reg(t) end, RegisterLegs=function() end, RegisterPack=function() end, RegisterMapFrames=function(t) FR=t end}; setmetatable(Polestar,{__index=function() return function(f) if type(f)=="function" then f() end end end})')
for f in sys.argv[1:]:
    s=open(A+f,encoding='utf8').read(); print(f, s[-600:]); lua.execute(s)
print(len(G))
gc=collections.Counter(); keys=collections.Counter(); sk=collections.Counter(); wk=collections.Counter()
ld=lua.eval('function(s) return loadstring(s)() end')
for g in G:
    if g.category and g.category not in('Leveling','Class'): continue
    st=ld(g.stepsSrc) if g.stepsSrc else g.steps
    print(g.id,g.category,g.faction,g.minLevel,g.maxLevel,g.next, list(g.races.values()) if g.races else '', list(g.classes.values()) if g.classes else '',len(st))
    for s in st.values():
        for k in s: sk[k]+=1
        if s.when:
            for w in s.when.values(): wk[str(dict(w.items()) if hasattr(w,'items') else w)[:70]]+=1
        for o in s.goals.values():
            gc[o.t]+=1
            for k in o: keys[o.t+'.'+k]+=1
print(gc);print(sk);print(wk.most_common(60));print(sorted(keys.items(),key=lambda x:-x[1])[:150])
