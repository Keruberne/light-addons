import re,glob,json,sys
SKIP=('Routes','Keep.lua','Walk.lua','Data.lua','Stand','Builds','Spells')
def texts(A):
    seen=[]; 
    for f in sorted(glob.glob('/home/claude/build/'+A+'/*.lua')):
        if any(k in f for k in SKIP) or 'Svenska' in f: continue
        s=open(f,encoding='utf8').read(); s=re.sub(r'(?m)^\s*--[^\n]*|[ \t]--[^\n"]*$','',s)
        for m in re.findall(r'"((?:[^"\\\n]|\\.)*)"',s):
            m=m.replace('\\n','\n').replace('\\"','"').replace('\\\\','\\')
            t=re.sub(r'\|c........|\|c%s|\|r|\|T.*?\|t|%[-.\d]*[sdfgu]|%%','',m).strip()
            if re.search(r"[A-Za-z']{2,}",t) and (re.search(r"[a-z']{2,} [a-z']{2,}",t,re.I) or re.fullmatch(r"[\W\d]*[A-Z][a-z]+[\W\d]*",t) or re.search(r'%[sd]',m) and re.search(r'[a-z]{3}',t) or re.match(r'^[,. ]',m) and re.search('[a-z]{3}',t)):
                if not re.search(r'^(TOP|BOTTOM|LEFT|RIGHT|Interface|Game[FT]|UI[A-Z]|INVTYPE|\^|%[a-zA-Z])|\\\\|Template|^[a-zA-Z]+(Frame|Button)$|/targetexact|\(\[?%|\[\^|\(\.|%%[adsw][+*-]|%[ads][+*]',m) and m not in seen: seen.append(m)
    return seen
if __name__=='__main__':
    L=texts(sys.argv[1]); json.dump(L,open('/home/claude/build/sv/%s.json'%sys.argv[1],'w'))
    for i,t in enumerate(L): print(i,t.replace('\n','⏎'))
