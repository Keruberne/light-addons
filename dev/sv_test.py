# the Swedish version: the files are fresh, the girls' own way is all Swedish, names stay, the switch works while playing
import sys,json; sys.path.insert(0,'/home/claude/build/sv'); import build,re,os
B='/home/claude/build/'; A='Pathlight Lootlight Professionlight Talentlight Encounterlight Combolight AnsheUI Friendlight Threatlight Baglight'.split()
old={a:open(B+a+'/Svenska.lua').read() for a in A}; build.build(); assert old=={a:open(B+a+'/Svenska.lua').read() for a in A}
exec(open('prof_test.py').read().split("print('a druid, 16')")[0])
def loadsv(a='Professionlight'): lua.eval('function(s,n) assert(loadstring(s))(n,NS) end')(open(B+a+'/Svenska.lua').read(),a)
mk(sk={185:(58,150),393:(150,225)}); loadsv(); g.BAG[5467]=10; g.RECIPE[6414]=True; ns.Refresh()
M=g.LightMenu; T=ns.T
txt=lambda: ' / '.join(strip(f.text.text) for f in g.frames.values() if lua.eval('function(f) return type(rawget(f,"text"))=="table" end')(f) and f.shown and f.text.text)
assert 'Cook first: 10 Roasted Kodo Meat' in txt() and T('Close')=='Close'
M.Speak(True); s=txt(); print(s[:400]); assert 'Laga först: 10 Roasted Kodo Meat  till cirka 68' in s and 'Gör cirka 36 Strider Stew  till 100' in s and 'Cook' not in s and g.LightLang.sv
for e,w in (('Close','Stäng'),('Needs Skinning 125, you have 90','Kräver flåning 125, du har 90'),('|cffff8040You need: Skinning Knife|r','|cffff8040Du behöver: Skinning Knife|r'),
  ('bought 5 |cffffffff|Hitem:2678:0|h[Mild Spices 2]|h|r for 9c.','köpte 5 |cffffffff|Hitem:2678:0|h[Mild Spices 2]|h|r för 9c.'),('Of Coursers and Riders','Of Coursers and Riders'),('Skinning and Mining','Flåning och Gruvdrift'),('100% wool','100% wool'),('','')):
    assert T(e)==w,(e,T(e),w)
lua.execute('SECRET=setmetatable({},{}) issecretvalue=function(v) return v==SECRET end assert(NS.T(SECRET)==SECRET)')
M.Speak(False); assert 'Cook first' in txt() and T('Close')=='Close' and g.LightLang.sv==False
# kept: the latest choice of any of them counts
mk(sk={185:(58,150)}); loadsv(); M=g.LightMenu
lua.execute('LightLang={sv=true,at=50}'); fire('ADDON_LOADED','Pathlight'); assert M.sv
lua.execute('LightLang={sv=false,at=40}'); fire('ADDON_LOADED','Lootlight'); assert M.sv and g.LightLang.at==50
lua.execute('LightLang={sv=false,at=60}'); fire('ADDON_LOADED','Talentlight'); assert not M.sv
# what the game fills in itself, perhaps with secrets
mk(); lua.execute('NS.SvText=nil'); loadsv('Encounterlight'); M=g.LightMenu; M.Speak(True)
lua.execute('F=NS.CreateFrame("Frame"):CreateFontString() F:SetFormattedText("|cff66b3ff%s (healer): %.0f%% mana|r","Anna",63)'); print(g.F.text); assert g.F.text=='|cff66b3ffAnna (helare): 63% mana|r'
lua.execute('F:SetFormattedText("%d m",12)'); assert g.F.text=='12 m'
# the girls' way: nothing long stays English, and it is really their sections
import way; from notes import notes
N=[(s[0],n) for c,r in (({'MAGE'},{'Troll'}),({'HUNTER','DRUID'},{'Tauren'})) for s,t,n,f in notes(c,r) if n and s[0] in ('horde/02-the-barrens','horde/03-silverpine-forest','horde/05-stonetalon-mountains','horde/06-hillsbrad-foothills','horde/04-the-barrens','horde/07-ashenvale','horde/troll/01-durotar','horde/tauren/01-mulgore','class/hunter/taming-the-beast-horde','class/druid/bear-form','class/druid/cure-poison','class/druid/cat-form','class/druid/aquatic-form')]
left=[x for x in N if way.T(x[1])==x[1]]; print(len(N),'tips, English left:',left); assert len(N)>250 and not left
V="On the way west, Va'xug Firefure is stuck in a ravine south of the main road, south-east of Astranaar. Shadowhorn Stags and Ashenvale Bears roam the woods all around it."; E=" Is Va'xug Firefure gone? Then another player is on this quest: press Skip here, and the arrow comes back in five minutes."
s=way.T(V+E); print(s); assert 'sitter Va' in s and 'Är Va' in s and ' the ' not in s
U='The naga hold the ruins far out in the deep water, and they come in pairs.'; assert way.T(U+E)==U+E # a tip without Swedish stays whole
print('sv ok')
