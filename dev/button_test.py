# the button for people: the right picture for each kind
import re
s=open('hearth_test.py').read(); src=open('Pathlight/Item.lua').read()
from PIL import Image
im=Image.open('Pathlight/button.tga'); assert im.size==(256,128) and im.mode=='RGBA'
for i in (0,1,2,4,5,6,7):
    a=im.crop((i%4*64,i//4*64,i%4*64+64,i//4*64+64)).getchannel('A'); assert a.getextrema()[1]>100,i
    assert i<3 or max(a.crop((0,0,64,1)).getextrema())<40  # nothing runs over into the next one
a=im.crop((0,0,64,64)).getchannel('A'); assert a.getpixel((32,32))==0 and a.getpixel((32,4))==255
assert not re.search('GossipFrame',src)
print('button ok')
