
import json,re,collections
N=set(json.load(open('/tmp/names.json'))); S=set()
for x in N: S.add(x.lower())
EN=set("the a an of to in on at is are you your it its and or from for with that this here there then than be by has have not no can only out up down back first after before when while will one all any more most into over under past near next last each both".split())
c=collections.defaultdict(collections.Counter)
for l in open('/tmp/miss.txt',encoding='utf8',errors='ignore'):
    a,_,t=l.rstrip('\n').partition('\t'); t=re.sub(r'\|c[^|]*\|H.*?\|h(\[.*?\])\|h\|r','<link>',t).strip()
    t=re.sub(r'\d+','#',t); t=re.sub(r'(#[gsc] ?)+','<money>',t); t=re.sub(r'Spell#','<spell>',t)
    k=t.strip('.,:;()[]+-!# ')
    if not re.search('[a-zA-Z]{2}',k) or k.lower() in S: continue
    c[a][t]+=1
for a in c:
    L=sorted(c[a]); L=[x for x in L if not re.fullmatch(r"[^a-z]*[A-Z\"'][\w'.-]*( (of|the|and|to|in|for|a|from|&|:|-|[A-Z0-9'(#\[][\w'.)#\]-]*))*",x)]
    print('=====',a,len(L)); print('\n'.join(x[:210] for x in L))
