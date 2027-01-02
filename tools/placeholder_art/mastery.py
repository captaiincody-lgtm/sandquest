# Icons for the second half of tier 2: a passive for each class, the mastered skills, arrow tips, bullets, bombs and the ten wards.
# Run from the project folder: python3 tools/placeholder_art/mastery.py
import os, math
H=os.path.dirname(os.path.abspath(__file__))
exec(open(H+'/outfits.py').read().split("def crest(")[0].replace('__file__','(H+"/outfits.py")'))
exec(open(H+'/outfits.py').read().split("# ---------- small drawings, made large and shrunk")[1].split("G,GL,GD=")[0])
hx=lambda s: tuple(int(s[i:i+2],16) for i in (1,3,5))+(255,)
mx=lambda a,b,t: tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))+(255,)
WH,BK,GD=(255,255,255,255),(40,26,50,255),hx('#ffcf4a')
INK={'water':'#4f9dff','ice':'#8fe9ff','earth':'#d39a4a','poison':'#7ddc4a','fire':'#ff7a3a','air':'#e4fff4','lightning':'#ffe14a','dragon':'#ff4a6e','dark':'#a56bff','holy':'#fff0a8'}
def old(n): return Image.open(I+n+'.png').convert('RGBA')
def over(n,pic,size,at,base=None):
    out=base if base else old(n); p=old(pic); p=p.crop(p.getbbox()); k=size/max(p.size)
    p=p.resize((max(1,round(p.width*k)),max(1,round(p.height*k))),Image.NEAREST); out.alpha_composite(p,(at[0]-p.width//2,at[1]-p.height//2)); return out
def streak(d,c,rows): [L(d,r,1.7,c) for r in rows]
# ---------- passives ----------
im,d=cv(); P(d,[(4,8),(16,5),(22,8),(22,19),(13,28),(4,19)],hx('#3f5f96')); P(d,[(6,10),(13,7.5),(13,25),(6,18)],hx('#7fa6dc')); L(d,[(13,9),(13,24)],1.6,GD); L(d,[(7,15),(20,15)],1.6,GD); L(d,[(28,3),(14,25)],3,hx('#dfe8f4')); L(d,[(27,4),(15,23)],1,WH); L(d,[(13,19),(21,25)],2.4,GD); L(d,[(15,24),(12,29)],2.6,hx('#8a5534')); icon('sword_shield',im)
im,d=cv(); streak(d,hx('#8fe8d0'),[[(6,3),(10,13)],[(13,2),(15,9)],[(24,3),(23,12)]]); L(d,[(20,2),(13,24)],2.4,hx('#8a5534')); P(d,[(9.6,20),(16.4,22),(10.6,31)],hx('#dfe8f4')); P(d,[(10,20.5),(13,21.5),(10.6,31)],WH); [L(d,[(11,30),(11+x,30-abs(x)*.4)],1.5,GD) for x in(-9,9,-5,5)]; icon('aerial_dive',im)
im,d=cv(); c=hx('#d8303f'); E(d,11,12,7,7,c); E(d,21,12,7,7,c); P(d,[(4.6,15),(27.4,15),(16,29)],c); E(d,9,10,2.4,2,hx('#ff9aa0')); L(d,[(27,2),(9,24)],3,hx('#dfe8f4')); L(d,[(26,3),(10,23)],1,WH); L(d,[(20,15),(26,20)],2.2,GD); [E(d,7+i*3,27+i%2*2,1.3,1.8,hx('#8a1020')) for i in range(3)]; icon('sacrifice',im)
im,d=cv()
for y in(9,20): L(d,[(3,y+3),(24,y-1)],2.2,hx('#8a5534')); P(d,[(22,y-4),(30,y-2.2),(23.4,y+2.6)],hx('#dfe8f4')); P(d,[(2,y),(7,y+.5),(5,y+5),(1,y+6)],hx('#d8432a'))
icon('double_trouble',im)
im,d=cv(); d.arc((3*S,3*S,29*S,29*S),150,390,fill=hx('#8fd06a'),width=int(2.6*S)); P(d,[(25,19),(31,24),(24,27)],hx('#8fd06a')); d.arc((9*S,8*S,23*S,26*S),100,260,fill=hx('#a8713f'),width=int(2.6*S)); L(d,[(15,8.5),(15,25.5)],.9,WH); L(d,[(8,17),(25,17)],1.5,hx('#ffe7b8')); P(d,[(23,14.4),(28,17),(23,19.6)],hx('#dfe8f4')); icon('aerial_archer',im)
im,d=cv()
for i,e in enumerate(['poison','lightning','ice','air','fire']):
    a=-math.pi/2+(i-2)*.52; x,y=16+math.cos(a)*24,31+math.sin(a)*26; L(d,[(16,31),(x,y)],1.6,hx('#8a5534')); u=(math.cos(a),math.sin(a)); P(d,[(x-u[1]*3,y+u[0]*3),(x+u[1]*3,y-u[0]*3),(x+u[0]*5.4,y+u[1]*5.4)],hx(INK[e]))
icon('tipped_arrows',im)
im,d=cv(); [L(d,[(5+i*6,4+i%2*2),(2+i*6,27-i%2*3)],2,mx(hx('#ff2a4a'),WH,i*.14)) for i in range(4)]; L(d,[(29,4),(15,24)],3,hx('#dfe8f4')); L(d,[(28.4,5),(16,23)],1,WH); L(d,[(13,20),(20,26)],2.2,GD); L(d,[(15,24),(11,29)],2.6,hx('#4a3468')); E(d,26,25,2.4,3.2,hx('#d8303f')); icon('relentless',im)
im,d=cv(); streak(d,hx('#a9b8e0'),[[(1,10),(11,10)],[(1,16),(8,16)],[(1,22),(11,22)]]); P(d,[(12,4),(20,4),(20,17),(30,22),(30,27),(12,27)],hx('#3b4a78')); P(d,[(12,4),(16,4),(16,26),(12,26)],hx('#6f86c8')); B(d,11.5,26,30.5,29,hx('#dfe8f4')); L(d,[(12,11),(20,11)],1.6,GD); icon('agile',im)
im,d=cv(); E(d,16,16,13,13,hx('#1d1628')); P(d,[(5,12),(16,5),(27,12),(25,24),(16,29),(7,24)],hx('#3c2a5a')); P(d,[(8,14),(24,14),(22,19),(10,19)],BK); [E(d,x,16.4,2,1.3,hx('#d8b0ff')) for x in(12.4,19.6)]; L(d,[(30,30),(20,20)],2.6,hx('#dfe8f4')); icon('silencer',im)
im,d=cv(); [P(d,[(x,y),(x+w,y+2),(x+w/2+l,y-h)],c) for x,y,w,h,l,c in((3,20,26,18,-3,hx('#d8432a')),(7,20,18,13,3,hx('#ff8a2e')),(11,20,10,8,0,hx('#ffe08a')))]; E(d,16,21,9.4,8.4,hx('#f0c09a')); [L(d,[(16+s*2.4,19.4),(16+s*6.4,17.4)],1.5,BK) for s in(-1,1)]; [E(d,16+s*4,21.4,1.2,1.5,BK) for s in(-1,1)]; L(d,[(12.6,26),(16,24.8),(19.4,26)],1.3,BK); icon('hot_headed',im)
im,d=cv(); E(d,16,16,12.6,12.6,hx('#1f3a7a')); E(d,16,16,9.6,9.6,hx('#3f6fd0')); P(d,[(19,3),(8,18),(15,18),(12,29),(25,13),(17,13)],GD); P(d,[(18,6),(10.6,16.6),(16.6,16.6)],WH); [E(d,x,y,1.5,1.5,hx('#8fe9ff')) for x,y in((3,9),(28,24),(28,7),(5,26))]; icon('charged',im)
im,d=cv(); [L(d,[(16+math.cos(i*math.tau/12)*9,16+math.sin(i*math.tau/12)*9),(16+math.cos(i*math.tau/12)*15,16+math.sin(i*math.tau/12)*15)],2.2,hx('#ffcf4a') if i%2 else hx('#fff0a8')) for i in range(12)]; E(d,16,16,8.4,8.4,hx('#b8303a')); L(d,[(16,9.4),(16,23)],2.8,hx('#fff0a8')); L(d,[(11,13.6),(21,13.6)],2.8,hx('#fff0a8')); icon('holy_wrath',im)
im,d=cv(); [L(d,[(19,15),(19+math.cos(a)*13,15+math.sin(a)*13)],2.4,hx('#ffb14a') if i%2 else hx('#fff2b0')) for i,a in enumerate([x*math.tau/9 for x in range(9)])]; P(d,[(2,20),(10,13),(15,24),(7,31)],hx('#b8303a')); B(d,9,8,24,23,hx('#e8b088'),3); [L(d,[(13+i*3.7,8.6),(13+i*3.7,15)],.9,hx('#8a5534')) for i in range(3)]; L(d,[(9,17),(19,17)],1.6,hx('#8a5534')); icon('street_fighter',im)
im,d=cv()
for i,e in enumerate(['dark','dragon','poison','lightning','holy']):
    a=i*math.tau/5-math.pi/2; x,y=16+math.cos(a)*9.6,16+math.sin(a)*9.6; E(d,x,y,4.9,4.9,hx('#8a6a2a')); E(d,x,y,3.5,3.5,hx(INK[e])); E(d,x-1,y-1,1.1,1.1,WH)
E(d,16,16,3.4,3.4,hx('#8a91b0')); icon('tipped_bullets',im)
im,d=cv()
for x,y,r,c in((10,19,8.4,'#3b3f4a'),(22,20,7.4,'#8a3a1c'),(17,10,6.6,'#3f6a2a')): E(d,x,y,r,r,hx(c)); E(d,x-r*.35,y-r*.35,r*.28,r*.28,WH)
[L(d,[(x,y),(x+2,y-4)],1.4,hx('#ffe7b8')) for x,y in((13,12),(25,14),(20,4.6))]; [E(d,x,y,1.8,1.8,hx('#ff8a2e')) for x,y in((15.4,7.6),(27.4,9.6),(22.4,1.8))]; icon('demolitionist',im)
# ---------- what Z changes ----------
for e in['poison','lightning','ice','air','fire']:
    im,d=cv(); c=hx(INK[e]); L(d,[(3,29),(20,12)],2.8,hx('#8a5534')); P(d,[(2,24),(8,26),(6,30),(1,31)],mx(c,BK,.25)); P(d,[(14,8),(30,2),(24,18)],c); P(d,[(16,9),(30,2),(20,13)],mx(c,WH,.6)); icon('tip_'+e,im)
for e in['dark','dragon','poison','lightning','holy']:
    im,d=cv(); c=hx(INK[e]); B(d,10,15,22,29,hx('#c8902c'),1); B(d,10,15,14,29,hx('#ffe08a'),1); B(d,9,27,23,30,hx('#8a5f1c'),1); P(d,[(10,15),(10,9),(16,2),(22,9),(22,15)],c); P(d,[(11.4,14),(11.4,9.4),(16,4),(15,14)],mx(c,WH,.55)); icon('bullet_'+e,im)
def bomb(c,spark='#ff8a2e'):
    im,d=cv(); E(d,15,19,10.6,10.6,hx(c)); E(d,11,15,3,2.4,mx(hx(c),WH,.7)); L(d,[(20,10.6),(23,6),(26,6)],1.8,hx('#ffe7b8')); E(d,27,5.6,2.6,2.6,hx(spark)); E(d,27,5.6,1.1,1.1,WH); return im,d
im,d=bomb('#3b3f4a'); icon('bomb_cluster',im)
im,d=bomb('#8a2a14'); P(d,[(9,24),(21,24),(19,17),(16,20),(15,12),(11,18)],hx('#ff8a2e')); P(d,[(12,24),(18,24),(15,17)],hx('#ffe08a')); icon('bomb_napalm',im)
im,d=cv(); [L(d,[(16,14+i*5),(16+s*12,10+i*7)],1.8,BK) for s in(-1,1) for i in range(3)]; E(d,16,19,7.6,9,hx('#3f4a38')); E(d,16,9,4.6,4,hx('#b9f27c')); [E(d,16+s*2,8.4,1.1,1.3,BK) for s in(-1,1)]; L(d,[(16,12),(16,27)],1.2,BK); E(d,16,19,3,3,hx('#ff5a3a')); E(d,15,18,1,1,WH); [L(d,[(16+s*2,5.6),(16+s*5,2)],1.1,BK) for s in(-1,1)]; icon('bomb_bugs',im)
# ---------- mastered skills: what they were, with a gold frame and a star ----------
import re
for k in re.findall(r'^\t"(\w+)": \{.*"master": \{',open(R+'data/jobs.gd').read(),re.M):
    base=old(k); out=Image.new('RGBA',(32,32)); q=ImageDraw.Draw(out); q.rectangle((0,0,31,31),fill=(74,44,20,255)); q.rectangle((2,2,29,29),fill=(40,26,50,255)); out.alpha_composite(base.resize((26,26),Image.NEAREST),(3,3))
    for o,c in((0,(255,207,74,255)),(1,(168,110,32,255))): q.rectangle((o,o,31-o,31-o),outline=c)
    im,d=cv(); P(d,[(25+math.cos(-math.pi/2+i*math.pi/5)*(6.2 if i%2==0 else 2.7),7+math.sin(-math.pi/2+i*math.pi/5)*(6.2 if i%2==0 else 2.7)) for i in range(10)],hx('#ffe25a')); icon('_star',im); out.alpha_composite(old('_star')); out.save(I+k+'_mastery.png')
os.remove(I+'_star.png')
# ---------- wards: a shield with the element's stone on it ----------
GEM={'water':'sapphire','ice':'aquamarine','earth':'tigers_eye','poison':'emerald','fire':'ruby','air':'diamond','lightning':'topaz','dragon':'dragonstone','dark':'onyx','holy':'opal'}
for e,g in GEM.items():
    im,d=cv(); c=hx(INK[e])
    for i in range(12): a=i*math.pi/6; L(d,[(16+math.cos(a)*11,16+math.sin(a)*11),(16+math.cos(a)*15,16+math.sin(a)*15)],2,hx('#ffd86a'))
    P(d,[(5,5),(27,5),(27,18),(16,30),(5,18)],mx(c,BK,.45)); P(d,[(7.4,7.4),(24.6,7.4),(24.6,17),(16,26.6),(7.4,17)],mx(c,BK,.15)); P(d,[(7.4,7.4),(16,7.4),(16,26.6),(7.4,17)],mx(c,WH,.25)); icon('bless_%s_ward'%e,im); over('bless_%s_ward'%e,g,14,(16,15)).save(I+'bless_%s_ward.png'%e)
