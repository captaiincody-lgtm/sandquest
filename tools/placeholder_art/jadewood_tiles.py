# Tiles and plants for the Jadewood and the inside of the Jianmu. Run from the project folder: python3 tools/placeholder_art/jadewood_tiles.py
import os, math, random
from PIL import Image
T=os.path.dirname(os.path.abspath(__file__))+'/../../assets/tiles/'
hx=lambda s: tuple(int(s[i:i+2],16) for i in (1,3,5))
def sh(c,f): return tuple(max(0,min(255,int(v*f))) for v in c)
def mix(a,b,t): return tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
class Tile: # everything wraps, so the edges always meet
    def __init__(s,n,c,seed,mode='RGB'): s.n=n; s.im=Image.new(mode,(n,n),c); s.p=s.im.load(); s.r=random.Random(seed)
    def dot(s,x,y,c,w=1,h=1):
        for i in range(w):
            for j in range(h): s.p[(int(x)+i)%s.n,(int(y)+j)%s.n]=c
    def save(s,n): s.im.save(T+n+'.png')
def blades(name,base,tones,hi,n,seed,extra=()):
    t=Tile(64,hx(base),seed)
    for i in range(190): t.dot(t.r.random()*64,t.r.random()*64,sh(hx(base),.82+t.r.random()*.3),3+i%4,2)
    for i in range(n):
        x,y=t.r.random()*64,t.r.random()*64; c=hx(t.r.choice(tones)); h=3+int(t.r.random()*4); lean=t.r.choice((-1,0,1))
        t.dot(x-1,y+1,sh(hx(base),.7),3)
        for j in range(h): t.dot(x+(lean if j>h/2 else 0),y-j,mix(c,hx(hi),j/h*.8))
    for c,k in extra:
        for i in range(k):
            x,y=t.r.random()*64,t.r.random()*64; t.dot(x,y,hx(c),2,1); t.dot(x,y+1,sh(hx(c),.72))
    t.save(name)
blades('jadegrass','#1d5a41',['#267048','#2f8450','#1f6a50'],'#8ad86a',150,5,[('#e8b8d8',4),('#a8f0c0',4)])
blades('jademoss','#173f3c',['#1f564a','#27684e','#1c4a4c'],'#5fae6a',96,9,[('#8a5a3c',16),('#c9803f',7),('#6fd8c0',4)])
# flagstones with moss between them
t=Tile(64,hx('#27573f'),14); pts=[(t.r.random()*64,t.r.random()*64,.84+t.r.random()*.3) for _ in range(17)]
for y in range(64):
    for x in range(64):
        a=b=1e9; f=1; d2=0
        for px,py,k in pts:
            dx=(px-x+96)%64-32; dy=(py-y+96)%64-32; d=math.hypot(dx,dy)
            if d<a: b,a,f,d2=a,d,k,dy
            elif d<b: b=d
        if b-a>1.7: t.p[x,y]=sh(hx('#8fa39a'),f*(1.14 if d2>3.5 else .86 if d2<-4 else 1))
for i in range(60): t.dot(t.r.random()*64,t.r.random()*64,hx('#6f8a7c'),2)
t.save('flagstone')
def grain(name,c,dark,hi,seed,ring,fleck=None,bark=0,wave=1.0):
    t=Tile(64,hx(c),seed)
    for y in range(64):
        for x in range(64):
            u=x/64*math.tau; v=y/64*math.tau
            if ring: w=math.sin(x*math.tau/64*5+(math.sin(v*2)*1.1+math.sin(v*3+1)*.5)*wave)
            else: w=math.sin(u*bark+math.sin(v)*1.3+math.sin(v*3+u)*.55)
            q=mix(hx(dark),hx(c),min(1,(w+1)*.9)) if w<.1 else mix(hx(c),hx(hi),max(0,w-.45)*(1.1 if ring else 1.5))
            t.p[x,y]=sh(q,.95+.1*((x*7+y*13)%5)/5)
    for i in range(26):
        x,y=t.r.random()*64,t.r.random()*64
        if ring: t.dot(x,y,hx(dark),1,3+i%5)
        else: t.dot(x,y,sh(hx(dark),.7),2,4+i%6); t.dot(x+2,y,hx(hi),1,3+i%4)
    if ring:
        for j in (0,32): # where the boards of the world meet
            for x in range(64): t.dot(x,j+int(1.5*math.sin(x*math.tau/64*2)),sh(hx(dark),.75))
    if fleck:
        for i in range(fleck[1]): x,y=t.r.random()*64,t.r.random()*64; t.dot(x,y,hx(fleck[0]),1+i%2,2); t.dot(x,y,(255,246,190))
    t.save(name)
