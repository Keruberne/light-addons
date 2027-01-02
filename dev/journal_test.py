"""The class journal: every class and plan can be opened, each ability has its phrase, and the plans are those of the builds."""
import re
exec(open('talent_test.py').read().split("g.FREE=5")[0].rsplit('\n',1)[0]) if False else None
import lupa.lua51 as L
from test import MOCK
lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals()
lua.execute('''NS={db={frame=true},Pad=true} function UnitClass() return "Druid","DRUID" end KN={[774]=true,[1822]=true} function IsPlayerSpell(i) return KN[i] or false end
C_Spell={GetSpellName=function(i) return i==1309595 and "Shadow Word: Death" or "S"..i end,GetSpellTexture=function() return 1 end,GetSpellInfo=function(n) return nil end}''')
run=lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Talentlight",NS) end')
for f in('Menu','Svenska','Spells','Guides','Journal'): run(open(f'Talentlight/{f}.lua',encoding='utf8').read(),'@'+f)
ns=g.NS; ns.Book=ns.Spells; ns.talents=lua.table_from({'build':lua.table_from({'key':'both'})}); g.W.level=25
ns.ToggleJournal(); w=g.TalentlightJournal; assert w.shown
def up(name): return lua.eval('function(n) for i=1,60 do local k,v=debug.getupvalue(NS.ToggleJournal,i) if k=="draw" then for j=1,60 do local m,x=debug.getupvalue(v,j) if m==n then return x end end end end end')(name)
at,left,rows=up('at'),up('left'),up('rows'); strip=lambda t:re.sub(r'\|c........|\|r','',t or '')
assert at.page=='both' and strip(left[3].name.text).startswith('Feral: bear and cat') and 'yours' in left[3].name.text
vis=lambda:[r for r in rows.values() if r.shown]
T=[(strip(r.name.text),r.say.text,r.level.text) for r in vis() if r.icon.shown]; print(T[:4]); assert ('S1822','Keep it running on the enemy','') in T and any('from level 32' in t[2] for t in T)
B=open('Talentlight/Builds.lua').read(); n=0
for c in re.findall(r'^B\.([A-Z]+)',B,re.M):
    at['class'],at.page=c,None; ns.ToggleJournal(); ns.ToggleJournal(); t=B[B.index('B.%s = '%c):]; t=t[:t.index(']==]')]; keys=re.findall(r'^B\t(\w+)',t,re.M)
    for i in range(1,len(keys)+2):
        left[i].onOnClick(left[i]); assert len(vis())>6,(c,i); n+=1
    assert at.page=='all'
print(n,'pages'); at['class']='PRIEST'; at.page='shadow'; ns.ToggleJournal(); ns.ToggleJournal(); left[1].onOnClick(left[1]); assert any(r.id==1309595 for r in vis()) # found by its name
w.back.onOnClick(w.back); assert sum(1 for r in left.values() if r.shown)==9; ns.ToggleJournal(); assert not w.shown
print('journal ok')
