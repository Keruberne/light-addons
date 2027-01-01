"""The pictures of Pathlight's button: Pathlight/button.tga, 256x128, drawn large and made smaller.
Above: the gold frame, its light when the mouse is over it, and its dark ground. Below: a !, a ?, a purse, a speech bubble."""
from PIL import Image,ImageDraw,ImageFilter,ImageChops
import math
S=8; N=64*S
def mask(fn):
    m=Image.new('L',(N,N),0); fn(ImageDraw.Draw(m)); return m
def rr(a,r): return mask(lambda d: d.rounded_rectangle([a*S,a*S,N-1-a*S,N-1-a*S],r*S,fill=255))
def sub(a,b): return ImageChops.subtract(a,b)
def grade(top,bottom):
    g=Image.new('RGB',(1,N)); g.putdata([tuple(int(t+(b-t)*y/N) for t,b in zip(top,bottom)) for y in range(N)]); return g.resize((N,N))
def put(im,m,col): im.paste(col if isinstance(col,Image.Image) else Image.new('RGB',(N,N),col),(0,0),m)
def finish(im,a): im=im.convert('RGBA'); im.putalpha(a); return im.resize((64,64),Image.LANCZOS)
def frame():
    im=Image.new('RGB',(N,N)); out=rr(1,11); put(im,out,(18,10,4))
    put(im,rr(2.4,10),grade((255,226,140),(122,74,22)))      # the light edge, from above
    put(im,rr(3.8,9),grade((214,160,64),(150,98,34)))         # the gold
    put(im,rr(5.8,7.5),grade((110,66,20),(246,208,120)))      # the inner edge, lit from below
    put(im,rr(7,6.5),(14,8,4))
    return finish(im,sub(out,rr(8,6)))
def light():
    a=sub(rr(2,10.5),rr(8,6)); inside=sub(rr(8,6),rr(8,6).filter(ImageFilter.GaussianBlur(5*S)))
    return finish(Image.new('RGB',(N,N),(255,236,170)),ImageChops.lighter(a.point(lambda v:v*150//255),inside.point(lambda v:min(255,v))))
def ground():
    g=Image.new('RGB',(N,N)); px=Image.radial_gradient('L').resize((N,N)); put(g,Image.new('L',(N,N),255),(14,11,10)); g.paste(Image.new('RGB',(N,N),(74,52,30)),(0,0),px.point(lambda v:max(0,255-int(v*1.45))))
    return finish(g,rr(6,8))
def grow(m,n): 
    for _ in range(n): m=m.filter(ImageFilter.MaxFilter(9))
    return m
def sign(m,top,bottom,shine=(255,250,214)):
    """a shape with a dark edge, a light from above and a soft shadow"""
    im=Image.new('RGB',(N,N)); edge=grow(m,4); put(im,edge,(30,14,2)); put(im,m,grade(top,bottom))
    hi=sub(m,ImageChops.offset(m,int(1.3*S),int(1.6*S))); put(im,hi.filter(ImageFilter.GaussianBlur(S*.5)),shine)
    lo=sub(m,ImageChops.offset(m,-int(1.2*S),-int(1.5*S))); put(im,lo.filter(ImageFilter.GaussianBlur(S*.5)).point(lambda v:v*150//255),tuple(c*55//100 for c in bottom))
    shadow=ImageChops.offset(edge,0,2*S).filter(ImageFilter.GaussianBlur(2*S)).point(lambda v:v*170//255)
    return im,ImageChops.lighter(edge,shadow),edge
GOLD=((255,222,70),(238,146,10))
def P(l): return [(x*S,y*S) for x,y in l]
def bang():
    def f(d):
        d.polygon(P([(25.5,16),(38.5,16),(35.5,39),(28.5,39)]),fill=255); d.ellipse([25.4*S,10.5*S,38.6*S,21*S],fill=255); d.ellipse([28.4*S,36*S,35.6*S,41.5*S],fill=255); d.ellipse([26.6*S,44*S,37.4*S,54.5*S],fill=255)
    im,a,_=sign(mask(f),*GOLD); return finish(im,a)
def ask():
    def f(d):
        pts=[]
        for i in range(0,101): # the bow, then down to the foot
            t=math.radians(-172+i*2.22); pts.append((32+9.5*math.cos(t),21.5+8.6*math.sin(t)))
        x,y=pts[-1]
        for i in range(1,31):
            u=i/30; pts.append(((1-u)**2*x+2*u*(1-u)*32+u*u*32,(1-u)**2*y+2*u*(1-u)*(y+3)+u*u*39.5))
        for x,y in pts: d.ellipse([(x-4.1)*S,(y-4.1)*S,(x+4.1)*S,(y+4.1)*S],fill=255)
        d.ellipse([26.6*S,46*S,37.4*S,56*S],fill=255)
    im,a,_=sign(mask(f),*GOLD); return finish(im,a)
def purse():
    body=mask(lambda d:(d.ellipse([13*S,23*S,51*S,54*S],fill=255),d.polygon(P([(26,20),(38,20),(46,32),(18,32)]),fill=255)))
    top=mask(lambda d:d.polygon(P([(22,10),(27,13),(32,9.5),(37,13),(42,10),(37.5,20),(26.5,20)]),fill=255))
    im,a,_=sign(ImageChops.lighter(body,top),(196,128,66),(112,60,24),(240,190,130))
    band=mask(lambda d:d.rounded_rectangle([24*S,18.5*S,40*S,22.5*S],2*S,fill=255)); put(im,grow(band,1),(40,20,4)); put(im,band,grade((255,232,120),(150,80,0)))
    coin=mask(lambda d:d.ellipse([23*S,29*S,41*S,47*S],fill=255)); put(im,grow(coin,2),(50,24,4)); put(im,coin,grade((255,240,130),(200,110,0)))
    ring=sub(mask(lambda d:d.ellipse([25.4*S,31.4*S,38.6*S,44.6*S],fill=255)),mask(lambda d:d.ellipse([26.8*S,32.8*S,37.2*S,43.2*S],fill=255))); put(im,ring,(160,92,10))
    return finish(im,a)
def bubble():
    m=mask(lambda d:(d.rounded_rectangle([11*S,13*S,53*S,43*S],13*S,fill=255),d.polygon(P([(19,38),(33,42),(17,54)]),fill=255)))
    im,a,_=sign(m,(255,252,240),(206,190,156),(255,255,255))
    for x in (22,32,42): put(im,mask(lambda d:d.ellipse([(x-3)*S,25*S,(x+3)*S,31*S],fill=255)),(110,70,24))
    return finish(im,a)
im=Image.new('RGBA',(256,128),(0,0,0,0))
for i,p in enumerate((frame,light,ground,None,bang,ask,purse,bubble)):
    if p: im.paste(p(),(i%4*64,i//4*64))
if __name__=='__main__':
    im.save('Pathlight/button.tga',compression=None); print('button',im.size)
