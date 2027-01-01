"""The pages of the shredder manual: what they are for, and which are missing."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
for n in range(1,13): I[16644+n]=('Shredder Operating Manual - Page %d'%n,'',12,0,0,'')
lua,g,ns,fire=mk('DRUID',23,I,{},('Staves',))
lua.execute('HAVE={} C_Item.GetItemCount=function(i) return HAVE[i] or 0 end DONE={} C_QuestLog=C_QuestLog or {} C_QuestLog.IsQuestFlaggedCompleted=function(q) return DONE[q] or false end')
K=lambda n,c=1: ns.Keep(g.LK(16644+n),c,False)
for n in(2,5,10): g.HAVE[16644+n]=1
k=K(10); print(k.act,k.text); assert k.act=='ask' and 'gloves for casters' in k.text and 'You lack 1, 3, 4, 6, 7, 8, 9, 11, 12' in k.text
g.HAVE[16642]=1; g.HAVE[16644]=1; assert K(5).act=='keep'; g.HAVE[16644]=None; assert 'You lack 6, 7' in K(5).text and 'One is enough' in K(5,2).text
for n in range(1,13): g.HAVE[16644+n]=1
assert 'You have them all' in K(1).text
g.DONE[6504]=True; k=K(1); print(k.text); assert k.act=='go'
print('page ok')
