# Draws assets/stickers/*.png and the two Material Box icons. Run from the project folder: python3 tools/placeholder_art/stickers.py
# Needs Pillow, fonttools and brotli. Creature stickers are cut from the creature sheets, the rest are drawn here.
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math, os
R=os.path.dirname(os.path.abspath(__file__))+'/../../'; OUT=R+'assets/stickers/'
S=8; N=50
DARK=(38,24,48,255)
def cv(): 
    im=Image.new('RGBA',(N*S,N*S),(0,0,0,0)); return im,ImageDraw.Draw(im)
def P(d,pts,c): d.polygon([(x*S,y*S) for x,y in pts],fill=c)
def E(d,x,y,rx,ry,c): d.ellipse([(x-rx)*S,(y-ry)*S,(x+rx)*S,(y+ry)*S],fill=c)
def B(d,x0,y0,x1,y1,c,r=0): d.rounded_rectangle([x0*S,y0*S,x1*S,y1*S],r*S,fill=c)
def L(d,pts,w,c): d.line([(x*S,y*S) for x,y in pts],fill=c,width=int(w*S),joint='curve')
def down(im): 
    s=im.resize((N,N),Image.BOX); px=s.load()
    for y in range(N):
        for x in range(N):
            r,g,b,a=px[x,y]; px[x,y]=(r,g,b,255) if a>120 else (0,0,0,0)
    # undo dark fringe: take nearest-sample colors at edges
    m=im.resize((N,N),Image.NEAREST).load()
    for y in range(N):
        for x in range(N):
            if px[x,y][3] and m[x,y][3]: px[x,y]=m[x,y] if True else px[x,y]
    return s
def grow(mask,n,sq=False):
    for i in range(n):
        out=mask.copy(); a=mask.load(); o=out.load(); W,H=mask.size
        for y in range(H):
            for x in range(W):
                if a[x,y]: continue
                nb=[(1,0),(-1,0),(0,1),(0,-1)]+([(1,1),(1,-1),(-1,1),(-1,-1)] if (i%2==0 or sq) else [])
                if any(0<=x+dx<W and 0<=y+dy<H and a[x+dx,y+dy] for dx,dy in nb): o[x,y]=255
        mask=out
    return mask
