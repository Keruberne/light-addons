"""The pages of the shredder manual: what they are for, and which are missing."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
for n in range(1,13): I[16644+n]=('Shredder Operating Manual - Page %d'%n,'',12,0,0,'')
lua,g,ns,fire=mk('DRUID',23,I,{},('Staves',))
lua.execute('HAVE={} C_Item.GetItemCount=function(i) return HAVE[i] or 0 end DONE={} C_QuestLog=C_QuestLog or {} C_QuestLog.IsQuestFlaggedCompleted=function(q) return DONE[q] or false end')
K=lambda n,c=1: ns.Keep(g.LK(16644+n),c,False)
for n in(2,5,10): g.HAVE[16644+n]=1
k=K(10); print(k.act,k.text); assert k.act=='ask' and 'best for casters' in k.text and 'You lack 1, 3, 4, 6, 7, 8, 9, 11, 12' in k.text
g.HAVE[16642]=1; g.HAVE[16644]=1; assert K(5).act=='keep'; g.HAVE[16644]=None; assert 'You lack 6, 7' in K(5).text and 'One is enough' in K(5,2).text
for n in range(1,13): g.HAVE[16644+n]=1
assert 'You have them all' in K(1).text
g.HAVE=lua.table(); g.HAVE[16654]=1
ch=lambda n,c,l,s:'["%s-R"]={name="%s",class="%s",token="%s",level=%d,side="Horde",spec="%s",skills={},gear={}},'%(n,n,c.title(),c,l,s)
def alts(*l): lua.execute('LootlightAccount={chars={'+''.join(l)+'}}')
alts(ch('Mia','MAGE',20,'any'),ch('Old','MAGE',58,'any'),ch('Rog','ROGUE',23,'rogue')); k=K(10); print(k.act,k.text); assert k.act=='send' and 'Mia (mage) casts spells' in k.text and 'from level 23' in k.text and 'Old' not in k.text
alts(ch('Enh','SHAMAN',23,'enh')); assert K(10).act=='ask'
alts(ch('Ele','SHAMAN',25,'ele')); assert K(10).act=='send' and ns.Keep(g.LK(16654),1,True).act=='ask'
ns.db.spec2='resto'; k=K(10); print(k.act,k.text); assert k.act=='ask' and 'Good for you (Restoration): gloves with spell power' in k.text; ns.db.spec2=None
l2,g2,n2,_=mk('MAGE',23,I,{}); l2.execute('C_QuestLog=C_QuestLog or {} C_QuestLog.IsQuestFlaggedCompleted=function() return false end'); k=n2.Keep(g2.LK(16650),1,False); print(k.act,k.text); assert 'Good for you (Mage): gloves with Intellect' in k.text
lua.execute('TL={} NS.AddLine=function(t,s) TL[#TL+1]=s end'); ns.db.keep=True; ns.BagTip(None,g.LK(16654),False,None); print(list(g.TL.values())); assert len(g.TL)==4
g.DONE[6504]=True; k=K(1); print(k.text); assert k.act=='go'
print('page ok')
