"""The levelling notes that a set of classes and races meets, in a set of sections: python3 sv/notes.py"""
import re
ROUTES='/home/claude/build/Pathlight/Routes.lua'
def notes(classes={'MAGE','HUNTER','DRUID'},races={'Troll','Tauren'}):
    out=[]; sec=None
    for l in open(ROUTES,encoding='utf8'):
        m=re.match(r'G\["([^"]+)"\] = \{ t = "([^"]*)", a = (\d+), b = (\d+), cat = "(\w+)"',l)
        if m: sec=(m[1],m[2],int(m[3]),int(m[4]),m[5])
        elif l.startswith('S\t') and sec:
            f=l.rstrip('\n').split('\t'); f+=['']*(7-len(f))
            def ok(v,s):
                if not v: return True
                L=v.split(',');
                if v[0]=='!': return not (set(x.lstrip('!') for x in L)>=s)
                return bool(set(L)&s)
            if ok(f[3],classes) and ok(f[4],races): out.append((sec,f[5],f[6],f))
        elif l.startswith(']==]'): sec=None
    return out
if __name__=='__main__':
    import collections; c=collections.OrderedDict()
    for s,t,n,f in notes():
        e=c.setdefault(s,[set(),0,0]); 
        if n and n not in e[0]: e[0].add(n); e[2]+=len(n.split())
        e[1]+=1
    for s,e in c.items(): print(s,e[1],len(e[0]),e[2])
