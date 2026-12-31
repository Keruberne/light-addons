"""Pathlight Voice: the levelling tips read aloud. python3 voice/make.py <out folder> <voice: bella|emma> <section> ...
Needs the Kokoro model (Apache-2.0) in /tmp/tts/kokoro-en-v0_19, from the sherpa-onnx releases on GitHub (tts-models), onnxruntime,
piper-tts (for espeak's sounds) and ffmpeg. A tip that has its sound already is left alone; sounds without a tip are removed."""
import sys,os,re,subprocess,glob,json,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,'/home/claude/build/sv')
import kok; from notes import notes
SAY={'nˈæɹeɪk':'nəɹˈɑːtʃi','dˈʊɹɹoʊɾɚ':'dˈʊɹoʊtˌɑːɹ','ˈɔːɹɡɹɪmɚ':'ˈɔːɹɡɹɪmˌɑːɹ','tɔːɹˈɑːdʒoʊ':'tɔːɹˈɑːhoʊ','ɹˈuːntoʊɾəm':'ɹˈuːntˌoʊɾəm','mˈækɹʊɹɹə':'məkɹˈʊɹə','jˈuːkɚ':'ˈuːkɔːɹ','ʒɚɹˈɛθə':'zʊɹˈiːθə'}
_ph=kok.ph
def ph(t,l='en-us'):
    p=_ph(t,l)
    for a,b in SAY.items(): p=p.replace(a,b)
    return p
kok.ph=ph
def key(s): # the same in Pathlight/UI.lua
    h=5381
    for b in s.encode('utf8'): h=(h*33+b)%4294967291
    return '%d-%d'%(h,len(s.encode('utf8')))
def spoken(t):
    t=t.replace('the The ','the ').replace('The The ','The ').replace("The Barrens'","the Barrens'")
    t=re.sub(r'\((/sit)\)','',t); t=t.replace('(Rank 2)','rank 2')
    t=re.sub(r'(\d+)-(\d+)',r'\1 to \2',t); t=re.sub(r'\((\d+)( to \d+)?((?:, [a-z ]+)?)\)',r', level \1\2\3,',t); t=re.sub(r'\(level ([^)]*)\)',r', level \1,',t)
    t=re.sub(r'at (\d+)\.(\d+),(\d+)\.(\d+) \(([^)]*)\)',r'here, \5,',t)
    t=re.sub(r'\s+([,.;:])',r'\1',t); t=re.sub(r',([.;:,])',r'\1',t); return re.sub(r'\s+',' ',t)
def split(t):
    out=[]
    for s in re.split(r'(?<=[.!?:;]) ',t):
        while len(s)>260 and ', ' in s[80:220]: i=s.index(', ',80)+1; out.append(s[:i]); s=s[i+1:]
        out.append(s)
    return [s for s in out if s.strip()]
def make(out,voice,keys):
    N={}
    for c,r in (({'MAGE'},{'Troll'}),({'HUNTER','DRUID'},{'Tauren'})):
        for s,t,n,f in notes(c,r):
            if s[0] in keys and n: N[key(n)]=n
    os.makedirs(out+'/s',exist_ok=True); L={}; new=0
    for i,(k,n) in enumerate(N.items()):
        f=out+'/s/%s.ogg'%k
        if not os.path.exists(f):
            q=[]
            for s in split(spoken(n)):
                a,r=kok.talk(s,{'bella':1,'emma':7}[voice]); q+=[a,np.zeros(int(r*(.35 if s[-1] in '.!?' else .2)),np.float32)]
            kok.save(np.concatenate(q),24000,'/tmp/one.wav'); new+=1
            subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/one.wav','-af','loudnorm=I=-18:TP=-2','-ar','24000','-c:a','libvorbis','-q:a','1',f],check=True)
        L[k]=float(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',f],capture_output=True,text=True).stdout)
    for f in glob.glob(out+'/s/*.ogg'):
        if os.path.basename(f)[:-4] not in L: os.remove(f)
    open(out+'/Index.lua','w').write('-- Which tips have a sound, and how many seconds it takes. Made by dev/voice/make.py.\nPathlightVoice = {\n'+''.join('\t["%s"] = %.1f,\n'%x for x in sorted(L.items()))+'}\n')
    print(len(L),'tips,',new,'new,',round(sum(L.values())/60,1),'minutes')
if __name__=='__main__': make(sys.argv[1],sys.argv[2],set(sys.argv[3:]))
