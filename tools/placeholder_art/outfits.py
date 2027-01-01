# Draws the icons for armor sets, the tomb's tier 2 weapons, dungeon treasures, companions and Agility, plus the dungeon-chest stickers.
# Run from the project folder: python3 tools/placeholder_art/outfits.py
# Sets borrow the leather, iron and sunsteel icons and recolor them from the table in actors/dye.gdshaderinc, as the game does when they're worn.
import re, math, os, sys
from PIL import Image, ImageDraw
R=os.path.dirname(os.path.abspath(__file__))+'/../../'; I=R+'assets/icons/'
DARK=(38,24,48,255)
# ---------- recoloring
ramps={}
for m in re.finditer(r'n == (\d+)\) \{ lo = vec3\((.*?)\); mid = vec3\((.*?)\); hi = vec3\((.*?)\);',open(R+'actors/dye.gdshaderinc').read()):
    ramps[int(m[1])]=[[float(x)*255 for x in m[i].split(',')] for i in (2,3,4)]
def dye(im,n,mix=.9):
    lo,mid,hi=ramps[n]; im=im.convert('RGBA'); p=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=p[x,y]
            if not a or r+g+b<150: continue # leave the outline
            l=(r*.3+g*.55+b*.15)/255
            q=[lo[i]+(mid[i]-lo[i])*l*2 if l<.5 else mid[i]+(hi[i]-mid[i])*(l*2-1) for i in range(3)]
            p[x,y]=tuple(int((1-mix)*c+mix*v) for c,v in zip((r,g,b),q))+(a,)
    return im
WORN={'leather':['leather_cap','leather_vest','leather_breeches','leather_boots','leather_gloves'],'iron':['iron_helm','iron_cuirass','iron_greaves','iron_sabatons','iron_gauntlets'],'sunsteel':['sunsteel_helm','sunsteel_cuirass','sunsteel_greaves','sunsteel_sabatons','sunsteel_gauntlets']}
SLOTS=['head','chest','legs','feet','gloves']
def dot(p,pts,c):
    for x,y in pts: p[x,y]=c
def crest(im,k,slot):  # a little something so the dungeon sets don't read as plain recolors
    d=ImageDraw.Draw(im)
    if k=='ironjaw' and slot=='head':
        for s in (-1,1):
            d.polygon([(16+s*9,12),(16+s*14,8),(16+s*14,2),(16+s*11,7)],fill=(246,238,206),outline=DARK)
    if k=='ironjaw' and slot=='chest':
        for x in (11,14,17,20): d.polygon([(x,17),(x+2,17),(x+1,20)],fill=(246,238,206))
    if k=='sneakthief' and slot=='head': d.line([(22,9),(27,2)],fill=(226,74,60),width=2); d.point((28,1),fill=(255,180,90))
    if k=='sneakthief' and slot=='chest': d.line([(8,10),(23,22)],fill=(226,160,70),width=2)
    if k=='hexweaver' and slot=='head': d.polygon([(10,8),(16,0),(22,8)],fill=(116,52,134),outline=DARK); d.point([(15,5),(17,7),(13,7)],fill=(168,255,122))
    if k=='hexweaver' and slot=='chest': d.ellipse((13,13,18,18),fill=(168,255,122),outline=DARK)
    if k=='sunguard' and slot=='head': d.pieslice((9,-3,23,11),180,360,fill=(255,210,74),outline=DARK); d.line([(16,1),(16,5)],fill=(255,252,220))
    if k=='sunguard' and slot=='chest': d.ellipse((12,12,19,19),fill=(255,250,200),outline=(150,60,20))
    if k=='dunestalker' and slot=='head':
        for s in (-1,1): d.polygon([(16+s*4,9),(16+s*9,9),(16+s*8,0)],fill=(26,112,118),outline=DARK)
    if k=='highpriest' and slot=='head': d.polygon([(12,9),(14,1),(18,1),(20,9)],fill=(238,236,226),outline=DARK); d.line([(16,2),(16,8)],fill=(74,120,210))
    if k=='highpriest' and slot=='chest': d.line([(16,9),(16,24)],fill=(74,120,210),width=2)
    return im
