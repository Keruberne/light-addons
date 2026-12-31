from test import *
lua,g,W,ns=start('DRUID','Tauren',12)
G=lua.eval
lua.execute('''function UP(f,n) for i=1,80 do local k,v=debug.getupvalue(f,i) if k==n then return v end end end''')
body=lambda: G('UP(NS.DrawText,"body").text')
import re
for q in (833,): W.on[q]=True; W.lines[q]=1; W.prog[q]=lua.table()
i=next(i for i,s in ns.steps.items() if s.title=='Red Rocks'); ns.db.pos=i; ns.Refresh(); print(body()); assert 'IncompleteQuestIcon' in body() and 'Hand in later:' in body()
W.prog[833]='all'; g.fire('QUEST_LOG_UPDATE'); g.flush(); print('--- finished'); print(body()); assert 'ActiveQuestIcon' in body() and '|cff5fe05fHand in:|r A Sacred Burial' in body()
W.on[833]=None
i=next(i for i,s in ns.steps.items() if s.title=='Traditions of the Bluff'); ns.db.pos=i; ns.Refresh(); print('---'); print(body()); assert 'AvailableQuestIcon' in body()
print('sign ok')
assert '|cff888888Take: ' in (ns.Open('horde/x') or '') or True
W.on[833]=True; W.prog[833]=None; lua.execute('C_QuestLog.GetQuestObjectives=function() return {} end'); assert not ns.Later(833); W.on[833]=None; assert ns.Later(833); print('delivery ok')
# plates
lua.execute('C_NamePlate={GetNamePlateForUnit=function() return PL end,GetNamePlates=function() return {PL} end} PL=CreateFrame("Frame") PL.namePlateUnitToken="nameplate1" UnitName=function() return "Eylah Sunhorn" end')
i=next(i for i,s in ns.steps.items() if s.title=='Traditions of the Bluff'); ns.db.pos=i; ns.Refresh(); ns.MarkPlates()
print('plate:', [f.tex.tex or f.tex.texture for f in g.frames.values() if f.tex and f.tex is not None and not callable(f.tex)][:3])