def finish(name,art,outline=True):
    im=Image.new('RGBA',(64,64),(0,0,0,0)); im.alpha_composite(art,((64-art.width)//2,(64-art.height)//2))
    m=im.split()[3].point(lambda v:255 if v>100 else 0)
    o=grow(m,1) if outline else m
    # close gaps so that it's one piece of vinyl
    w=grow(o,4); 
    flood=Image.new('L',(66,66),0); flood.paste(w,(1,1)); ImageDraw.floodfill(flood,(0,0),128)
    w=flood.point(lambda v:0 if v==128 else 255).crop((1,1,65,65))
    e=grow(w,1)
    out=Image.new('RGBA',(64,64),(0,0,0,0))
    out.paste((206,198,214,255),(0,0),e); out.paste((255,252,246,255),(0,0),w)
    if outline: out.paste(DARK,(0,0),o)
    out.alpha_composite(im); out.save(OUT+name+'.png')
def sprite(n,box=None,scale=1,col=0,row=0):
    im=Image.open(R+'assets/sprites/creatures/%s.png'%n).convert('RGBA'); f=im.height//8
    c=im.crop((col*f,row*f,(col+1)*f,(row+1)*f)); b=c.getbbox(); c=c.crop(b)
    if box: c=c.crop((int(c.width*box[0]),int(c.height*box[1]),int(c.width*box[2]),int(c.height*box[3]))); c=c.crop(c.getbbox())
    return c.resize((c.width*scale,c.height*scale),0) if scale!=1 else c
def badge(name,col,rim,s,dy=0,shape='circle'):
    im,d=cv()
    if shape=='circle': E(d,25,25,24,24,rim); E(d,25,25,21,21,col)
    if shape=='shield': P(d,[(3,4),(47,4),(47,26),(40,38),(25,49),(10,38),(3,26)],rim); P(d,[(6,7),(44,7),(44,25),(38,36),(25,45.5),(12,36),(6,25)],col)
    if shape=='burst':
        pts=[(25+math.cos(i*math.pi/12)*(24.8 if i%2 else 20.5),25+math.sin(i*math.pi/12)*(24.8 if i%2 else 20.5)) for i in range(24)]
        P(d,pts,rim); E(d,25,25,18.5,18.5,col)
    if shape=='diamond': P(d,[(25,0),(50,25),(25,50),(0,25)],rim); P(d,[(25,4),(46,25),(25,46),(4,25)],col)
    a=down(im); t=Image.new('RGBA',(N,N),(0,0,0,0)); t.alpha_composite(s,((N-s.width)//2,(N-s.height)//2+dy)); a.alpha_composite(t); finish(name,a)
def font(sz,bold=True): 
    from fontTools.ttLib import TTFont
    import tempfile; p=tempfile.gettempdir()+'/pixelify.ttf'
    if not os.path.exists(p):
        f=TTFont(R+'assets/fonts/pixelify-sans-latin-700-normal.woff2'); f.flavor=None; f.save(p)
    return ImageFont.truetype(p,sz*S)
def text(d,s,x,y,sz,c): d.text((x*S,y*S),s,font=font(sz),fill=c,anchor='mm')

# creatures
finish('slime_pal',sprite('slime'))
finish('rat_race',sprite('giant_rat',row=2) if sprite('giant_rat',row=2).width>30 else sprite('giant_rat'))
finish('free_hugs',sprite('cactoid',(0,0,1,.74)))
badge('goblin_grin',(104,64,120,255),(170,214,90,255),sprite('goblin_warrior',(0,0,1,.52)),1)
badge('door_duty',(60,86,140,255),(176,196,220,255),sprite('goblin_tank',(0.05,0,.8,.62)),0,'shield')
badge('bald_and_proud',(236,150,96,255),(120,66,58,255),sprite('vulture',(.3,0,.7,1),2),2)
finish('early_bird',sprite('sand_worm',(0,0,1,.8)))
badge('tiny_vizier',(58,36,92,255),(199,155,255,255),sprite('sandgoblin_mage',(0,0,1,.8)),2,'burst')
finish('golden_scarab',sprite('golden_beetle'))
badge('employee_of_the_month',(250,226,170,255),(196,70,52,255),sprite('goblin_chieftain',(0,0,1,.56)),1,'burst')
badge('gym_membership',(52,58,92,255),(255,177,74,255),sprite('sandgoblin_chieftain',(.02,0,.98,.6)),0,'circle')
badge('riddle_me_this',(58,128,170,255),(255,210,90,255),sprite('sphinx',(0,0.13,1,.55)),2,'diamond')
# drawn
O=(255,177,74,255); W=(255,250,240,255); K=(38,24,48,255); G=(255,210,90,255)
im,d=cv(); B(d,9,8,41,44,(184,104,58,255),5); B(d,7,14,43,37,(200,120,66,255),7)
for y in (12,38): B(d,7,y-2,43,y+2,(120,128,150,255))
B(d,12,17,38,34,W,1); 
for x in (19,31): P(d,[(x-4,25),(x,19),(x+4,25)],(214,60,50,255)); B(d,x-1.4,25,x+1.4,31,(214,60,50,255))
L(d,[(25,8),(27,3),(33,3)],2,(90,60,50,255)); E(d,35,3,2.6,2.6,G); finish('this_side_up',down(im))
im,d=cv(); B(d,18,24,32,45,(250,236,214,255),5); B(d,18,38,32,45,(226,204,180,255),4); d.pieslice([3*S,3*S,47*S,47*S],180,360,fill=(226,66,60,255)); B(d,3,23,47,27,(190,44,54,255),2)
for x,y,r in [(14,16,4),(27,9,4.5),(38,18,3.5),(25,20,2.5)]: E(d,x,y,r,r,W)
E(d,22,33,1.4,2,K);E(d,28,33,1.4,2,K); L(d,[(23.5,37),(25,38),(26.5,37)],1,K); finish('spore_loser',down(im))
im,d=cv(); 
for a in [(6,44,44,37),(6,37,44,44)]: L(d,[a[:2],a[2:]],5,(134,82,58,255))
P(d,[(25,2),(36,16),(40,28),(34,39),(16,39),(10,28),(15,18),(19,22)],(240,92,44,255)); P(d,[(26,13),(33,24),(33,34),(28,39),(20,39),(16,32),(20,25),(23,28)],(255,170,60,255)); P(d,[(25,26),(29,33),(26,39),(22,39),(20,34)],(255,240,170,255)); finish('camp_life',down(im))
im,d=cv(); E(d,28,25,20,20,(140,132,158,255)); E(d,31,22,16,16,(168,160,186,255)); 
for x,y in [(22,16),(36,14),(38,30),(24,33)]: L(d,[(x-3,y),(x,y+2),(x+3,y-1)],1.4,(98,90,118,255))
for y,l in [(12,9),(22,5),(32,7)]: L(d,[(1,y),(1+l,y)],2.4,(120,190,230,255))
finish('on_a_roll',down(im))
im,d=cv()
for r,c in [(23,(222,70,62,255)),(18,W),(13,(222,70,62,255)),(8,W),(3.5,(222,70,62,255))]: E(d,24,26,r,r,c)
L(d,[(24,26),(44,6)],2.4,(134,82,58,255)); P(d,[(40,4),(47,1),(49,3),(46,10),(44,6)],(120,190,230,255)); finish('nice_shot',down(im))
im,d=cv()
for a in [((7,12),(43,42)),((43,12),(7,42))]:
    L(d,a,5,W)
    for x,y in a:
        for o in (-2.6,2.6): E(d,x+o,y-(o if a[0][0]<20 else -o)*.6,3.6,3.6,W)
E(d,25,22,14,13,W); B(d,18,28,32,38,W,2); E(d,19.5,23,4,4.5,K);E(d,30.5,23,4,4.5,K); P(d,[(25,27),(23,31),(27,31)],K)
for x in (22,25,28): L(d,[(x,33),(x,38)],1,K)
finish('bad_to_the_bone',down(im))
im,d=cv()
for x,y in [(16,34),(33,36),(25,20)]: E(d,x,y+1.5,13,12,(190,120,40,255)); E(d,x,y,13,12,G); E(d,x,y,9.5,8.5,(236,170,56,255)); B(d,x-1.6,y-5,x+1.6,y+5,(255,238,160,255))
finish('small_change',down(im))
im,d=cv(); P(d,[(3,16),(12,12),(14,3),(22,9),(32,2),(34,11),(47,9),(42,19),(49,29),(39,32),(38,44),(28,38),(17,47),(15,36),(3,37),(8,27)],(255,203,115,255)); P(d,[(7,18),(14,15),(17,8),(23,13),(31,7),(33,15),(41,14),(38,21),(43,28),(36,29),(35,38),(27,34),(19,41),(18,33),(8,33),(12,26)],(214,60,80,255)); im=im.rotate(0); d=ImageDraw.Draw(im); text(d,'LOUD',24.5,24,12.5,W); finish('loud',down(im))
im,d=cv(); P(d,[(1,25),(12,13),(25,9),(38,13),(49,25),(38,36),(25,40),(12,36)],W); E(d,25,25,11,11,(64,190,180,255)); E(d,25,25,5.5,5.5,K); E(d,28,22,2,2,W); L(d,[(1,25),(12,13),(25,9),(38,13),(49,25)],3,(40,60,120,255)); L(d,[(5,14),(14,6),(25,3),(37,6),(46,13)],3,(40,60,120,255)); L(d,[(25,40),(22,48)],3,(40,60,120,255)); L(d,[(35,37),(42,45),(46,42)],3,(40,60,120,255)); finish('eye_see_you',down(im))
im,d=cv(); d.ellipse([14*S,1*S,36*S,27*S],outline=G,width=6*S); B(d,22,24,28,49,G,1); B(d,8,25,42,31.5,G,1); B(d,22,26,28,30.5,(64,190,180,255)); L(d,[(18,9),(20,6)],2,(255,244,190,255)); finish('ankh_ore',down(im))
im,d=cv(); d.pieslice([8*S,2*S,42*S,38*S],180,360,fill=(214,236,255,255)); B(d,8,19,42,40,(214,236,255,255))
for x in (12.2,20.7,29.3,37.8): E(d,x,41,4.3,5,(214,236,255,255))
E(d,19,20,3.2,4.4,K);E(d,31,20,3.2,4.4,K);E(d,25,29,3,4,K);E(d,13,26,2.6,1.7,(255,170,190,255));E(d,37,26,2.6,1.7,(255,170,190,255)); finish('boo',down(im))
im,d=cv(); P(d,[(29,0),(9,27),(22,27),(16,50),(42,20),(28,20),(38,0)],(255,226,70,255)); P(d,[(29,0),(9,27),(14,27),(33,0)],(255,248,190,255)); P(d,[(16,50),(42,20),(37,20),(20,42)],(240,160,40,255)); finish('shock_value',down(im))
im,d=cv(); E(d,25,25,23,23,(54,60,120,255)); E(d,22,24,15,15,(255,240,180,255)); E(d,29,20,13,13,(54,60,120,255))
for x,y,r in [(34,12,3),(38,25,2),(33,36,2.6)]: P(d,[(x,y-r*1.6),(x+r*.5,y-r*.5),(x+r*1.6,y),(x+r*.5,y+r*.5),(x,y+r*1.6),(x-r*.5,y+r*.5),(x-r*1.6,y),(x-r*.5,y-r*.5)],W)
finish('night_owl',down(im))
im,d=cv(); C=(236,70,96,255)
E(d,14.5,17,12.5,12.5,C);E(d,35.5,17,12.5,12.5,C);P(d,[(3.5,23),(46.5,23),(25,47)],C);E(d,12,13,4,3,(255,190,200,255)); B(d,22,14,28,33,W,1);B(d,15.5,20.5,34.5,26.5,W,1); finish('team_healer',down(im))
im,d=cv()
for i in range(6):
    a=i*math.pi/3+math.pi/6; c=(150,216,255,255); x,y=25+math.cos(a)*22,25+math.sin(a)*22; L(d,[(25,25),(x,y)],4,c)
    for k in (12,17):
        for s in (-.7,.7): L(d,[(25+math.cos(a)*k,25+math.sin(a)*k),(25+math.cos(a)*k+math.cos(a+s)*6,25+math.sin(a)*k+math.sin(a+s)*6)],2.6,c)
E(d,25,25,6,6,W); finish('wrong_climate',down(im))
im,d=cv()
for i,c in enumerate([(236,70,70,255),(250,150,60,255),(255,220,80,255),(110,206,100,255),(80,160,240,255),(160,110,230,255)]):
    r=24-i*2.9; d.pieslice([(25-r)*S,(32-r)*S,(25+r)*S,(32+r)*S],180,360,fill=c)
r=6.6; d.pieslice([(25-r)*S,(32-r)*S,(25+r)*S,(32+r)*S],180,360,fill=(0,0,0,0))
for x in (9.5,40.5): 
    for dx,dy,rr in [(-5,2,5),(0,-1,6),(5,2,5)]: E(d,x+dx,34+dy,rr,rr*.85,W)
finish('over_the',down(im))
im,d=cv(); c=(178,96,240,255); dk=(110,54,176,255); lt=(226,170,255,255)
P(d,[(25,1),(45,25),(25,49),(5,25)],dk);P(d,[(25,1),(45,25),(25,25)],c);P(d,[(25,1),(5,25),(25,25)],lt);P(d,[(25,49),(45,25),(25,25)],(140,70,206,255)); E(d,25,26,9,11,G); E(d,25,26,3,9.5,K); E(d,22,20,2,2.6,(255,244,190,255)); finish('dragon_drop',down(im))
im,d=cv(); P(d,[(3,42),(1,12),(13,24),(25,4),(37,24),(49,12),(47,42)],G);P(d,[(25,4),(37,24),(49,12),(47,42),(25,42)],(240,172,50,255));B(d,3,38,47,46,(255,232,140,255),1)
for x,y,q in [(1.8,11,(110,220,240,255)),(25,4,(240,90,110,255)),(48.2,11,(110,220,240,255))]: E(d,x+(1.5 if x<5 else -1.5 if x>45 else 0),y,3.4,3.4,q)
for x,q in [(12,(110,220,240,255)),(25,(240,90,110,255)),(38,(110,220,240,255))]: E(d,x,42,2.4,2.4,q)
finish('crowning_glory',down(im))
im,d=cv()
for i,c in enumerate([(120,190,255,255),(255,160,220,255),(255,226,120,255)]): L(d,[(1+i*3,38+i*5),(30,18+i*3)],5,c)
pts=[(32+math.cos(-math.pi/2+i*math.pi/5)*(17 if i%2==0 else 7.5),19+math.sin(-math.pi/2+i*math.pi/5)*(17 if i%2==0 else 7.5)) for i in range(10)]
P(d,pts,(255,236,130,255)); E(d,28.5,18,1.6,2.4,K);E(d,35.5,18,1.6,2.4,K);L(d,[(30,22.5),(32,24),(34,22.5)],1.2,K); finish('make_a_wish',down(im))

# Material Boxes
def box(name,a,b,c,edge,seal,seal2):
    im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im); K=(38,24,48,255)
    d.polygon([(16,3),(29,9),(29,23),(16,29),(3,23),(3,9)],fill=K)
    d.polygon([(16,4),(27,9),(16,14),(5,9)],fill=c); d.polygon([(4,10),(15,15),(15,28),(4,22)],fill=a); d.polygon([(28,10),(17,15),(17,28),(28,22)],fill=b)
    for y in (14,18): d.line([(4,y),(15,y+5)],fill=K); d.line([(28,y),(17,y+5)],fill=K)
    d.line([(16,14),(16,28)],fill=K)
    for l in ([(4,10),(4,22)],[(15,15),(15,27)],[(17,15),(17,27)],[(28,10),(28,22)],[(5,9),(16,14)],[(27,9),(16,14)]): d.line(l,fill=edge)
    d.polygon([(10,6),(13,5),(24,10),(21,11)],fill=seal); d.polygon([(21,12),(24,11),(24,18),(22,20),(21,19)],fill=seal2)
    d.rectangle([20,13,25,17],fill=K); d.rectangle([21,14,24,16],fill=seal)
    im.save(R+'assets/icons/%s.png'%name)
box('warren_box',(150,94,58,255),(116,70,48,255),(188,124,74,255),(128,136,160,255),(226,72,64,255),(180,48,52,255))
box('tomb_box',(214,164,92,255),(174,122,66,255),(240,200,128,255),(255,214,96,255),(64,190,180,255),(40,140,140,255))
