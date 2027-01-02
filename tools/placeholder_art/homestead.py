# Wood and shingle tiles, icons for Carpentry, the house and the new monsters' treasures, and the nametag stickers.
# Run from the project folder, after risen.js and risen.py: python3 tools/placeholder_art/homestead.py
import os, math, random
from PIL import Image, ImageDraw
H=os.path.dirname(os.path.abspath(__file__)); I=H+'/../../assets/icons/'; T=H+'/../../assets/tiles/'
# ---- tiles: the planks and roof in gray, so the game can paint them any wood
def gray(src,out,lift):
    im=Image.open(T+src).convert('RGB'); g=[.3*r+.59*a+.11*b for r,a,b in im.getdata()]; mean=sum(g)/len(g)
    im2=Image.new('RGB',im.size); im2.putdata([tuple([int(max(0,min(255,lift+(v-mean)*1.25)))]*3) for v in g]); im2.save(T+out)
gray('planks.png','boards.png',214); gray('roof.png','shingle.png',200)
# ---- icons
D=(38,24,48,255)
def sheet(): im=Image.new('RGBA',(32,32)); return im,ImageDraw.Draw(im)
def outline(im):
    p=im.load(); o=im.copy(); q=o.load()
    for y in range(32):
        for x in range(32):
            if p[x,y][3]: continue
            if any(0<=x+a<32 and 0<=y+b<32 and p[x+a,y+b][3] for a,b in((1,0),(-1,0),(0,1),(0,-1))): q[x,y]=D
    return o
def save(im,n): outline(im).save(I+n+'.png')
mix=lambda a,b,t: tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))+(255,)
hx=lambda s: tuple(int(s[i:i+2],16) for i in(1,3,5))
WOOD={'oak_log':'#b8804c','elm_log':'#a98c60','maple_log':'#c0623c','pine_log':'#6e5868','ironpalm_log':'#d8a45c','acacia_log':'#e8b848','bloodwood_log':'#a02c40','petrified_log':'#b0acc8'}
for n,c in WOOD.items():
    c=hx(c); im,d=sheet()
    for i,(x,y) in enumerate(((3,20),(5,13),(2,6))): # three boards, stacked a little carelessly
        d.polygon([(x,y+3),(x+19,y-2),(x+26,y+1),(x+7,y+6)],fill=mix(c,(255,255,255),.3)); d.polygon([(x,y+3),(x+7,y+6),(x+7,y+9),(x,y+6)],fill=mix(c,(40,20,40),.45)); d.polygon([(x+7,y+6),(x+26,y+1),(x+26,y+4),(x+7,y+9)],fill=mix(c,(40,20,40),.15))
        d.line([(x+6,y+3),(x+18,y)],fill=mix(c,(40,20,40),.1)); d.line([(x+11,y+4),(x+21,y+1)],fill=mix(c,(40,20,40),.1))
    save(im,n+'_plank')
im,d=sheet()
for x,y,a in((8,6,.5),(15,4,.2),(22,7,-.3),(12,16,-.5),(21,17,.4)):
    e=(x+math.sin(a)*11,y+math.cos(a)*11); d.line([(x,y),e],fill=(206,122,70),width=2); d.line([(x-3,y+1),(x+3,y-1)],fill=(255,186,130),width=2)
save(im,'copper_nails')
im,d=sheet(); S=(150,154,176); L=(206,212,230)
d.rectangle((3,5,12,15),fill=S); d.rectangle((3,5,12,6),fill=L); d.rectangle((15,5,24,15),fill=S); d.rectangle((15,5,24,6),fill=L); d.rectangle((12,4,15,16),fill=L)
for x,y in((6,8),(6,12),(21,8),(21,12)): d.rectangle((x,y,x+1,y+1),fill=D)
d.arc((8,15,26,31),0,360,fill=S,width=3); d.arc((8,15,26,31),180,270,fill=L,width=3); save(im,'iron_fittings')
im,d=sheet()
for p,c in(([(4,18),(9,11),(18,12),(20,20),(13,26),(5,25)],(150,142,160)),([(14,12),(19,6),(28,9),(29,18),(22,22),(17,19)],(176,168,186)),([(16,22),(23,20),(29,24),(25,29),(17,29)],(128,120,140))):
    d.polygon(p,fill=c); d.line([p[0],p[1],p[2]],fill=mix(c,(255,255,255),.45),width=2)