src=open(R+'data/outfits.gd').read()
for m in re.finditer(r'^\t"(\w+)": \{"type".*?"look": "(\w+)", "hue": (\d+)',src,re.M):
    for i,slot in enumerate(SLOTS): crest(dye(Image.open(I+WORN[m[2]][i]+'.png'),int(m[3])),m[1],slot).save(I+'%s_%s.png'%(m[1],slot))
for new,old,n in [('pharaohs_lance','vanguard_spear',13),('ray_of_noon','stormreach',13),('asps_kiss','moonlit_tanto',14),('jackals_hush','hushblade',14),('crook_of_kings','dawn_scepter',15),('canopic_keg','powder_barrel',15)]:
    dye(Image.open(I+old+'.png'),n,.8).save(I+new+'.png')
# monster rares in their other types: the lean at the end of dyed(), the same way
LEAN={'light':(1.12,1.02,1.18),'medium':(1.08,.86,.62),'heavy':(.84,.94,1.1)}
for m in re.finditer(r'^\t"(\w+)": \{"own": "(\w+)"',src,re.M):
    for t,k in LEAN.items():
        if t==m[2]: continue
        im=Image.open(I+m[1]+'.png').convert('RGBA'); p=im.load()
        for y in range(im.height):
            for x in range(im.width):
                r,g,b,a=p[x,y]
                if not a or r+g+b<150: continue
                l=(r*.3+g*.55+b*.15)/255*.9+.08
                p[x,y]=tuple(max(0,min(255,int(c*.55+v*l*255*.45))) for c,v in zip((r,g,b),k))+(a,)
        im.save(I+'%s_%s.png'%(m[1],t))
# ---------- small drawings, made large and shrunk
S=8
def cv(n=32): im=Image.new('RGBA',(n*S,n*S)); return im,ImageDraw.Draw(im)
def sc(p): return [(x*S,y*S) for x,y in p]
def P(d,p,c): d.polygon(sc(p),fill=c)
def E(d,x,y,rx,ry,c): d.ellipse([(x-rx)*S,(y-ry)*S,(x+rx)*S,(y+ry)*S],fill=c)
def B(d,a,b,c,e,f,r=0): d.rounded_rectangle([a*S,b*S,c*S,e*S],r*S,fill=f)
def L(d,p,w,c): d.line(sc(p),fill=c,width=int(w*S),joint='curve')
def small(im,n=32):
    s=im.resize((n,n),Image.BOX); near=im.resize((n,n),0).load(); p=s.load()
    for y in range(n):
        for x in range(n):
            r,g,b,a=p[x,y]; p[x,y]=(near[x,y][:3] if near[x,y][3] else (r,g,b))+(255,) if a>120 else (0,0,0,0)
    return s
def line(im):
    out=im.copy(); a=im.load(); o=out.load()
    for y in range(im.height):
        for x in range(im.width):
            if not a[x,y][3] and any(0<=x+i<im.width and 0<=y+j<im.height and a[x+i,y+j][3] for i,j in ((1,0),(-1,0),(0,1),(0,-1))): o[x,y]=DARK
    return out
