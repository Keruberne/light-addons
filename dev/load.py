import lupa.lua51 as L
A='/home/claude/src/polestar/addon/'
lua=L.LuaRuntime(unpack_returned_tuples=True)
G={}
lua.globals().py_reg=lambda t: G.__setitem__(t.id,t)
lua.execute('Polestar={RegisterGuide=function(t) py_reg(t) end, RegisterMapFrames=function(t) FR=t end}; setmetatable(Polestar,{__index=function() return function(f) if type(f)=="function" then f() end end end})')
for f in ['Polestar_Guides_Horde/Guides.lua','Polestar_Guides/Guides.lua','Polestar_Guides/MapFrames.lua']: lua.execute(open(A+f,encoding='utf8').read())
ld=lua.eval('function(s) return loadstring(s)() end')
istab=lambda v: L.lua_type(v)=='table'
def py(v):
    if not istab(v): return v
    ks=list(v.keys())
    if ks==list(range(1,len(ks)+1)): return [py(v[k]) for k in ks]
    return {k:py(v[k]) for k in ks}
def steps(g):
    s=ld(g.stepsSrc) if g.stepsSrc else g.steps
    if L.lua_type(s)=='function': s=s()
    return py(s)
FR=py(lua.globals().FR.era)