save(im,'fieldstone')
im,d=sheet(); d.polygon([(3,11),(10,4),(29,22),(23,29)],fill=(198,206,226)); d.line([(4,10),(11,4)],fill=(240,246,255),width=2) # a saw over a board
for i in range(7): d.polygon([(5+i*2.8,13+i*2.6),(8+i*2.8,15+i*2.6),(4+i*2.8,17+i*2.6)],fill=(150,158,182))
d.polygon([(19,19),(25,14),(30,20),(29,28),(22,29),(18,25)],fill=(168,100,58)); d.ellipse((22,19,26,25),fill=D); d.line([(3,28),(15,28)],fill=(226,176,110),width=3); d.line([(3,26),(14,26)],fill=(250,212,150)); save(im,'carpentry')
for n,w,r,g in(('house_done',(246,226,190),(198,74,60),(255,216,110)),('house_part',(120,150,200),(80,112,170),(150,184,232))):
    im,d=sheet(); d.polygon([(16,3),(30,16),(2,16)],fill=r); d.line([(16,4),(4,15)],fill=mix(r,(255,255,255),.35),width=2); d.rectangle((6,16,26,28),fill=w); d.rectangle((13,19,19,28),fill=mix(w,(60,30,40),.6)); d.rectangle((8,19,11,22),fill=g); d.rectangle((21,19,24,22),fill=g); d.rectangle((21,4,24,9),fill=mix(r,(30,20,40),.4)); save(im,n)
im,d=sheet(); G=(255,208,84); d.arc((3,5,13,17),60,300,fill=(206,142,44),width=2); d.arc((19,5,29,17),240,120,fill=(206,142,44),width=2); d.polygon([(8,3),(24,3),(22,15),(18,19),(14,19),(10,15)],fill=G); d.polygon([(9,4),(13,4),(14,16),(11,14)],fill=(255,240,170)); d.rectangle((14,19,18,24),fill=(206,142,44)); d.rectangle((9,24,23,28),fill=G); d.rectangle((9,24,23,25),fill=(255,240,170)); save(im,'trophy')
im,d=sheet()
for i in range(22): # a horn, black at the root and white at the tip
    a=-.4+i*.085; r=11; x=17-math.cos(a)*r*.9; y=27-i*1.05-math.sin(a)*1; w=5.5*(1-i/24)
    d.ellipse((x-w+math.sin(i*.14)*9,y-w*.7,x+w+math.sin(i*.14)*9,y+w*.7),fill=mix((70,34,44),(255,240,206),max(0,(i-7)/14)) if i>7 else ((196,56,44,255) if i%3==0 else (70,34,44,255)))
