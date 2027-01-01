"""The first visit to Zoram'gar was three quests and a long way home: the furbolgs of the second one (at 26; they are 23 and 24) are done on the first, before the flight. The Sapphires stay: elites guard them."""
import re
OLD=" Its other quests, Thistlefur's among them, are for the next visit, at 26."
def grow(out):
    a,b='G["horde/05-stonetalon-mountains"]','G["horde/07-ashenvale"]'
    def sec(k): i=out.index(k); return i,out.index(']==]',i)
    i,j=sec(b); late=re.split(r'\n(?=S\t)',out[i:j])[1:]
    def pick(title,q=None): return next(s for s in late if s.split('\n')[0].split('\t')[5]==title and (q is None or '\t%d\t'%q in s))
    def only(s,keep): return '\n'.join(l for l in s.split('\n') if l[0]=='S' or keep(l))
    home=lambda l:l.startswith(('T\t216\t','T\t6462\t'))
    back='\n'.join(["S\t\t\t\t\tZoram'gar Outpost\tBack to the outpost."]+only(pick("Zoram'gar Outpost",6621),home).split('\n')[1:])
    yama=next(l for s in late for l in s.split('\n') if l.startswith('T\t6482\t'))
    new=["S\t\t\t\t\tZoram'gar Outpost\tTwo more quests here, both for the furbolgs at Thistlefur Village, east of the outpost.\n"+'\n'.join(l for l in pick("Zoram'gar Outpost",6462).split('\n') if l.startswith(('A\t216\t','A\t6462\t'))),pick('Thistlefur Village'),pick('Thistlefur Hold'),pick('Ruul Snowhoof'),back,
        "S\t\tc6482\t\t\tSplintertree Post\tYama Snowhoof stands in Splintertree Post: fly there, and fly on to Orgrimmar from there.\n"+yama]
    i,j=sec(a); t=out[i:j]; assert t.count(OLD)==1 and '\tTroll Charm|' not in t
    t=t.replace(OLD,'')
    k='\nS\t\t\t\t\tFly to Orgrimmar\t'; assert t.count(k)==1
    t=t.replace(k,'\n'+'\n'.join(new)+k)
    t=t.replace("\tFly direct to Orgrimmar from the Zoram'gar Outpost flight master.","\tFly to Orgrimmar from the flight master.")
    h=re.search(r'q = ",([\d,]+),"',t); ids=sorted({int(x) for x in h[1].split(',')}|{216,6462,6482}); t=t.replace(h[0],'q = ",%s,"'%','.join(map(str,ids)),1)
    return out[:i]+t+out[j:],len(new)
