"""What a material is used for: in the tooltip, and for the one it is sent to."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
I.update({814:('Flask of Oil','',7,1,0,'')})
lua,g,ns,fire=mk('DRUID',23,I,{},('Staves',))
lua.execute('C_SkillInfo={GetSkillLineInfoByID=function(l) return l==202 and {rank=50,maxRank=75} or nil end} TL={} NS.AddLine=function(t,s) TL[#TL+1]=s end')
ns.db.makes=True; ns.db.keep=False; ns.BagTip(None,g.LK(814),False,None); t=list(g.TL.values()); print(t); assert t==['|cffffd100Engineering:|r Gnomish Universal Remote, Goblin Jumper Cables','Also for: Tailoring']; g.TL=lua.table(); lua.execute('function IsShiftKeyDown() return true end'); ns.BagTip(None,g.LK(814),False,None); t=[x.replace('|cffffd100','').replace('|r','') for x in g.TL.values()]; print(t); assert t==['Engineering: Gnomish Universal Remote, Goblin Jumper Cables','Tailoring: Phoenix Bindings']; lua.execute('IsShiftKeyDown=nil')
g.TL=lua.table(); lua.execute('C_SkillInfo={GetSkillLineInfoByID=function(l) return l==165 and {rank=50,maxRank=75} or nil end}'); ns.BagTip(None,'|Hitem:2318:0|h[Light Leather]|h',False,None); t=[x.replace('|cffffd100','').replace('|r','') for x in g.TL.values()]; print(t); assert len(t)==2 and t[1].startswith('Also for: ') and 'Handstitched Leather Pants, Handstitched Leather Belt, Light Leather Quiver and 22 more' in ' '.join(t)
lua.execute('C_SkillInfo={GetSkillLineInfoByID=function() end}'); g.TL=lua.table(); ns.BagTip(None,g.LK(814),False,None); assert list(g.TL.values())==['Used for: Engineering, Tailoring']
g.TL=lua.table(); ns.db.makes=False; ns.BagTip(None,g.LK(814),False,None); assert len(g.TL)==0
lua.execute('C_SkillInfo={GetSkillLineInfoByID=function() end} LootlightAccount={chars={["Mia-R"]={name="Mia",class="Warlock",token="WARLOCK",level=21,side="Horde",spec="caster",skills={[197]=true},ranks={[197]=71},gear={}}}}')
v=ns.Keep(g.LK(814),4,False); print(v.act,v.text); assert v.act=='send' and 'Tailoring (Phoenix Bindings) from 125 (now 71)' in v.text
print('makes ok')
