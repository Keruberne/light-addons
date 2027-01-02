"""Svenska.lua of every addon from sv/txt: common.txt and its own (English, tab, Swedish), and the levelling notes for Pathlight."""
import re,os
B='/home/claude/build/'; T=B+'sv/txt/'
def pairs(n):
    out=[]
    for i,l in enumerate(open(T+n,encoding='utf8'),1):
        l=l.rstrip('\n')
        if not l: continue
        assert l.count('\t')==1,(n,i,l); e,s=l.split('\t'); assert e==e.strip() or n!='x',(n,i); out.append((e.strip().lstrip(':, '),s.strip().lstrip(':, ')))
    return out
def kinds(s): return re.findall(r'%[sd]|\d+',re.sub(r'%%|%\.0f','',s))
def check(e,s):
    if '{' in s: return
    k=kinds(e); i=0
    for p in re.findall(r'%[sd]',re.sub(r'%%|%\.0f','',s)):
        assert i<len(k) and k[i]==p,('placeholders',e,s); i+=1
    assert i==len([x for x in k if x[0]=='%']),('number of placeholders',e,s)
def build():
    common=pairs('common.txt')
    for a in ('Pathlight','Lootlight','Professionlight','Talentlight','Encounterlight','Combolight','AnsheUI','Friendlight','Threatlight','Baglight'):
        L=pairs(a.lower()+'.txt'); 
        if a=='Pathlight': L+=pairs('notes.txt')
        have={e for e,_ in L}; L+=[(e,s) for e,s in common if e not in have]
        d={}
        for e,s in L:
            assert d.get(e,s)==s,('twice',a,e); d[e]=s; check(e,s)
        t='\n'.join('%s\t%s'%x for x in d.items()); assert ']==]' not in t
        open(B+a+'/Svenska.lua','w',encoding='utf8').write('-- The Swedish texts, made by dev/sv/build.py. English, tab, Swedish; Menu.lua looks them up. Copyright (C) 2026, GPL-3.0-only.\nlocal _, ns = ...\nns.SvText = [==[\n'+t+'\n]==]\n')
        p=B+a+'/'+a+'.toc'; c=open(p,encoding='utf8').read()
        if 'Svenska.lua' not in c:
            c=c.replace('\nMenu.lua\n','\nMenu.lua\nSvenska.lua\n'); 
        if 'LightLang' not in c:
            if '## SavedVariables:' in c: c=c.replace('## SavedVariables: ','## SavedVariables: LightLang, ')
            else: c=c.replace('## SavedVariablesPerCharacter','## SavedVariables: LightLang\n## SavedVariablesPerCharacter')
        assert 'LightLang' in c and 'Svenska.lua' in c; open(p,'w',encoding='utf8').write(c)
        print(a,len(d),len(t)//1024,'KB')
if __name__=='__main__': build()
