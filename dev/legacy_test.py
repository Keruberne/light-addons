"""The plan in the game's Legacy window: the ring on the talent to take, on its tree when another one is open, the banner above, our button, and the reminder out of the way."""
from talent_test import *
strip=lambda t:re.sub(r'\|c........|\|r','',t or '')
lua,g,ns,_,ids=new('DRUID',25); g.LFREE=1; g.R[ids['Thrill of Adventure']]=1; g.fire('PLAYER_LEVEL_UP'); g.flush(); note=g.TalentlightFrame; assert note.shown and not g.TalentlightLegacyBanner
lua.execute('''function B(tree,on) local b=CreateFrame("Button") b.treeData={treeID=tree,name=tree==1188 and "Adventure" or "Other"} b.GetChecked=function() return b.on end b.GetFrameLevel=function() return 1 end b.on=on return b end
local f=CreateFrame("Frame","LegacySystemFrame") f.shown=false f.IsShown=function(s) return s.shown end f.GetEffectiveScale=function() return 1 end f.GetTop=function() return 900 end f.GetFrameLevel=function() return 1 end UIParent.GetHeight=function() return 1080 end UIParent.GetEffectiveScale=function() return 1 end
f.Tabs={CreateFrame("Button"),CreateFrame("Button"),CreateFrame("Button")} local p=CreateFrame("Frame") p.shown=false p.IsShown=function(s) return s.shown end CUR=1187 p.GetConfigID=function() return CUR*10 end BT={}
for id,n in pairs(ND) do if n.tree>1180 then local b=CreateFrame("Button") b.GetNodeID=function() return id end b.tree=n.tree b.nm=n.name b.GetFrameLevel=function() return 1 end BT[#BT+1]=b end end
p.EnumerateAllTalentButtons=function() local i=0 return function() repeat i=i+1 until not BT[i] or BT[i].tree==CUR return BT[i] end end
f.TreePage={LegacyTreeTraitPanel=p,LegacyTreeSelectionPanel={treeButtons={B(1187,true),B(1188),B(1189)}}}''')
F=g.LegacySystemFrame
def up(): ns.Refresh(); g.flush()
up(); assert not g.TalentlightLegacyBanner and note.shown # closed: as before
F.shown=True; up(); b=g.TalentlightLegacyBanner; assert b and b.shown and not note.shown and g.TalentlightLegacyTab
print(strip(b.name.text),'|',strip(b.next.text)); assert strip(b.name.text)=='Legacy plan: Levelling (chosen for your level)' and strip(b.next.text)=='Take now: Thrill of Adventure 2/5 (Adventure)'
P=F.TreePage.LegacyTreeTraitPanel; P.shown=True; up()
marks=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="mark" then for j=1,40 do local m,t=debug.getupvalue(v,j) if m=="marks" then return t end end end end end)()')
def rings(): return sorted((k.nm or 'tree %d'%k.treeData.treeID) for k,m in marks.items() if m.shown)
print(rings()); assert rings()==['tree 1188'] # another tree is open: the way there
g.CUR=1188; t=F.TreePage.LegacyTreeSelectionPanel.treeButtons; t[1].on=False; t[2].on=True; up(); print(rings()); assert rings()==['Thrill of Adventure']
b.change.onOnClick(b.change); assert ns.db.legacyPlan=='level' or ns.db.legacyPlan; print(strip(b.name.text)); assert '(chosen' not in b.name.text
g.TalentlightLegacyTab.onOnClick(g.TalentlightLegacyTab); assert g.TalentlightWindow.shown; g.TalentlightLegacyTab.onOnClick(g.TalentlightLegacyTab)
ns.db.banner=False; up(); assert not b.shown and not note.shown; ns.db.marks=False; up(); assert rings()==[] and note.shown; ns.db.marks=ns.db.banner=True
g.FIGHT=True; g.fire('PLAYER_REGEN_DISABLED'); up(); assert not b.shown; g.FIGHT=False; F.shown=False; up(); assert not b.shown and note.shown
print('legacy ok')
