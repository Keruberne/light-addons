"""The arrow on gear in the bags: Lootlight/arrow.tga, white with a black edge, so that the game can give it any colour."""
from PIL import Image,ImageDraw,ImageFilter
S=8; W=64*S
def pts(g): # a broad arrow up; g: how much is added all round, by the filter below
    return [(32,6),(58,34),(44,34),(44,58),(20,58),(20,34),(6,34)]
m=Image.new('L',(W,W),0); ImageDraw.Draw(m).polygon([(x*S,y*S) for x,y in pts(0)],fill=255)
def grow(im,n):
    for _ in range(n): im=im.filter(ImageFilter.MaxFilter(9))
    return im
def shrink(im,n):
    for _ in range(n): im=im.filter(ImageFilter.MinFilter(9))
    return im
body=shrink(m,3); edge=grow(m,6) # the black edge is thick: the icon is drawn at about a third of this size
shade=Image.new('L',(1,W)); shade.putdata([int(255-15*y/W) for y in range(W)]); shade=shade.resize((W,W))
im=Image.composite(shade,Image.new('L',(W,W),0),body); im=Image.merge('RGBA',(im,im,im,edge)).resize((64,64),Image.LANCZOS)
if __name__=='__main__': im.save('Lootlight/arrow.tga',compression=None); print('arrow',im.size)
