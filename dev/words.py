"""Combolight/word-*.tga: the words above the box of Rip. Pictures, as only a status bar can hold them back until five points: that number is
hidden in a fight, and a status bar from four to five fills itself."""
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',23)
for name,text in {'apply':'Apply Rip','refresh':'Refresh Rip','bite':'Ferocious Bite','apply-sv':'Använd Rip','refresh-sv':'Förnya Rip'}.items():
    im=Image.new('RGBA',(256,32),(0,0,0,0)); d=ImageDraw.Draw(im); w=d.textlength(text,font=F); assert w<250,(text,w)
    d.text(((256-w)/2,1),text,font=F,fill=(255,209,0,255),stroke_width=2,stroke_fill=(20,12,4,255)); im.save('Combolight/word-%s.tga'%name)
