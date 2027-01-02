from test import *
import re,sys
from PIL import Image,ImageDraw,ImageFont
CC={'WARLOCK':(.53,.53,.93),'DRUID':(1,.49,.04)}
def shot(cls,race,lvl,sid,done,out):
    lua,g,W,ns=new(cls,race,lvl); lua.execute('RAID_CLASS_COLORS={%s={r=%g,g=%g,b=%g}}'%((cls,)+CC[cls]))
    lua.execute('''REC={} local C=CreateFrame function CreateFrame(k,n,p,...) local f=C(k,n,p,...) NID=(NID or 0)+1 local r={kind=k,parent=p,name=n,id=NID,pid=p and REC[p] and REC[p].id} REC[f]=r
      rawset(f,"SetPoint",function(s,a,b,c,d,e) if type(b)=="table" then r.at={a,d or 0,e or 0} else r.at={a,b or 0,c or 0} end end) rawset(f,"SetSize",function(s,w,h) r.w,r.h=w,h end)
      for _,m in ipairs{"CreateFontString","CreateTexture"} do local o=f[m] rawset(f,m,function(...) local t=o(...) NID=NID+1 local q={kind=m,parent=f,layer=select(3,...),id=NID,pid=r.id} REC[t]=q
        rawset(t,"SetPoint",function(s,a,b,c) q.at={a,b or 0,c or 0} end) rawset(t,"SetSize",function(s,w,h) q.w,q.h=w,h end) rawset(t,"SetAllPoints",function() q.all=true end)
        rawset(t,"SetText",function(s,x) q.text=x s.text=x end) rawset(t,"SetTextColor",function(s,a,b,c) q.color={a,b,c} end) rawset(t,"SetColorTexture",function(s,a,b,c,d) q.fill={a,b,c,d or 1} end) rawset(t,"SetShown",function(s,b) q.hidden=not b end) return t end) end return f end
      function UnitClass() return "%s","%s" end'''%(cls.title(),cls))
    g.fire('PLAYER_LOGIN'); g.flush()
    for q in done: W.done[q]=True
    ns.Open(sid); ns.ToggleMenu()
    menu=g.PathlightMenu; R=dict(g.REC.items()); m=g.REC[menu]; Wd,H=int(m.w),int(m.h); S=2
    im=Image.new('RGB',(Wd*S,H*S),(12,14,19)); d=ImageDraw.Draw(im); F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',int(10*S)); over=[]
    def pos(r,w,h,base):
        a,x,y=r.at[1],r.at[2],r.at[3]; bx,by,bw,bh=base
        if a=='TOPLEFT': return bx+x,by-y
        if a=='LEFT': return bx+x,by+bh/2-h/2-y
        if a=='BOTTOMLEFT': return bx+x,by+bh-h-y
    items=[(f,r) for f,r in R.items() if r.pid==m.id]; assert len(items)>40
    def paint(r,base):
        if r.hidden or r.layer=='HIGHLIGHT': return
        if r.fill:
            x,y,w,h=base if r.all else (*pos(r,r.w,r.h,base),r.w,r.h); c=[int(12+(v*255-12)*r.fill[4]) for v in (r.fill[1],r.fill[2],r.fill[3])]; d.rectangle([x*S,y*S,(x+w)*S,(y+h)*S],fill=tuple(c))
        elif r.text:
            x,y=pos(r,0,11,base); x*=S; y*=S; col=tuple(int(v*255) for v in r.color.values()) if r.color else (235,235,235); x0=x
            for p in re.split(r'(\|c[0-9a-f]{8}|\|r|\|T.*?\|t)',r.text):
                if p.startswith('|c'): cur=tuple(int(p[4+i:6+i],16) for i in(0,2,4)); col,back=cur,col
                elif p=='|r': col=back
                elif p.startswith('|T'): d.rectangle([x,y,x+12*S,y+12*S],outline=(120,200,120)); x+=15*S
                else: d.text((x,y),p,font=F,fill=col); x+=d.textlength(p,font=F)
            if base[2]<Wd and x>(base[0]+base[2])*S: over.append((re.sub(r'\|c.{8}|\|r','',r.text),round((x/S-base[0]-base[2]))))
    allr=[r for r in R.values()]
    root=(0,0,Wd,H)
    for r in allr:
        if r.pid==m.id and r.kind=='CreateTexture' and r.fill and not r.all: paint(r,root)
    for f,r in items:
        if r.kind=='Button':
            b=(*pos(r,r.w,r.h,root),r.w,r.h); ch=[q for q in allr if q.pid==r.id]
            for q in sorted(ch,key=lambda q:q.kind=='CreateFontString'): paint(q,b)
    for r in allr:
        if r.pid==m.id and r.kind=='CreateFontString': paint(r,root)
    im.save(out); print(cls,Wd,'x',H,'too long:',over); return Wd,H,ns
w,h,ns=shot('DRUID','Tauren',16,'class/druid/aquatic-form',[],'/tmp/menu_druid.png'); assert h<620 and w<830
q=[x for x in __import__('json').loads('[]')]
s=open('Pathlight/Routes.lua').read().split('G["class/druid/bear-form"]')[1].split(']==]')[0]; done=[int(x) for x in re.findall(r'^T\t(\d+)',s,re.M)]
w,h,ns=shot('WARLOCK','Orc',21,'horde/02-the-barrens',[],'/tmp/menu_lock.png'); assert h<620
shot('DRUID','Tauren',16,'class/druid/aquatic-form',done,'/tmp/menu_druid.png')
print('menu ok')
# the button's picture is there, in whichever addon makes it
import re,os
for a in 'Pathlight Lootlight Professionlight Talentlight Encounterlight Combolight AnsheUI Friendlight Threatlight Baglight'.split():
    assert re.search(r'AddOns\\\\" \.\. addon \.\. "\\\\sun\.tga',open('/home/claude/build/%s/Menu.lua'%a).read()) and open('/home/claude/build/%s/sun.tga'%a,'rb').read()[12:17]==bytes([64,0,64,0,32])
print('picture ok')