save(im,'scorched_horn')
exec(open(H+'/outfits.py').read().split("WORN=")[0].replace('import re, math, os, sys','import re'))
ramps[1]=[[66,18,20],[222,84,43],[255,209,140]]
ramps[4]=[[10,50,46],[52,190,140],[220,255,226]]; ramps[5]=[[34,14,66],[140,70,214],[246,214,255]]; ramps[6]=[[40,40,30],[126,140,92],[236,240,190]]
for src,out,k in(('alphafang_ring','maw_band',1),('wormtooth_band','stoneheart_ring',6),('wormglass_studs','gravelight_studs',4),('warlord_seal','kings_signet',5),('wayfarer_charm','worldroot_charm',6),('drowned_pearl','furnace_heart',1)): dye(Image.open(I+src+'.png').convert('RGBA'),k,.9).save(I+out+'.png')
dye(Image.open(I+'buzzard_cloak.png').convert('RGBA'),4,.9).save(I+'deathless_mantle.png'); dye(Image.open(I+'buzzard_cloak.png').convert('RGBA'),5,.9).save(I+'eclipse_mantle.png')
for n,src in(('mortimer','deathless_chieftain'),('kinglet','sunken_king')):
    im=Image.open(H+'/../../assets/sprites/creatures/%s.png'%src); c=im.height//8; f=im.crop((0,c,c,2*c)); b=f.getbbox(); f=f.crop((b[0],b[1],b[2],b[1]+int((b[3]-b[1])*.62))); k=30/max(f.size); f=f.resize((int(f.width*k),int(f.height*k)),Image.LANCZOS)
    px=f.load()
    for y in range(f.height):
        for x in range(f.width): px[x,y]=px[x,y][:3]+(255 if px[x,y][3]>110 else 0,)
    o=Image.new('RGBA',(32,32)); o.alpha_composite(f,((32-f.width)//2,32-f.height-1)); o.save(I+n+'.png')
# ---- stickers
exec(open(H+'/stickers.py').read().split('# creatures\n')[0].replace('__file__','(H+"/stickers.py")'))
badge('over_my_dead_body',(24,44,58,255),(96,240,170,255),sprite('deathless_chieftain',(0,0,1,.56)),1,'shield')
badge('royally_late',(44,20,78,255),(255,210,90,255),sprite('sunken_king',(.02,0,.98,.6)),0,'burst')
im,d=cv(); E(d,25,28,15,17,(120,255,206,255)); E(d,25,30,11,13,(226,255,240,255)); P(d,[(25,1),(33,16),(17,16)],(120,255,206,255)); P(d,[(10,20),(8,8),(18,16)],(60,214,150,255)); P(d,[(40,20),(42,8),(32,16)],(60,214,150,255)); E(d,20,28,3,4,(20,50,50,255)); E(d,30,28,3,4,(20,50,50,255)); E(d,25,37,2.5,3.5,(20,50,50,255)); finish('ghostlight',down(im))
im,d=cv()
for i in range(12):
    a=i*math.pi/6; P(d,[(25+math.cos(a)*24,25+math.sin(a)*24),(25+math.cos(a+.25)*15,25+math.sin(a+.25)*15),(25+math.cos(a-.25)*15,25+math.sin(a-.25)*15)],(255,214,110,255) if i%2 else (190,110,255,255))
E(d,25,25,17,17,(255,240,190,255)); E(d,26,25,15.5,15.5,(36,16,60,255)); E(d,19,20,3,2,(120,80,170,255)); finish('total_eclipse',down(im))
def plate(n,back,rim,ink,extra=None,after=None,word='ME'):
    im,d=cv()
    if extra: extra(d)
    B(d,2,14,48,37,rim,3); B(d,4,16,46,35,back,2)
    if after: after(d)
    text(d,word,25,26 if n!='hello_my_name_is' else 29,13 if n!='hello_my_name_is' else 11,ink); finish(n,down(im))
plate('hello_my_name_is',(255,250,240,255),(216,65,63,255),(44,32,72,255),None,lambda d:(B(d,2,14,48,21,(216,65,63,255),3),text(d,'HELLO',25,18,6.5,(255,255,255,255))))
plate('touch_wood',(154,98,56,255),(90,52,32,255),(255,240,204,255),None,lambda d:[L(d,[(4,22),(46,22)],1,(110,66,38,255)),L(d,[(4,29),(46,29)],1,(110,66,38,255))]+[E(d,x,y,1.3,1.3,(216,212,228,255)) for x in(7,43) for y in(19,32)])
plate('slime_time',(36,74,48,255),(126,224,106,255),(240,255,216,255),None,lambda d:[(B(d,x-2.6,13,x+2.6,13+h,(126,224,106,255),2.5)) for x,h in((8,10),(16,5),(24,8),(33,5),(41,11))])
plate('bone_idle',(58,44,60,255),(216,200,168,255),(255,244,220,255),lambda d:[E(d,x,y,5.5,5.5,(255,244,220,255)) for x in(4,46) for y in(15,36)])
plate('unrolled',(240,216,160,255),(176,128,74,255),(74,44,28,255),lambda d:[B(d,x-3.5,9,x+3.5,42,(201,151,90,255),2) for x in(4,46)])
plate('cold_shoulder',(44,90,138,255),(191,232,255,255),(240,251,255,255),lambda d:[P(d,[(x-3,35),(x+3,35),(x,35+h)],(191,232,255,255)) for x,h in((6,10),(13,6),(20,13),(28,7),(36,12),(43,8))])
plate('evergreen',(36,64,44,255),(111,192,90,255),(232,255,208,255),lambda d:[P(d,[(x-5,15),(x+5,15),(x+o,5)],c) for x,o,c in((8,-4,(63,138,74,255)),(16,2,(111,192,90,255)),(25,-2,(168,224,122,255)),(34,3,(111,192,90,255)),(42,4,(63,138,74,255)))]+[P(d,[(x-5,36),(x+5,36),(x,45)],(63,138,74,255)) for x in(12,38)])
plate('hot_stuff',(74,24,32,255),(255,138,46,255),(255,233,160,255),lambda d:[(P(d,[(x-5,16),(x+5,16),(x+1,16-h)],(224,69,42,255)),P(d,[(x-3,16),(x+3,16),(x+1,16-h*.55)],(255,200,74,255))) for x,h in((7,10),(15,14),(24,9),(33,15),(42,11))])
plate('starstruck',(20,26,68,255),(138,154,255,255),(255,255,255,255),None,lambda d:[E(d,x,y,r,r,(255,242,178,255)) for x,y,r in((8,19,1.2),(15,32,1),(36,18,1),(43,24,1.3),(40,33,.9),(21,19,.8))])
plate('royal_decree',(106,28,60,255),(255,210,90,255),(255,224,138,255),lambda d:P(d,[(14,15),(11,3),(19,9),(25,1),(31,9),(39,3),(36,15)],(255,210,90,255)))
def bow(d):
    import colorsys
    for i in range(23): B(d,2+i*2,12,4.2+i*2,39,tuple(int(v*255) for v in colorsys.hsv_to_rgb(i/23,.7,1))+(255,))
im,d=cv(); bow(d); B(d,5,15,45,36,(22,16,30,255),2); text(d,'ME',25,26,13,(255,255,255,255)); finish('living_color',down(im))
