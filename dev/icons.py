"""The picture of each addon in the game's addon list: icon.tga, 64x64, in the gold frame of button.py."""
from PIL import Image,ImageChops
import math,re
from button import frame,ground,purse,mask,sign,finish,P,S,N
import friend
def poly(*ps): return mask(lambda d:[d.polygon(P(p),fill=255) for p in ps])
def done(m,t,b,hi=(255,250,220)): im,a,_=sign(m,t,b,hi); return finish(im,a)
def rot(ps,deg,c=(32,32)):
    a=math.radians(deg); return [(c[0]+(x-c[0])*math.cos(a)-(y-c[1])*math.sin(a),c[1]+(x-c[0])*math.sin(a)+(y-c[1])*math.cos(a)) for x,y in ps]
GOLD=((255,224,80),(236,146,14))
def arrow(): return done(poly(rot([(32,10),(50,52),(32,42),(14,52)],38)),*GOLD)
def hammer():
    a=done(poly(rot([(29,26),(35,26),(36,57),(28,57)],40)),(176,120,66),(108,66,30),(232,188,130)); b=done(poly(rot([(13,11),(47,11),(52,17),(52,26),(13,26)],40)),(214,222,232),(120,132,150),(255,255,255)); a.alpha_composite(b); return a
def star(): return done(poly([(32+math.cos(math.radians(-90+36*i))*(23 if i%2==0 else 10),34+math.sin(math.radians(-90+36*i))*(23 if i%2==0 else 10)) for i in range(10)]),(150,214,255),(50,110,220),(240,250,255))
def skull():
    m=mask(lambda d:(d.ellipse([13*S,10*S,51*S,45*S],fill=255),d.rounded_rectangle([21*S,36*S,43*S,54*S],4*S,fill=255)))
    for f in (lambda d:d.ellipse([18.5*S,23*S,29*S,35*S],fill=255),lambda d:d.ellipse([35*S,23*S,45.5*S,35*S],fill=255),lambda d:d.polygon(P([(32,34),(35,41),(29,41)]),fill=255),lambda d:[d.rectangle([x*S,46*S,(x+1.6)*S,55*S],fill=255) for x in (26.2,31.2,36.2)]): m=ImageChops.subtract(m,mask(f))
    return done(m,(252,246,230),(186,168,136),(255,255,255))
def lights():
    im=Image.new('RGBA',(64,64),(0,0,0,0))
    for i in range(5):
        a=math.radians(-90+72*i); x,y=32+15.5*math.cos(a),33+15.5*math.sin(a); im.alpha_composite(done(mask(lambda d:d.ellipse([(x-7)*S,(y-7)*S,(x+7)*S,(y+7)*S],fill=255)),(255,196,70),(226,60,20),(255,246,200)))
    return im
def shield():
    o=[(32,9),(52,15),(51,33),(44,46),(32,56),(20,46),(13,33),(12,15)]; a=done(poly(o),(250,110,84),(170,28,24),(255,214,200)); h=done(poly([(32,9),(32,56),(20,46),(13,33),(12,15)]),(120,226,120),(34,130,54),(226,255,222)); a.alpha_composite(h); return a
def sun():
    c=32; r=[]
    for i in range(24): a=math.radians(15*i-90); q=23 if i%2==0 else 15; r.append((c+math.cos(a)*q,c+math.sin(a)*q))
    a=done(poly(r),(255,214,70),(240,120,10)); a.alpha_composite(done(mask(lambda d:d.ellipse([21*S,21*S,43*S,43*S],fill=255)),(255,240,140),(250,170,30))); return a
def bag():
    L=((206,142,84),(112,66,32),(244,206,160)); rr=lambda x,y,X,Y,r:mask(lambda d:d.rounded_rectangle([x*S,y*S,X*S,Y*S],r*S,fill=255))
    im=done(ImageChops.subtract(rr(26,8,38,24,6),rr(29.5,11.5,34.5,24,2.5)),*L)
    for p in (rr(9,34,22,53,5),rr(42,34,55,53,5)): im.alpha_composite(done(p,(168,108,60),(92,54,26),(220,180,134))) # pockets at the sides
    im.alpha_composite(done(rr(15,14,49,56,11),*L)); im.alpha_composite(done(rr(21,40,43,53,4),(186,124,72),(104,62,30),(236,196,148)))
    im.alpha_composite(done(ImageChops.lighter(rr(14,13,50,29,11),poly([(14,22),(50,22),(47,33),(32,38),(17,33)])),(150,88,46),(84,46,20),(214,164,112))) # the flap
    im.alpha_composite(done(rr(28.5,31,35.5,43,2),*GOLD)); return im
ALL={'Pathlight':arrow,'Lootlight':purse,'Professionlight':hammer,'Talentlight':star,'Encounterlight':skull,'Combolight':lights,'Friendlight':friend.heart,'Threatlight':shield,'AnsheUI':sun,'Baglight':bag}
if __name__=='__main__':
    sheet=Image.new('RGBA',(10*132,180),(24,24,26,255))
    for i,(n,f) in enumerate(ALL.items()):
        t=ground(); t.alpha_composite(f()); t.alpha_composite(frame()); t.save(n+'/icon.tga',compression=None)
        p=n+'/'+n+'.toc'; s=open(p).read()
        if '## Category' not in s: s=re.sub(r'(?m)^(## Version:.*)$',lambda m:m[1]+'\n## Category: Light addons',s,count=1); open(p,'w').write(s) # together in the game's list
        if 'IconTexture' not in s: s=re.sub(r'(?m)^(## Version:.*)$',lambda m:m[1]+'\n## IconTexture: Interface\\AddOns\\%s\\icon.tga'%n,s,count=1); assert 'IconTexture' in s; open(p,'w').write(s)
        sheet.alpha_composite(t.resize((120,120),Image.LANCZOS),(i*132+6,6)); sheet.alpha_composite(t.resize((20,20),Image.LANCZOS),(i*132+56,146))
    sheet.save('/tmp/icons.png'); print('icons',len(ALL))
