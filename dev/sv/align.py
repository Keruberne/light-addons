import sys,re
a=[l.rstrip('\n') for l in open(sys.argv[1],encoding='utf8')]; b=[l.rstrip('\n') for l in open(sys.argv[2],encoding='utf8')]
W=lambda s:{w for w in re.findall(r"[A-Z][a-z']{3,}",s)}-set('Back From Head Cast Follow Then Careful Train Leave Buy Die Your These'.split())
for i,(x,y) in enumerate(zip(a,b),1):
    k=[w for w in W(x) if w.replace("'s",'') not in y]; n=W(x)
    if n and len(k)>len(n)*0.6 and len(n)>1: print(i,x[:70],'||',y[:70],k[:5])
print(len(a),len(b))
