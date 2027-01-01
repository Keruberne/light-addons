"""The pictures of An'she UI: a ring, a crown with spikes for elites, a star for rares, a cat's head for Prowl."""
import struct,math
from PIL import Image,ImageDraw,ImageFilter,ImageChops
S=8; OUT='/home/claude/build/AnsheUI/'
def save(im,n,w):
    im=im.resize((w,w),Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM); r,g,b,a=im.split()
    open(OUT+n+'.tga','wb').write(struct.pack('<BBBHHBHHHHBB',0,0,2,0,0,0,0,0,w,w,32,8)+Image.merge('RGBA',(b,g,r,a)).tobytes())
def circle(d,c,r,f): d.ellipse((c-r,c-r,c+r,c+r),fill=f)
def grade(mask,w): # light above, darker below: looks like metal when tinted
    g=Image.new('L',(1,w)); g.putdata([int(255-95*i/w) for i in range(w)]); g=g.resize((w,w)); return Image.merge('RGBA',(g,g,g,mask))
W=64*S; c=W/2
m=Image.new('L',(W,W),0); d=ImageDraw.Draw(m); circle(d,c,c*.98,255); circle(d,c,c*.82,0); save(grade(m,W),'ring',64)
W=128*S; c=W/2; r=c*.70 # the ring of 30 + 2*3 lies inside 30 + 2*9
m=Image.new('L',(W,W),0); d=ImageDraw.Draw(m); circle(d,c,r+c*.06,255)
for k in range(9): # long spikes above and at the left, as a dragon's back
    a=math.radians(-205+k*22); big=c*(.99 if k%2==0 else .9); x=.085
    d.polygon([(c+math.cos(a+x)*r,c+math.sin(a+x)*r),(c+math.cos(a)*big,c+math.sin(a)*big),(c+math.cos(a-x)*r,c+math.sin(a-x)*r)],fill=255)
circle(d,c,r-c*.03,0); im=grade(m,W)
dark=Image.new('RGBA',(W,W),(0,0,0,0)); dark.putalpha(m.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(10)).point(lambda v:int(v*.8))); hole=Image.new('L',(W,W),255); circle(ImageDraw.Draw(hole),c,r-c*.03,0)
dark.putalpha(ImageChops.multiply(dark.getchannel('A'),hole)); save(Image.alpha_composite(dark,im),'crown',128)
W=32*S; c=W/2
def star(R): return [(c+math.cos(math.radians(-90+36*i))*(R if i%2==0 else R*.45),c+math.sin(math.radians(-90+36*i))*(R if i%2==0 else R*.45)) for i in range(10)]
im=Image.new('RGBA',(W,W),(0,0,0,0)); d=ImageDraw.Draw(im); d.polygon(star(c*.99),fill=(10,14,26,255)); d.polygon(star(c*.72),fill=(226,236,255,255)); save(im,'star',32)
W=64*S; k=W/58; P=lambda *p:[(x*k,y*k) for x,y in p]
im=Image.new('RGBA',(W,W),(0,0,0,0)); g=Image.new('L',(W,W),0); circle(ImageDraw.Draw(g),W/2,W*.34,150); g=g.filter(ImageFilter.GaussianBlur(W*.1)); im=Image.composite(Image.new('RGBA',(W,W),(46,64,138,255)),Image.new('RGBA',(W,W),(12,16,38,255)),g)
d=ImageDraw.Draw(im); head=P((11,46),(9.5,36),(9.5,24),(11,15),(14,7),(23,17),(29,16),(35,17),(44,7),(47,15),(48.5,24),(48.5,36),(47,46),(39,51),(29,53),(19,51)); d.polygon(head,fill=(5,6,14,255)); d.line(head+head[:1],fill=(127,168,255,255),width=int(1.4*k),joint='curve')
for s in(1,-1):
    e=P(*[(29+s*(x-29),y) for x,y in((15,28),(20,26.5),(24.5,29),(26,32.5),(21,33),(17,31))]); d.polygon(e,fill=(255,226,122,255)); d.ellipse([v*k for v in(29-s*8-1,26.6,29-s*8+1,33)],fill=(5,6,14,255))
save(im,'prowl',64)
# the bars: lighter above, a soft edge below, tinted by the addon
im=Image.new('RGBA',(64*S,64*S)); px=Image.new('L',(1,64*S)); px.putdata([int(255*(1-.12*(y/(64*S))-(.30*max(0,(y/(64*S)-.5)*2)**1.5))*(1 if y>3*S else .92)) for y in range(64*S)]); px=px.resize((64*S,64*S)); save(Image.merge('RGBA',(px,px,px,Image.new('L',(64*S,64*S),255))),'bar',64)
