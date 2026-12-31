import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I']); I[5594]=("Letter to Jin'Zil",'',12,0,0,''); I[900077]=('Strange Iron Totem','',12,0,0,'')
lua,g,ns,fire=mk('DRUID',19,I,{},('Staves',))
lua.execute('''LOG={{title="The Barrens",isHeader=true},{title="Totem Pole",questID=1,o="Bring wood"},{title="Letter to Jin'Zil",questID=1060,o="Deliver Darsok's letter to Jin'Zil in Stonetalon."}}
C_QuestLog={GetNumQuestLogEntries=function() return #LOG end,GetInfo=function(i) return LOG[i] end,GetQuestObjectives=function() return {} end,IsOnQuest=function() return false end,IsQuestFlaggedCompleted=function() return false end}
function GetQuestLogQuestText(i) return "A story.",LOG[i].o end''')
k=lambda i:ns.Keep(g.LK(i),1)
v=k(5594); print(v.act,v.text); assert v.act=='keep' and v.text=="For your quest Letter to Jin'Zil"
g.LOG[3].title='Trouble in Stonetalon'; assert 'Trouble in Stonetalon' in k(5594).text # by the words alone
v=k(900077); print(v.act,v.text); assert v.act=='ask' # one word in common is not enough
print('letter ok')
