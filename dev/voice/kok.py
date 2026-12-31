import numpy as np,onnxruntime as o,time,re,wave,warnings; warnings.filterwarnings('ignore')
from piper.phonemize_espeak import EspeakPhonemizer
D='/tmp/tts/kokoro-en-v0_19/'
TOK={}
for l in open(D+'tokens.txt',encoding='utf8'):
    l=l.rstrip('\n'); k,i=l.rsplit(' ',1); TOK[k if k else ' ']=int(i)
so=o.SessionOptions(); so.intra_op_num_threads=2
S=o.InferenceSession(D+'model.onnx',so); VO=np.fromfile(D+'voices.bin',np.float32).reshape(-1,511,1,256); E=EspeakPhonemizer()
import json
def ph(t,l='en-us'):
    s=' '.join(''.join(x) for x in E.phonemize(l,t)) ; return s.replace('ʲ','j').replace('r','ɹ').replace('x','k').replace('ɬ','l')
def talk(t,sid=1,speed=.92,l='en-us'):
    p=ph(t,l); ids=[TOK[c] for c in p if c in TOK][:508]
    a=S.run(None,{S.get_inputs()[0].name:np.array([[0]+ids+[0]],np.int64),S.get_inputs()[1].name:VO[sid][len(ids)],S.get_inputs()[2].name:np.array([speed],np.float32)})[0]
    return np.asarray(a).reshape(-1),24000
def save(a,r,f):
    w=wave.open(f,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(r); w.writeframes((np.clip(a,-1,1)*32767).astype(np.int16).tobytes()); w.close()
if False:
    print([(i.name,i.shape,i.type) for i in S.get_inputs()],VO.shape,len(TOK))
    T=["Hi! This is how I sound when I read your tips.","You start on the mesa of Camp Narache.","Grull Hawkwind and the chief stand by the big tent in the middle.","Chakuyak, a lone wolf, prowls the plains west of the village.","Careful: Ghost Howl, a rare white wolf, roams the plains too: leave it be.","Adult Plainstriders graze around the well: they drop the Tender Strider Meat for Kyle."]
    print(ph(T[3]),[c for c in set(''.join(ph(x) for x in T)) if c not in TOK])
    for n,i,l in (('bella',1,'en-us'),('emma',7,'en-us')):
        t=time.time(); q=[]
        for x in T: a,r=talk(x,i,l=l); q+=[a,np.zeros(int(r*.35),np.float32)]
        a=np.concatenate(q); print(n,round(len(a)/r,1),'s in',round(time.time()-t,1)); save(a,r,n+'.wav')
