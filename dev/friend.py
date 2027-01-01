"""The three signs of Friendlight: Friendlight/signs.tga, 256x64: a heart (friend), a banner (guild), two people (played together). Drawn with the tools of button.py."""
from PIL import Image
import math
from button import mask,sign,finish,P,S
def heart():
    pts=[]
    for i in range(200):
        t=i/200*2*math.pi; pts.append((32+1.45*16*math.sin(t)**3,29-1.45*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))))
    im,a,_=sign(mask(lambda d:d.polygon(P(pts),fill=255)),(255,122,150),(206,30,74),(255,226,234)); return finish(im,a)
def banner():
    im,a,_=sign(mask(lambda d:(d.polygon(P([(16,12),(48,12),(48,54),(32,44),(16,54)]),fill=255),d.rounded_rectangle([10*S,7*S,54*S,14*S],3*S,fill=255))),(130,240,120),(36,140,50),(232,255,226)); return finish(im,a)
def people():
    def one(x,y,k): return lambda d:(d.ellipse([(x-7.5*k)*S,(y-7.5*k)*S,(x+7.5*k)*S,(y+7.5*k)*S],fill=255),d.pieslice([(x-13*k)*S,(y+9*k)*S,(x+13*k)*S,(y+45*k)*S],180,360,fill=255))
    a1,m1,_=sign(mask(one(42,21,.95)),(120,190,255),(40,100,190),(226,242,255)); a2,m2,_=sign(mask(one(23,26,1)),(150,214,255),(54,124,214),(236,248,255))
    from PIL import ImageChops
    im=a1.copy(); im.paste(a2,(0,0),m2); return finish(im,ImageChops.lighter(m1,m2))
def tank():
    o=[(32,8),(53,14),(52,33),(44,46),(32,56),(20,46),(12,33),(11,14)]; im,a,_=sign(mask(lambda d:d.polygon(P(o),fill=255)),(130,190,255),(36,84,180),(232,244,255)); t=finish(im,a)
    im,a,_=sign(mask(lambda d:d.polygon(P([(32,17),(44,20.5),(43,32),(38,40),(32,46),(26,40),(21,32),(20,20.5)]),fill=255)),(240,246,255),(168,186,214),(255,255,255)); t.alpha_composite(finish(im,a)); return t
def healer(): im,a,_=sign(mask(lambda d:(d.rounded_rectangle([24*S,8*S,40*S,56*S],4*S,fill=255),d.rounded_rectangle([8*S,24*S,56*S,40*S],4*S,fill=255))),(150,246,140),(34,150,60),(238,255,232)); return finish(im,a)
if __name__=='__main__':
    im=Image.new('RGBA',(128,64),(0,0,0,0)); im.paste(tank(),(0,0)); im.paste(healer(),(64,0)); im.save('Friendlight/roles.tga',compression=None)
    bg=Image.new('RGBA',(128,64),(70,80,60,255)); bg.alpha_composite(im); o=Image.new('RGBA',(600,256)); o.paste(bg.resize((512,256),Image.LANCZOS)); o.paste(bg.resize((44,22),Image.LANCZOS),(530,20)); o.save('/tmp/roles.png')
    im=Image.new('RGBA',(256,64),(0,0,0,0))
    for i,p in enumerate((heart,banner,people)): im.paste(p(),(i*64,0))
    im.save('Friendlight/signs.tga',compression=None); print('signs',im.size)
    bg=Image.new('RGBA',(256,64),(196,140,80,255)); bg.alpha_composite(im); o=Image.new('RGBA',(1024,256)); o.paste(bg.resize((1024,256),Image.LANCZOS)); s=bg.resize((88,22),Image.LANCZOS); o.paste(s,(900,10)); o.save('/tmp/signs.png')
