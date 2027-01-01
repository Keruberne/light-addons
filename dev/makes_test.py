"""What a material is used for: in the tooltip, and for the one it is sent to."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
I.update({814:('Flask of Oil','',7,1,0,'')})
lua,g,ns,fire=mk('DRUID',23,I,{},('Staves',))
lua.execute('C_SkillInfo={GetSkillLineInfoByID=function(l) return l==202 and {rank=50,maxRank=75} or nil end} TL={} NS.AddLine=function(t,s) TL[#TL+1]=s end')
ns.db.makes=True; ns.db.keep=False; ns.BagTip(None,g.LK(814),False,None); t=list(g.TL.values()); print(t); assert t==['Engineering: Gnomish Universal Remote, Goblin Jumper Cables','Tailoring: Phoenix Bindings']
g.TL=lua.table(); ns.BagTip(None,'|Hitem:2318:0|h[Light Leather]|h',False,None); t=list(g.TL.values()); print(t); assert len(t)==3 and 'Handstitched Leather Pants, Handstitched Leather Belt, Light Leather Quiver and 22 more' in ' '.join(t)
g.TL=lua.table(); ns.db.makes=False; ns.BagTip(None,g.LK(814),False,None); assert len(g.TL)==0
lua.execute('C_SkillInfo={GetSkillLineInfoByID=function() end} LootlightAccount={chars={["Mia-R"]={name="Mia",class="Warlock",token="WARLOCK",level=21,side="Horde",spec="caster",skills={[197]=true},ranks={[197]=71},gear={}}}}')
v=ns.Keep(g.LK(814),4,False); print(v.act,v.text); assert v.act=='send' and 'Tailoring (Phoenix Bindings) from 125 (now 71)' in v.text
print('makes ok')
