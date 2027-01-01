"""The help: opened by a button only, shows what is on, and every text has its Swedish."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']
lua,g,ns,fire=mk('DRUID',22,T['I'],{7:900010},('Staves',))
run=lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Lootlight",NS) end')
g.C_AddOns=None
for n in('Marks','Help'):
    if not getattr(ns,'TINT' if n=='Marks' else 'ToggleHelp'): run(open(f'Lootlight/{n}.lua').read(),'@'+n)
assert not g.LootlightHelp
lua.execute('''FS={} local mc=CreateFrame function CreateFrame(k,n,...) local f=mc(k,n,...) if n=="LootlightHelp" then local c=f.CreateFontString rawset(f,"CreateFontString",function(s,...) local t=c(s,...) local o={} FS[#FS+1]=o return setmetatable({SetText=function(_,x) o.text=x end,GetStringHeight=function() return 12 end},{__index=function(_,k) return function() end end}) end) end return f end NS.CreateFrame=nil''')
run(open('Lootlight/Help.lua').read(),'@Help')
ns.ToggleHelp(); h=g.LootlightHelp; assert h.shown
on=lambda: [f.text for f in g.FS.values() if f.text in('|cff66ff66On|r','|cff999999Off|r')]
a=on(); print(a); assert len(a)==4; ns.ToggleHelp(); assert not h.shown
ns.db.sell=not ns.db.sell; ns.ToggleHelp(); assert h.shown and on()!=a; ns.ToggleHelp()
g.SlashCmdList.LOOTLIGHT('help'); assert h.shown; g.SlashCmdList.LOOTLIGHT('help'); assert not h.shown
n=len(list(g.frames.values())); ns.ToggleHelp(); assert len(list(g.frames.values()))==n # built once
import re
s=open('Lootlight/Help.lua').read(); have={l.split('\t')[0] for f in('common','lootlight') for l in open(f'sv/txt/{f}.txt').read().split('\n')}
page=s[s.index('local PAGE'):s.index('local function lay')]
for t in re.findall(r'"([^"]+)"',page):
    t=re.sub(r'\|c\w{8}|\|r','',t)
    if len(t)>3 and ' ' in t: assert t in have,t
for k in re.findall(r'on = "(\w+)"',page): assert ns.db[k] is not None,k
print('help ok')