def icon(n,im): line(small(im)).save(I+n+'.png')
G,GL,GD=(255,200,64,255),(255,240,170,255),(196,122,36,255)
im,d=cv(); P(d,[(9,5),(23,5),(25,12),(22,17),(19,28),(16,20),(13,28),(10,17),(7,12)],G); P(d,[(10,6),(15,6),(13,15),(10,13)],GL); P(d,[(20,8),(24,12),(21,17),(19,24)],GD); icon('gold_tooth',im)
im,d=cv(); L(d,[(6,27),(25,7)],3,GD); E(d,25,7,4,4,(226,60,80,255)); E(d,24,6,1.5,1.5,(255,190,190,255)); P(d,[(5,14),(5,6),(9,10),(12,4),(15,10),(19,6),(19,14)],G); B(d,5,13,19,16.5,GL); P(d,[(15,19),(28,22),(26,28),(13,25)],(124,70,190,255)); P(d,[(15,19),(28,22),(27.5,24),(14.4,21)],(176,124,240,255)); icon('stolen_regalia',im)
im,d=cv(); B(d,7,25,25,29,GD,1); 
for i,(x,y,r) in enumerate([(10,21,5),(15,20,5.4),(20,17,5.4),(21,10,6)]): E(d,x,y,r,r,[GD,G][i%2]); E(d,x-1,y-2,r*.5,r*.35,GL)
E(d,19,9,1.2,1.5,DARK); E(d,23.5,9,1.2,1.5,DARK); P(d,[(19,13),(21,13),(20,15)],(255,255,255,255)); P(d,[(22,13),(24,13),(23,15)],(255,255,255,255)); icon('grubtooth_idol',im)
im,d=cv(); P(d,[(16,2),(26,6),(29,26),(23,30),(9,30),(3,26),(6,6)],(50,92,190,255))
for y in (8,13,18,23): L(d,[(4.5,y+2),(9,y)],1.5,G); L(d,[(27.5,y+2),(23,y)],1.5,G)
P(d,[(9,8),(16,5),(23,8),(23,18),(16,26),(9,18)],G); P(d,[(10,8),(16,6),(16,24),(10,17)],GL); L(d,[(11,13),(14.5,13)],1.4,DARK); L(d,[(17.5,13),(21,13)],1.4,DARK); L(d,[(14,19),(18,19)],1.1,GD); P(d,[(14.5,24),(17.5,24),(16.5,30),(15.5,30)],(46,196,190,255)); icon('funeral_mask',im)
im,d=cv(); pts=[(16+math.sin(i*math.pi/6)*(14 if i%3==0 else 9.5),16-math.cos(i*math.pi/6)*(14 if i%3==0 else 9.5)) for i in range(12)]; P(d,pts,(30,62,170,255)); P(d,[(16,16)]+pts[9:12]+[pts[0]],(92,146,255,255)); P(d,[(16,16)]+pts[4:7],(18,34,110,255))
for x,y in ((13,11),(19,14),(15,20),(21,20),(11,16)): E(d,x,y,.8,.8,(255,240,170,255))
icon('star_lapis',im)
im,d=cv(); E(d,10.5,12,7,7,(206,28,52,255)); E(d,21.5,12,7,7,(206,28,52,255)); P(d,[(4,14.5),(28,14.5),(16,29)],(206,28,52,255)); P(d,[(8,8),(13,8),(15,14),(8,14)],(255,128,138,255)); P(d,[(16,29),(28,14),(20,15)],(132,10,40,255)); L(d,[(3,17),(16,22),(29,13)],2,G); E(d,16,21.6,2.4,2.4,GL); icon('heart_of_the_king',im)
im,d=cv(); P(d,[(5,23),(12,18),(13,8),(20,8),(20,17),(27,21),(28,26),(5,26)],(60,150,120,255)); P(d,[(13,8),(16,8),(16,18),(9,23),(6,24),(12,18)],(130,220,170,255)); B(d,4,25,28.5,28,(244,224,180,255),1)
for y in (11,14,17): L(d,[(15,y),(20,y+1)],1.2,(255,240,200,255))
P(d,[(13,10),(3,5),(6,10),(2,11),(7,14),(13,14)],(255,246,214,255)); icon('agility',im)
def head(n,f,cut,to):
    im=Image.open(R+'assets/sprites/creatures/%s.png'%n).convert('RGBA'); k=im.height//8; c=im.crop((0,0,k,k)); c=c.crop(c.getbbox()); c=c.crop((int(c.width*cut[0]),int(c.height*cut[1]),int(c.width*cut[2]),int(c.height*cut[3]))); c=c.crop(c.getbbox())
    q=30/max(c.size); c=c.resize((max(1,int(c.width*q)),max(1,int(c.height*q))),0); o=Image.new('RGBA',(32,32)); o.alpha_composite(c,((32-c.width)//2,(32-c.height)//2)); o.save(I+to+'.png')
head('goblin_warrior',0,(0,0,1,1),'nibs'); head('sphinx',0,(0,0,1,1),'riddlet')
# ---------- chest stickers: foil edges instead of white vinyl
sys.argv=['']
import importlib.util
code=open(os.path.dirname(os.path.abspath(__file__))+'/stickers.py').read().split("\nbadge(")[0]
K={'__file__':os.path.abspath(__file__)}; exec(code,K)
def foil(name):
    f=K['OUT']+name+'.png'; im=Image.open(f); p=im.load(); import colorsys
    for y in range(64):
        for x in range(64):
            if p[x,y][:3]==(255,252,246) and p[x,y][3]:
                t=(x*1.1+y*1.7)/64; r,g,b=colorsys.hsv_to_rgb((t*1.25)%1,.42,1); k=1 if (x+y*2)%11<2 else 0
                p[x,y]=tuple(int((c*255)*(1-k)+255*k) for c in (r,g,b))+(255,)
            elif p[x,y][:3]==(206,198,214) and p[x,y][3]: p[x,y]=(150,110,40,255)
    im.save(f)
def stick(name,im): K['finish'](name,K['down'](im)); foil(name)
N=50
def big(): return cv(50)
im,d=big() # Boom Town
for i in range(16):
    a=i*math.pi/8; 
pts=[(25+math.cos(i*math.pi/10)*(25 if i%2 else 17),22+math.sin(i*math.pi/10)*(22 if i%2 else 15)) for i in range(20)]; P(d,pts,(255,122,46,255)); pts=[(25+math.cos(i*math.pi/10)*(18 if i%2 else 12),22+math.sin(i*math.pi/10)*(16 if i%2 else 10)) for i in range(20)]; P(d,pts,(255,226,90,255))
B(d,14,17,36,44,(150,82,46,255),5); B(d,17,17,24,44,(200,122,70,255),3)
for y in (21,37): B(d,13.5,y,36.5,y+3,(90,88,110,255))
B(d,16,26,34,34,(255,246,220,255),1); K['text'](d,'BOOM',25,30,7,DARK); L(d,[(25,17),(28,11),(34,9)],2,(240,224,190,255)); E(d,35,8.5,3,3,(255,255,255,255)); stick('boom_town',im)
im,d=big() # Chief of Everything
a=K['sprite']('goblin_chieftain',(0,0,1,.56)); P(d,[(25,1),(45,10),(48,34),(25,49),(2,34),(5,10)],(40,96,56,255)); P(d,[(25,4),(42,12),(45,32),(25,46),(5,32),(8,12)],(116,226,92,255))
b=K['down'](im); t=Image.new('RGBA',(50,50)); t.alpha_composite(a,((50-a.width)//2,(50-a.height)//2+4)); b.alpha_composite(t); dd=ImageDraw.Draw(b)
dd.polygon([(13,13),(13,3),(18,8),(21,1),(25,7),(29,1),(32,8),(37,3),(37,13)],fill=(255,244,216),outline=DARK); dd.rectangle((13,11,37,14),fill=(255,200,64),outline=DARK); K['finish']('chief_of_everything',b); foil('chief_of_everything')
im,d=big() # Warren Royalty
for s in (-1,1):
    for i,(u,v) in enumerate([(23,4),(24,13),(20,22),(13,30)]): P(d,[(25,26),(25+s*u*.55,v-3+i*2),(25+s*u,v),(25+s*u*.62,v+7)],[(60,190,110,255),(120,240,150,255)][i%2])
P(d,[(14,24),(14,12),(19,18),(25,9),(31,18),(36,12),(36,24)],G); B(d,14,23,36,28,GL); E(d,25,36,9,9,(112,190,80,255)); P(d,[(17,34),(7,30),(17,39)],(112,190,80,255)); P(d,[(33,34),(43,30),(33,39)],(112,190,80,255)); E(d,21.5,35,2,2.4,(255,236,120,255)); E(d,28.5,35,2,2.4,(255,236,120,255)); E(d,21.7,35.3,.9,1.4,DARK); E(d,28.3,35.3,.9,1.4,DARK); L(d,[(21,41),(29,41)],1.4,DARK); P(d,[(22,41),(24,41),(23,38.5)],(255,255,255,255)); P(d,[(26,41),(28,41),(27,38.5)],(255,255,255,255)); stick('warren_royalty',im)
im,d=big() # Plague of Shinies
for x,y,r,c,e in [(25,27,11,(255,204,74,255),(255,244,180,255)),(9,13,6,(60,206,196,255),(190,255,246,255)),(42,14,6,(255,170,50,255),(255,232,150,255)),(41,41,5.4,(60,206,196,255),(190,255,246,255)),(9,40,5.4,(255,204,74,255),(255,244,180,255))]:
    for s in (-1,1):
        for q in (-.5,.1,.7): L(d,[(x,y+q*r),(x+s*r*1.3,y+q*r*1.5)],max(1,r*.14),DARK)
    E(d,x,y-r*.85,r*.6,r*.45,(60,44,70,255)); E(d,x,y,r*.95,r,c); E(d,x-r*.4,y-r*.25,r*.28,r*.45,e); L(d,[(x,y-r*.9),(x,y+r)],max(1,r*.12),DARK)
stick('plague_of_shinies',im)
im,d=big() # Weighed and Found Awesome
E(d,25,25,24,24,(84,48,140,255)); E(d,25,25,21,21,(52,28,92,255)); L(d,[(25,9),(25,42)],3,G); L(d,[(9,16),(41,13)],2.6,G); B(d,17,41,33,44,G,1); E(d,25,10,3.4,3.4,GL)
for x,y in ((10,16),(40,13)): L(d,[(x,y),(x-5,y+12)],1,GL); L(d,[(x,y),(x+5,y+12)],1,GL); d.pieslice([(x-7)*S,(y+7)*S,(x+7)*S,(y+18)*S],0,180,fill=G)
E(d,8.4,26,2.4,2.4,(240,70,90,255)); E(d,11.8,26,2.4,2.4,(240,70,90,255)); P(d,[(6.2,27),(14,27),(10.1,31)],(240,70,90,255)); pts=[(40+math.sin(i*math.pi/5)*(5 if i%2==0 else 2.2),22-math.cos(i*math.pi/5)*(5 if i%2==0 else 2.2)) for i in range(10)]; P(d,pts,(255,255,255,255)); stick('weighed_and_found_awesome',im)
im,d=big() # Eternal Sunrise
for i in range(18):
    a=math.pi+i*math.pi/17; r=25 if i%2 else 21; P(d,[(25+math.cos(a-.07)*12,32+math.sin(a-.07)*12),(25+math.cos(a)*r,32+math.sin(a)*r),(25+math.cos(a+.07)*12,32+math.sin(a+.07)*12)],[(255,150,60,255),(255,210,80,255)][i%2])
E(d,25,32,14,14,(255,190,60,255)); E(d,25,32,10.5,10.5,(255,244,170,255)); B(d,1,32,49,49,(0,0,0,0)); d.rectangle([0,32*S,50*S,50*S],fill=(0,0,0,0)); P(d,[(2,46),(14,31),(25,46)],(222,150,70,255)); P(d,[(14,31),(25,46),(16,46)],(160,90,56,255)); P(d,[(18,46),(33,27),(49,46)],(246,190,96,255)); P(d,[(33,27),(49,46),(36,46)],(186,112,62,255)); B(d,1,45,49,48.5,(46,180,190,255),1); stick('eternal_sunrise',im)
