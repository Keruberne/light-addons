from test import *
lua,g,W,ns=new('DRUID','Tauren',16); lua.execute('BAG={} C_Item=C_Item or {} C_Item.GetItemCount=function(i) return BAG[i] or 0 end GetItemCount=C_Item.GetItemCount')
def at(x,y): F=lua.eval('NS.F[1450]'); W.c=1; W.x,W.y=F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100
at(56,30); g.fire('PLAYER_LOGIN'); g.flush(); ns.db.hearth=False; ns.db.glade=False; ns.db.fly=False
W.done[27]=True; W.on[28]=True; W.lines[28]=1; W.prog[28]=lua.table(); ns.Open('class/druid/aquatic-form'); g.fire('QUEST_LOG_UPDATE'); g.flush()
def look(h):
    ns.Refresh(); lua.execute('for i=1,30 do PathlightArrow.onOnUpdate(PathlightArrow,.1) end for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="px" then PX=v or nil elseif n=="py" then PY=v end end')
    if g.PX is None or g.PY is None: t=g.DE.text.split('\n')[0]; print('%-22s'%h,t,'other continent'); return t,None
    F=lua.eval('NS.F[1450]'); p=(round((g.PY-F[2])/(F[3]-F[2])*100,1),round((g.PX-F[4])/(F[5]-F[4])*100,1)); t=g.DE.text.split('\n')[0]; print('%-22s'%h,t,p); return t,p
t,p=look('at Dendrite'); assert 'Bauble' in t and p==(54.7,46.4)
at(36.4,42); t,p=look('your screenshot'); assert 'Bauble' in t and p==(48.0,47.1)
g.BAG[15877]=1; t,p=look('bauble in the bag'); assert 'Finish' in t and p[0]<37
g.BAG[15877]=None; t,p=look('it faded'); assert 'Bauble' in t
W.prog[28]='all'; g.fire('QUEST_LOG_UPDATE'); g.flush(); t,p=look('used at the shrine'); assert 'Tajarri' in t
W.on[28]=None; W.done[28]=True; W.on[30]=True; W.lines[30]=1; W.prog[30]=lua.table(); g.BAG[15883]=1; g.fire('QUEST_LOG_UPDATE'); g.flush(); t,p=look('first half found'); assert 'Endurance' in t
g.BAG[15882]=1; t,p=look('both halves'); assert 'Agility' in t and p[0]<37
print('lake ok')
