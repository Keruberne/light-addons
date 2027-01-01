# the button for people: the right picture for each kind
import re
s=open('hearth_test.py').read(); src=open('Pathlight/Item.lua').read()
from PIL import Image
im=Image.open('Pathlight/button.tga'); assert im.size==(256,128) and im.mode=='RGBA'
for i in (0,1,2,4,5,6,7):
    a=im.crop((i%4*64,i//4*64,i%4*64+64,i//4*64+64)).getchannel('A'); assert a.getextrema()[1]>100,i
    assert i<3 or max(a.crop((0,0,64,1)).getextrema())<40  # nothing runs over into the next one
a=im.crop((0,0,64,64)).getchannel('A'); assert a.getpixel((32,32))==0 and a.getpixel((32,4))==255
assert not re.search('GossipFrame',src)
print('button ok')
import test
F=test.start('WARLOCK','Orc',21); lua,g,W,ns=F
assert ns.Face('Nargal Deatheye')==3869 and ns.Face('Karang Amakkar')==8352 and ns.Face('Nobody Here') is None and ns.Face('Nargal') is None and ns.Face('argal Deatheye') is None
lua.execute('P={} function SetPortraitTextureFromCreatureDisplayID(t,i) P[#P+1]=i end function SetPortraitTexture(t,u) P[#P+1]=u end'); n=lambda:list(g.P.values())
ns.db.shown=True; ns.near='Nargal Deatheye'; ns.ItemButton(ns.rows); print(n()); assert n()==[3869]
g.fire('PORTRAITS_UPDATED') ; assert set(n())=={3869}
ns.near='Nobody Here'; ns.ItemButton(ns.rows); k=len(n()); lua.execute('function UnitExists() return true end function UnitName() return "Nobody Here" end'); b=g.PathlightItemButton; b.onPostClick(b); assert n()[k:]==['target']
ns.db.face=False; ns.near='Nargal Deatheye'; k=len(n()); ns.NewFace(); assert len(n())==k
ns.db.face=True
# the star: off by a click once done
lua.execute('A={} PathlightItemButton.SetAttribute=function(s,k,v) A[k]=v end TN="Nargal Deatheye" MK=nil function UnitExists() return TN~=nil end function UnitName() return TN end function GetRaidTargetIndex() return MK end')
ns.NewFace(); assert '!1' in g.A.macrotext and 'Nargal' in g.A.macrotext; b.onPostClick(b); g.MK=1; g.fire('RAID_TARGET_UPDATE'); assert '!1' in g.A.macrotext
ns.near=None; ns.ItemButton(ns.rows); print(g.A.macrotext); assert g.A.macrotext=='/tm [exists] 0' and b.shown
g.MK=None; g.fire('RAID_TARGET_UPDATE'); assert not b.shown
g.MK=1; g.fire('RAID_TARGET_UPDATE'); assert b.shown; g.TN=None; g.fire('PLAYER_TARGET_CHANGED'); assert not b.shown
ns.db.star=False; ns.near='Nargal Deatheye'; ns.NewFace(); assert '/tm' not in g.A.macrotext
print('faces ok')
