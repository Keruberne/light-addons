import re
s=open('/home/claude/build/level_test.py').read().split("Gt=next(")[0]; exec(s)
strip=lambda t: re.sub(r'\|c........|\|r|\|H.-|\|T.-\|t','',t or '').replace('\n',' / ')
W.level=22; ns.level=22; ns.db.books=False; ns.db.sell=False; ns.db.fly=False; ns.db.gain=True
Gd=ns.G[ns.db.id]
for q in re.findall(r'\d+',Gd.q):
    if q!='884': W.done[int(q)]=True; W.on[int(q)]=None
for i,st in ns.steps.items():
    for r in st.values():
        if hasattr(r,'q') and r.q and r.q!=884: W.done[r.q]=True
g.TAXIALL=True
lua.execute('''C_Item=C_Item or {} C_Item.GetItemInfo=function(i) i=tonumber(tostring(i):match("item:(%d+)") or i) return "Item"..i,"|Hitem:"..i..":|h[Item"..i.."]|h",2,20,1,"","",1,"INVTYPE_WEAPON" end
Lootlight={Judge=function(l) if l:match("5356") then return {kind="up",pct=41,text="Upgrade +41%"} end return {kind="down",text="x"} end}''')
ns.db.taxi=lua.table_from({i:True for i in range(1,200)}); at(51.4,29.7); upd()
for _ in range(60):
    if ns.cur is None: break
    ns.Skip(); upd()
t=lua.eval('function() local o={} for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="title" or n=="body" or n=="skip" then o[n]=v.text end end return o end')()
print(ns.cur, strip(t.title),'|',strip(t.body),'|',t.skip); assert ns.cur is None and t.title=='You are done here' and t.skip=='Next'
assert 'Press Next: Ashenvale' in strip(t.body) and 'Mahren Skyseer goes on in The Barrens & Stonetalon Mountains (24-27)' in strip(t.body) and 'Upgrade +41%' in t.body
print([strip(x) for x in ns.Ahead().values()])
ns.db.skip=lua.table(); ns.db.pos=1; upd(); assert any('Owatanka, from level 23' in x for x in ns.Ahead().values()); print('fresh:',ns.cur and ns.steps[ns.cur].title,[strip(x) for x in ns.Ahead().values()],dict(ns.db.later.items()) if ns.db.later else None); [print(i,[ (r.q,r.k) for r in st.values() if hasattr(r,'q')]) for i,st in ns.steps.items() if any(hasattr(r,'q') and r.q==884 for r in st.values())]
if ns.cur: ns.db.pos=len(list(ns.steps.keys())); [ns.Skip() or upd() for _ in range(60) if ns.cur]
b=next(f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"text")=="Next" end')(f)); b.onOnClick(b); print(ns.db.id); assert ns.db.id=='horde/05-stonetalon-mountains' and ns.cur
t=lua.eval('function() local o={} for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="skip" then o[n]=v.text end end return o end')(); assert t.skip=='Skip'
print('done ok')
