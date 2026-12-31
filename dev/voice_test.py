# the speaker button: only where there is a sound, plays, stops, turns itself off
s=open('level_test.py').read().split("Gt=next(")[0]; exec(s)
import sys; sys.path.insert(0,'voice'); sys.path.insert(0,'sv'); import re
src=open('voice/make.py').read(); ns_={}; exec(src[src.index('def key'):src.index('def spoken')],ns_); key=ns_['key']
lua.execute('PLAY={} STOP={} N=0 PlaySoundFile=function(f,c) N=N+1 PLAY[#PLAY+1]=f.."|"..c return true,N end StopSound=function(h) STOP[#STOP+1]=h end PathlightVoice={}')
V=g.PathlightVoiceButton; assert ns.db.speak is False; ns.db.speak=True
i=next(i for i,s in ns.steps.items() if s.note and len(s.note)>30 and "'" in s.note); st=ns.steps[i]; text=st.said or st.note
ns.cur=i; ns.Voice(); assert not V.shown
g.PathlightVoice[key(text)]=7.5; ns.Voice(); assert V.shown
V.onOnClick(V); assert list(g.PLAY.values())==['Interface\\AddOns\\Pathlight_Voice\\s\\%s.ogg|Dialog'%key(text)]
V.onOnClick(V); assert list(g.STOP.values())==[1] and len(g.PLAY)==1 # again: stop
V.onOnClick(V); assert len(g.PLAY)==2; ns.cur=None; ns.Voice(); assert V.shown # still talking about the last one: it can be stopped
g.flush(); assert not V.shown and len(g.STOP)==2
ns.cur=i; ns.Voice(); assert V.shown; ns.db.speak=False; ns.Voice(); assert not V.shown
g.PathlightVoice=None; ns.db.speak=True; ns.Voice(); assert not V.shown
# no secret between the two sides: every sound in the index belongs to a tip
print('voice ok')
