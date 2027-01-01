"""Waylaid Crates: read, fill, bring."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({248549:('Waylaid Crate','',0,8,10,''),248706:('Waylaid Crate: Journeyman Ingots','',0,8,10,'Use: Fill the crate with any bundle from the following list:\n- 10 Silver Bar\n- 20 Iron Bar\nRequires Level 10'),248766:('Sealed Journeyman Crate','',12,0,0,'')})
lua,g,ns,fire=mk('DRUID',23,I,{},('Staves',)); lua.execute('HAVE={} C_Item.GetItemCount=function(i) return HAVE[i] or 0 end FAC="Horde" function UnitFactionGroup() return FAC,FAC end')
k=lambda i: (lambda v:(print(v.act,strip(v.text)),(v.act,strip(v.text)))[1])(ns.Keep(g.LK(i),1,False))
assert k(248549)[0]=='use' and 'read' in k(248549)[1]; a=k(248706); assert a[0]=='ask' and '10 Silver Bar or 20 Iron Bar' in a[1] and 'Dokimi' in a[1]
g.HAVE['Iron Bar']=19; assert k(248706)[0]=='ask'; g.HAVE['Iron Bar']=20; a=k(248706); assert a[0]=='use' and 'You can fill it: 20 Iron Bar' in a[1]
a=k(248766); assert a[0]=='use' and 'west gate' in a[1] and ns.Sealed(248766) and not ns.Sealed(248706)
g.FAC='Alliance'; assert 'Dokimi' not in k(248706)[1]
print('crate ok')
