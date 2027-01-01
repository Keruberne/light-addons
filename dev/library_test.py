import re
s=open('/home/claude/build/level_test.py').read().split("Gt=next(")[0]; exec(s)
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
W.level=20; ns.level=20; lua.execute('CNT={} C_Item=C_Item or {} C_Item.GetItemCount=function(i) return CNT[i] or 0 end SAID={} ')
ns.Alert=lambda m: g.SAID.__setitem__(len(g.SAID)+1,m)
Nw=next(i for i,s in ns.steps.items() if 'Northwatch' in s.title); on(891,4)
for i in range(1,Nw):
    for r in ns.steps[i].values():
        if hasattr(r,'q') and r.q: W.done[r.q]=True
ns.db.pos=Nw; ns.db.sell=False
F=lua.eval('NS.F[1413]')
def go(px,py,h,m=1413):
    F=lua.eval('NS.F[%d]'%m); W.c=int(F[1]); W.x,W.y=F[4]+(F[5]-F[4])*py/100,F[2]+(F[3]-F[2])*px/100; ns.Refresh(); lua.execute('for i=1,200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end')
    print('%-24s %s | %s'%(h,strip(ns.travel),ns.book and strip(ns.book.text))); return ns.book and ns.book.key
assert go(51.7,30.5,'Crossroads')is None
assert go(62.3,37.7,'Ratchet')=='book208800' and 'Baxtan' in strip(ns.travel) and len(g.SAID)==1
go(62.4,37.5,'nearer'); assert len(g.SAID)==1
g.CNT[208800]=1; assert go(62.5,37.4,'picked up') is None
g.CNT[208800]=None; W.done[79097]=True; assert go(62.5,37.4,'handed in long ago') is None
W.done[79097]=None; assert go(62.5,37.4,'again'); ns.Skip(); assert go(62.5,37.4,'Skip') is None; ns.noBook=None
# too dangerous still: not mentioned
W.level=12; ns.level=12; assert go(46.0,36.8,'cave at 12') is None; W.level=20; ns.level=20; assert go(46.0,36.8,'cave at 20')=='book209846'
# somebody took it: given up after a minute there
b=ns.book; lua.execute('T9=GetTime() GetTime=function() return T9 end'); go(46.0,36.5,'above the cave'); lua.execute('T9=T9+61'); assert go(46.0,36.5,'still above it')=='book209846'; go(62.7,36.3,'at the spot'); lua.execute('T9=T9+61'); assert go(62.7,36.3,'nothing here') is None; ns.noBook=None
ns.db.books=False; assert go(46.0,36.8,'turned off') is None; ns.db.books=True
# every place lies on a known map
rows=[l.split('\t') for l in ns.BookText.strip().split('\n')]; assert len(rows)==35 and all(lua.eval('NS.F[%s]~=nil'%r[2]) for r in rows),[r for r in rows if not lua.eval('NS.F[%s]~=nil'%r[2])]
# the names in the game data: the right item and quest
import json
D='/home/claude/src/polestar/forever-db/data/'; n=lambda f,k:{r['id']:r.get(k) or '' for r in map(json.loads,open(D+f))}
I,Q=n('item.jsonl','name'),n('quest.jsonl','title')
for r in rows:
    if r[6]!=Q[int(r[1])] or r[6][:12]!=I[int(r[0])][:12]: print('name?',r[6],'|',Q[int(r[1])],'|',I[int(r[0])])
print('library ok')