grain('heartwood','#a8713f','#70442c','#dca25c',21,True)
grain('heartbark','#6e4631','#3a2530','#a8714a',22,False,('#f0a83c',9),5)
grain('giantbark','#55463c','#332a36','#7d6a50',23,False,('#3f8a5a',26),4)
grain('lacquer','#b8282e','#8e1a28','#d8443a',24,True,wave=.18)
grain('darklacquer','#3c2434','#2a1828','#5a3848',25,True,wave=.18)
# glazed roof tiles: round ridges running down the slope, with a lip at every course
t=Tile(32,hx('#1e7a63'),31)
for y in range(32):
    for x in range(32):
        k=x%8; r=[.55,.86,1.12,1.34,1.2,1.0,.8,.6][k]; j=(y+(x//8%2)*0)%8; r*=1.25 if j==0 else .6 if j==7 else 1
        t.p[x,y]=sh(hx('#219070'),r)
t.save('jadetile')
t=Tile(32,hx('#7fb24a'),32) # bamboo: a joint every half meter
for y in range(32):
    for x in range(32):
        f=[.74,.9,1.06,1.2,1.1,.98,.86,.76][x%8]; j=y%16; c='#86ba4e'
        if j==0: c,f='#e6e8a0',f*1.05
        elif j==1: c,f='#4f7c38',f
        elif j==15: c,f='#a8d066',f
        t.p[x,y]=sh(hx(c),f)
t.save('bamboo')
t=Tile(32,hx('#3f8a3c'),33)
for i in range(70):
    x,y=t.r.random()*32,t.r.random()*32; c=hx(t.r.choice(['#4fa044','#6cbc50','#2f7038','#8fd45c']))
    for j in range(7): t.dot(x+j,y+j*.5,sh(c,1.1-.05*j),2 if 1<j<5 else 1)
t.save('bambooleaf')
t=Tile(32,hx('#f2cf5a'),34) # paper charms: every strip gets a column of red brushwork
for cx in range(0,32,8):
    for y in range(32): t.dot(cx,y,hx('#c99a34')); t.dot(cx+7,y,hx('#ffe89a'))
    for y in range(2,30,4):
        k=(cx//8*3+y)%5; c=hx('#c02a2a')
        t.dot(cx+2,y,c,4 if k!=2 else 2)
        t.dot(cx+(3 if k%2 else 4),y+1,c,1,2)
        if k in (1,3): t.dot(cx+2,y+2,c,4)
t.save('paper')
t=Tile(32,hx('#4fc08c'),35)
for i in range(46): x,y=t.r.random()*32,t.r.random()*32; t.dot(x,y,hx(t.r.choice(['#72dca8','#3aa478','#a8f4cc','#5acb98'])),3+i%4,1+i%2)
t.save('jade')
t=Tile(32,hx('#ff8a4a'),36)
for y in range(32):
    for x in range(32): t.p[x,y]=mix(hx('#ffdf8a'),hx('#f0502e'),abs((x%8)-3.5)/4.5) if y%8 else hx('#c22f2c')
t.save('redlantern')
# the leaf ceiling: thick, layered, and holed just often enough to let the light in
def canopy(name,seed,tones,holes,n=128):
    t=Tile(n,(0,0,0,0),seed,'RGBA')
    gaps=[(t.r.random()*n,t.r.random()*n,3+t.r.random()*6) for _ in range(holes)]
    for y in range(n):
        for x in range(n):
            g=min(math.hypot((gx-x+n*1.5)%n-n/2,(gy-y+n*1.5)%n-n/2)-gr for gx,gy,gr in gaps)
            if g>0: t.p[x,y]=hx(tones[0])+(255,)
            t_=g
    for layer,c in enumerate(tones[1:]):
        for i in range(620-layer*110):
            x,y=t.r.random()*n,t.r.random()*n
            if any(math.hypot((gx-x+n*1.5)%n-n/2,(gy-y+n*1.5)%n-n/2)<gr*.8 for gx,gy,gr in gaps): continue
            k=sh(hx(c),.88+t.r.random()*.25)+(255,); a=t.r.random()*math.tau
            for j in range(6):
                w=[1,2,3,3,2,1][j]; t.dot(x+math.cos(a)*j-w/2,y+math.sin(a)*j,k,w)
            t.dot(x+math.cos(a)*3,y+math.sin(a)*3,sh(k[:3],1.25)+(255,))
    t.save(name)
canopy('canopy',41,['#0f2c2c','#153c34','#1c4f3c','#28683f','#3f8a48'],9)
canopy('canopy_high',42,['#2a6a48','#37844e','#55a654','#86c95c','#c8ee7c'],20)
# plants
def card(name,w,h,draw):
    im=Image.new('RGBA',(w,h)); p=im.load()
    def d(x,y,c,a=1,b=1):
        for i in range(a):
            for j in range(b):
                if 0<=int(x)+i<w and 0<=int(y)+j<h: p[int(x)+i,int(y)+j]=hx(c)+(255,)
    draw(d); im.save(T+name+'.png')
def lily(d): # red spider lilies
    for x,top in ((7,7),(16,4),(20,12)):
        for y in range(top+2,24): d(x+(1 if y>18 else 0)*(1 if x<12 else -1),y,'#3f8a4a' if y%5 else '#6cbc5c')
        for s in (-1,1):
            for k,(a,b) in enumerate(((1,0),(2,-1),(3,-2),(4,-2),(5,-1),(2,1),(3,2),(4,2),(1,-2),(2,-3),(2,-4))): d(x+s*a,top+b,'#ff5a4a' if k%3 else '#ffa08a')
        d(x-1,top-1,'#c4203a',3,3); d(x,top-4,'#ff8a7a',1,3)
card('spiderlily',24,24,lily)
def fern(d):
    for s in (-1,1):
        for k,(l,up) in enumerate(((10,.5),(8,1.0),(5,1.7))):
            for i in range(l):
                x=12+s*i; y=23-i*up*1.1+i*i*.05; d(x,y,'#2f9a62' if k%2 else '#3fb877')
                if i>1: d(x,y-1-(i%2),'#8ff0a8' if i%3==0 else '#57cc86'); d(x,y+1,'#1f6a50')
    for y in range(6,24): d(12,y,'#3fb877'); 
    for y in range(6,20,2): d(10,y,'#57cc86',2); d(13,y,'#57cc86',2)
card('jadefern',24,24,fern)
def orchid(d):
    for x0,lean,top in ((11,-1,5),(13,1,9)):
        for y in range(top,24): d(x0+lean*(23-y)*.28,y,'#4f9a5a')
        for y in range(top,17,3):
            x=x0+lean*(23-y)*.28; d(x-2,y-1,'#c9a8ff',5,2); d(x-1,y-2,'#efe0ff',3); d(x,y,'#ff9ad0',1,2); d(x-1,y+1,'#9a70e0',3)
    for s in (-1,1):
        for i in range(8): d(12+s*i,22-i*.9+i*i*.12,'#2f7f52',2,2)
card('cloudorchid',24,24,orchid)
def glow(d):
    for x,y,w in ((5,15,7),(13,8,9),(17,18,5)):
        for j in range(y+3,24): d(x+w//2-1,j,'#d8f0e0' if j%3 else '#a8c8d8',2)
        for j in range(4):
            k=w-[4,2,0,0][j]; d(x+(w-k)//2,y+j,['#d0fff0','#8cf4e0','#4fd0cc','#2c8fa8'][j],k)
        d(x+2,y+1,'#ffffff',2)
card('glowcap',24,24,glow)
def tall(d):
    for i,(x,top,l) in enumerate(((3,9,-2),(5,4,-1),(8,8,1),(10,1,-1),(13,5,1),(15,2,2),(18,7,1),(20,10,2),(7,12,-2),(16,11,-1))):
        for y in range(top,24):
            f=(23-y)/23; d(x+l*f*f*2.4,y,'#1f6a4a' if y>19 else '#2f9a5c' if (y+i)%4 else '#3fb06a' if y>top+3 else '#c0ffb0',1); 
            if y>top+5: d(x+1+l*f*f*2.4,y,'#258052' if i%2 else '#4cc078')
card('jadebrush',24,24,tall)
def lingzhi(d): # the mushroom of immortality
    for x,y,w in ((3,13,11),(11,7,11)):
        for j in range(y+4,24): d(x+w//2-1,j,'#8a3a2c' if j%2 else '#b0543c',2)
        for j in range(5):
            k=w-[4,1,0,0,3][j]; d(x+(w-k)//2,y+j,['#ffb07a','#e0583c','#b8302c','#f6e2b0','#d8b888'][j],k)
        d(x+3,y+1,'#ffd8a8',3)
card('lingzhi',24,24,lingzhi)
def lotus(d):
    for s in (-1,1):
        for k,(a,b,c) in enumerate(((3,7,'#ffffff'),(7,10,'#dff4ff'),(10,14,'#b8e0ff'))):
            for j in range(6): d(12+s*(a-j*.5)-1,b+j,c,3)
    for j in range(10): d(10,5+j,'#ffffff' if j<7 else '#e8f8ff',4)
    d(11,11,'#ffe27a',3,2); d(4,17,'#6fc0a8',17,2); d(7,19,'#3f8a7a',11)
    for y in range(20,24): d(12,y,'#3f8a7a')
card('snowlotus',24,24,lotus)
# ice, snow, amber, the skin of a glowing mushroom and the serpent's scales
def flecks(n,c,tones,k,seed,w=3):
    t=Tile(32,hx(c),seed)
    for i in range(k): t.dot(t.r.random()*32,t.r.random()*32,hx(t.r.choice(tones)),1+i%w,1+i%2)
    t.save(n)
flecks('ice','#9fdcff',['#d8f6ff','#6fb8f0','#ffffff','#b8ecff'],60,51,6); flecks('snow','#eef8ff',['#ffffff','#cfe6f8','#dff0ff'],46,52); flecks('amber','#f0a028',['#ffd060','#d07818','#fff0a0','#ffb840'],52,53,4); flecks('glowcapskin','#4fd8cc',['#c8fff0','#2ca0b0','#8cf4e0'],34,54)
t=Tile(32,hx('#d8e8d8'),55)
for y in range(32):
    for x in range(32):
        r=y//4; u=(x+(r%2)*4)%8-3.5; v=y%4; f=1.0 if v<2 else .84
        if abs(u)>3-v*.6: f=.62
        t.p[x,y]=sh(hx('#e8f4e4'),f)
t.save('serpent')
def peach(d): # a low bough with fruit on it. Level 30
    for y in range(12,24): d(11,y,'#7a4a30' if y%2 else '#9a6240',2)
    for k in range(7): d(10-k,13-k,'#7a4a30',2); d(13+k,13-k,'#7a4a30',2); d(12,12-k,'#7a4a30')
    for i,(x,y) in enumerate(((1,5),(6,2),(10,2),(15,3),(18,7),(2,10),(16,11),(7,6),(12,7),(19,3))): d(x,y+1,'#3f9048' if i%3 else '#5fb858',5,2); d(x+1,y,'#86d068' if i%2 else '#5fb858',3)
    for x,y in((4,8),(14,9),(10,5)): d(x,y,'#ff8a98',4,4); d(x+1,y-1,'#ff9aa4',2); d(x+1,y+4,'#e05a6a',2); d(x+1,y+1,'#ffe8e0')
card('peach',24,24,peach)
