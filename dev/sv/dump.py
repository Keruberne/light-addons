import sys; sys.path.insert(0,'sv'); from notes import *
seen=set()
def go(keys,cl,ra,show=True):
    for s,t,n,f in notes(cl,ra):
        if s[0] in keys and n and n not in seen:
            seen.add(n)
            if show: print(n)
S=sys.argv[1]
if S=='1': go({'horde/troll/01-durotar'},{'MAGE'},{'Troll'}); print('=====MULGORE'); go({'horde/tauren/01-mulgore'},{'HUNTER','DRUID'},{'Tauren'}); print('=====HUNTER'); go({'class/hunter/taming-the-beast-horde'},{'HUNTER'},{'Tauren'}); print('=====DRUID'); go({'class/druid/bear-form','class/druid/cure-poison','class/druid/cat-form','class/druid/aquatic-form'},{'DRUID'},{'Tauren'}); go({'miscellaneous/stalk-with-the-earthmother'},{'HUNTER','DRUID'},{'Tauren'})
if S=='2': go({'horde/02-the-barrens'},{'MAGE'},{'Troll'}); print("=====TAUREN"); go({'horde/02-the-barrens'},{'HUNTER','DRUID'},{'Tauren'}); print('=====BAG'); go({'miscellaneous/cozy-sleeping-bag','events/winter-veil'},{'HUNTER','DRUID','MAGE'},{'Tauren','Troll'})
if S=='3':
    done={l.split('\t')[0] for f in('notes','pathlight') for l in open('sv/txt/%s.txt'%f,encoding='utf8')}
    K={k for k in sys.argv[2:]}; seen|=done
    for cl,ra in (({'MAGE'},{'Troll'}),({'HUNTER','DRUID'},{'Tauren'}),({'SHAMAN','WARLOCK'},{'Troll','Orc'})): go(K,cl,ra)
