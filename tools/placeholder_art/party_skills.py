# Draws the icons for the five party skills. Run from the project folder: python3 tools/placeholder_art/party_skills.py
import os, math
from PIL import Image, ImageDraw
I=os.path.dirname(os.path.abspath(__file__))+'/../../assets/icons/'
D=(38,24,48,255)
def sheet(): im=Image.new('RGBA',(32,32)); return im,ImageDraw.Draw(im)
def outline(im):
    p=im.load(); o=im.copy(); q=o.load()
    for y in range(32):
        for x in range(32):
            if p[x,y][3]: continue
            if any(0<=x+a<32 and 0<=y+b<32 and p[x+a,y+b][3] for a,b in((1,0),(-1,0),(0,1),(0,-1))): q[x,y]=D
    return o
def glow(d,c,rays=8,r=(12,15),mid=(16,16)): # a little light, the sign that it's shared
    for i in range(rays):
        a=i*math.tau/rays+.39
        d.line([(mid[0]+math.cos(a)*r[0],mid[1]+math.sin(a)*r[0]),(mid[0]+math.cos(a)*r[1],mid[1]+math.sin(a)*r[1])],fill=c,width=2)
def shield(d,x,y,w,h,c,l,s):
    d.polygon([(x,y),(x+w,y),(x+w,y+h*.55),(x+w/2,y+h),(x,y+h*.55)],fill=c)
    d.polygon([(x,y),(x+w/2,y),(x+w/2,y+h),(x,y+h*.55)],fill=l)
    d.line([(x+w/2,y+1),(x+w/2,y+h-1)],fill=s,width=2)
# Hold the Line: three shields, edge to edge
im,d=sheet()
shield(d,2,10,11,15,(122,40,40),(176,62,54),(240,196,90)); shield(d,19,10,11,15,(122,40,40),(176,62,54),(240,196,90))
shield(d,9,5,14,21,(178,52,48),(226,92,70),(255,224,128)); outline(im).save(I+'hold_the_line.png')
# Pathfinder: a compass needle on a green road
im,d=sheet()
d.ellipse((4,4,27,27),fill=(60,104,58)); d.ellipse((7,7,24,24),fill=(214,234,168)); 
d.polygon([(22,8),(18,18),(13,13)],fill=(226,74,60)); d.polygon([(9,23),(13,13),(18,18)],fill=(70,80,104))
for x,y in((15,5),(15,25),(5,15),(25,15)): d.rectangle((x,y,x+1,y+1),fill=(255,240,160))
outline(im).save(I+'pathfinder.png')
# Light Fingers: a hand over a coin
im,d=sheet()
d.ellipse((14,15,29,29),fill=(206,142,44)); d.ellipse((16,17,27,27),fill=(255,214,96)); d.rectangle((20,19,22,25),fill=(206,142,44))
d.polygon([(3,3),(13,5),(17,13),(12,18),(5,14)],fill=(106,70,150))
for a,b in(((12,6),(22,10)),((14,10),(21,16)),((11,14),(15,20))): d.line([a,b],fill=(236,188,150),width=3)
d.line([(3,3),(8,16)],fill=(150,110,200),width=2); outline(im).save(I+'light_fingers.png')
# Ley Line: a crystal where three lines cross
im,d=sheet()
for a in(0,60,120):
    r=math.radians(a+20); d.line([(16-math.cos(r)*14,17-math.sin(r)*13),(16+math.cos(r)*14,17+math.sin(r)*13)],fill=(92,150,255),width=3)
    d.line([(16-math.cos(r)*13,17-math.sin(r)*12),(16+math.cos(r)*13,17+math.sin(r)*12)],fill=(190,230,255),width=1)
d.polygon([(16,4),(22,13),(19,26),(13,26),(10,13)],fill=(74,92,214)); d.polygon([(16,4),(16,26),(13,26),(10,13)],fill=(140,176,255)); d.line([(13,12),(14,20)],fill=(240,250,255),width=1)
outline(im).save(I+'ley_line.png')
# Sea Shanty: a concertina and a note
im,d=sheet()
d.rectangle((3,13,8,26),fill=(170,58,44)); d.rectangle((20,13,25,26),fill=(170,58,44))
for i,x in enumerate(range(9,20,2)): d.rectangle((x,14+i%2,x+1,25-i%2),fill=(246,232,196) if i%2 else (196,150,96))
for y in(16,19,22): d.point([(5,y),(6,y),(22,y),(23,y)],fill=(255,224,128))
d.line([(24,10),(24,3)],fill=(127,224,255),width=2); d.line([(24,3),(29,5)],fill=(127,224,255),width=2); d.ellipse((20,8,25,12),fill=(127,224,255))
outline(im).save(I+'sea_shanty.png')
# The Cinder Drake's drops: two recolors with the ember dye, and a scale
exec(open(os.path.dirname(os.path.abspath(__file__))+'/outfits.py').read().split("WORN=")[0].replace('import re, math, os, sys','import re'))
ramps[1]=[[66,18,20],[222,84,43],[255,209,140]] # the ember dye, which the shader keeps as its default
dye(Image.open(I+'alphafang_ring.png'),1,.85).save(I+'emberheart_ring.png')
dye(Image.open(I+'buzzard_cloak.png'),1,.85).save(I+'drakewing_mantle.png')
im,d=sheet()
for x,y,s in((10,4,13),(4,12,13),(15,13,14)):
    d.polygon([(x,y),(x+s,y),(x+s,y+s*.55),(x+s/2,y+s),(x,y+s*.55)],fill=(132,44,48)); d.polygon([(x+1,y+1),(x+s*.55,y+1),(x+s/2,y+s-2),(x+1,y+s*.5)],fill=(206,86,52)); d.line([(x+2,y+2),(x+s*.4,y+2)],fill=(255,190,110),width=1); d.line([(x+s/2,y+2),(x+s/2,y+s-2)],fill=(94,26,40),width=1)
outline(im).save(I+'drake_scale.png')
