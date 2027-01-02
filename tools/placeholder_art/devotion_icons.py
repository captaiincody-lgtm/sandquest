# Bones, blessings and the Devotion emblem. Run from the project folder: python3 tools/placeholder_art/devotion_icons.py
import os
H=os.path.dirname(os.path.abspath(__file__))
exec(open(H+'/outfits.py').read().split("def crest(")[0].replace('__file__','(H+"/outfits.py")'))
exec(open(H+'/outfits.py').read().split("# ---------- small drawings, made large and shrunk")[1].split("G,GL,GD=")[0])
hx=lambda s: tuple(int(s[i:i+2],16) for i in (1,3,5))+(255,)
mx=lambda a,b,t: tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))+(255,)
WH,BK=(255,255,255,255),(40,26,50,255)
def bone(d,a,b,c,w=3.4):
    (x,y),(X,Y)=a,b; l=((X-x)**2+(Y-y)**2)**.5; nx,ny=-(Y-y)/l*w*.55,(X-x)/l*w*.55
    for px,py in (a,b):
        for s in(-1,1): E(d,px+nx*s,py+ny*s,w*.72,w*.72,c)
    L(d,[a,b],w*.95,c); L(d,[(x+nx*.35,y+ny*.35),(X+nx*.35,Y+ny*.35)],w*.3,mx(c,WH,.7))
def skull(d,x,y,r,c,eye=BK):
    E(d,x,y,r,r*.9,c); B(d,x-r*.55,y+r*.4,x+r*.55,y+r*1.15,c,1); E(d,x-r*.35,y-r*.4,r*.4,r*.26,mx(c,WH,.7))
    for s in(-1,1): E(d,x+s*r*.4,y+r*.12,r*.25,r*.3,eye)
    L(d,[(x,y+r*.75),(x,y+r*1.1)],.9,mx(c,BK,.5))
im,d=cv(); g=hx('#8fe07a'); [bone(d,a,b,g,3.6) for a,b in (((6,23),(21,12)),((11,9),(25,22)))]; E(d,8,7,2.4,2.4,mx(g,WH,.4)); E(d,25,10,1.7,1.7,mx(g,WH,.4)); icon('gel_bones',im)
im,d=cv(); c=hx('#efe3c4'); bone(d,(5,26),(26,15),c,3.8); bone(d,(6,13),(25,27),mx(c,BK,.12),3.4); skull(d,16,10,7,c); [P(d,[(16+s*3,15.4),(16+s*4.4,15.4),(16+s*3.6,20)],WH) for s in(-1,1)]; icon('beast_bones',im)
im,d=cv(); c=hx('#dfe0b0'); bone(d,(5,25),(27,25),c,3.6); skull(d,16,13,8,c); [P(d,[(16+s*7,11),(16+s*14,7),(16+s*7.5,15)],c) for s in(-1,1)]; icon('demihuman_bones',im)
im,d=cv(); c=hx('#7fd8e8'); P(d,[(16,3),(26,11),(24,24),(16,29),(8,24),(6,11)],hx('#5a5f78')); P(d,[(16,7),(22,12),(21,22),(16,25),(11,22),(10,12)],c); P(d,[(16,7),(16,25),(11,22),(10,12)],mx(c,WH,.45)); L(d,[(13,10),(18,16),(14,22)],1.3,BK); icon('hollow_core',im)
im,d=cv(); c=hx('#a8713f'); [L(d,q,3.2,mx(c,BK,.15*(i%2))) for i,q in enumerate([[(16,16),(6,25),(4,29)],[(16,16),(13,26),(15,30)],[(16,16),(25,24),(28,28)],[(16,16),(18,7),(23,3)]])]; E(d,16,15,7,6.4,c); d.arc((12*S,11*S,20*S,19*S),20,320,fill=mx(c,BK,.5),width=S); E(d,14,12.6,2,1.4,mx(c,WH,.5)); E(d,22.6,5,3.2,2.2,hx('#7ec860')); icon('heartroot',im)
im,d=cv(); c=hx('#f4ecd8'); bone(d,(7,27),(20,8),c,3); bone(d,(14,28),(26,13),mx(c,BK,.1),2.8); P(d,[(5,4),(15,9),(11,15),(6,12)],hx('#8a6a5a')); [L(d,[(6.5+i*2,5+i*1.3),(8+i*1.6,12+i*.6)],.9,hx('#c8a890')) for i in range(3)]; icon('hollow_bones',im)
im,d=cv(); c=hx('#d8923a'); E(d,16,17,11.5,11,c); L(d,[(16,7),(16,28)],1.5,mx(c,BK,.55)); [d.arc(((16-w)*S,(y-4)*S,(16+w)*S,(y+5)*S),200,340,fill=mx(c,BK,.45),width=int(1.2*S)) for w,y in((8,14),(10.5,20),(9,25))]; E(d,11,12,3,2,mx(c,WH,.65)); E(d,16,6,4.4,3.2,mx(c,BK,.25)); icon('carapace',im)
im,d=cv(); c=hx('#8f86b8'); bone(d,(5,26),(27,19),c,3.6); bone(d,(5,19),(27,26),mx(c,BK,.15),3.6); skull(d,16,12,8.4,c,hx('#a8ff6a')); L(d,[(18,3.5),(16,7),(19,9)],1.1,BK); icon('cursed_bones',im)
im,d=cv(); c=hx('#dcb878'); bone(d,(6,27),(26,27),c,3.4); [d.arc(((16-w)*S,(16-w)*S,(16+w)*S,(16+w)*S),140,400,fill=c if w>4 else mx(c,WH,.3),width=int(2.4*S)) for w in(11,7,3)]; E(d,16,16,1.6,1.6,hx('#5fe0e0')); icon('ancient_bones',im)
im,d=cv(); c=hx('#f0d0b8'); bone(d,(5,27),(25,27),mx(c,BK,.1),3.4); P(d,[(4,18),(9,10),(20,7),(29,13),(28,18),(18,19),(14,23),(7,23)],c); P(d,[(18,8),(25,1),(22,9)],c); P(d,[(13,9),(17,1),(17,8)],mx(c,BK,.15)); E(d,18,12.6,2.2,1.6,hx('#ff5a2e')); [P(d,[(x,18),(x+2,18),(x+1,21.4)],WH) for x in(17,20.5,24)]; E(d,10,12,2,1.2,WH); icon('dragon_bones',im)
im,d=cv(); c=hx('#fbf6e8'); d.ellipse((3*S,3*S,29*S,29*S),outline=hx('#ffd86a'),width=int(1.8*S)); bone(d,(8,24),(24,9),c,3.8); bone(d,(8,9),(24,24),mx(c,hx('#a8d8d0'),.3),3.8); E(d,16,16.4,3.6,3.6,hx('#5fd0a0')); E(d,15,15.3,1.2,1.2,WH); icon('sacred_bones',im)
# the trade itself: two hands' worth of light over water
im,d=cv(); [L(d,[(16+x*.35,9+abs(x)*.1),(16+x,2+abs(x)*.55)],1.3,hx('#ffe9a8')) for x in(-10,-5,0,5,10)]; E(d,16,25,12,4.4,hx('#8a6a5a')); E(d,16,24,10,3.2,hx('#9fe8ff')); E(d,13,23.4,3,.9,WH); P(d,[(16,7),(20,15),(16,20),(12,15)],hx('#ffd86a')); P(d,[(16,7),(16,20),(12,15)],hx('#fff4d0')); icon('offering',im)
# a blessing is a halo with something familiar in the middle
SORT={'Battle':'#8a3a4a','Body':'#35618f','Work':'#3f7a4f','Fortune':'#8a6a2a'}
PIC={'traveler':'swiftfoot','lightheart':'featherstep','timber':'lumberjacking','stone':'mining','tide':'fishing','meadow':'foraging','hearth':'health_potion','bulwark':'iron_skin','palm':'coin_2','grave':'digging','candle':'worn_tome','arm':'warriors_draught','deep':'drowned_pearl','artisan':'carpentry','hush':'leather_boots','footing':'agility','eye':'keen_eye','heart':'wayfarer_charm','ossuary':'beast_bones','hands':'leather_gloves','fortune':'midas_draught','wilds':'bear_claw','exorcist':'demihuman_bones','thirst':'ruby','guardian':'blessing'}
import re
for m in re.finditer(r'^\t"(\w+)": \{"name": "[^"]+", "level": \d+, "sort": "(\w+)"',open(R+'data/devotion.gd').read(),re.M):
    if m[1] not in PIC: continue # the wards are in mastery.py
    c=hx(SORT[m[2]]); im,d=cv()
    for i in range(12):
        import math; a=i*math.pi/6; L(d,[(16+math.cos(a)*11,16+math.sin(a)*11),(16+math.cos(a)*15,16+math.sin(a)*15)],2,hx('#ffd86a'))
    E(d,16,16,13,13,hx('#ffe9a8')); E(d,16,16,11.6,11.6,mx(c,BK,.25)); E(d,16,14.6,10,9,c)
    icon('bless_'+m[1],im)
    out=Image.open(I+'bless_%s.png'%m[1]).convert('RGBA'); pic=Image.open(I+PIC[m[1]]+'.png').convert('RGBA'); pic=pic.crop(pic.getbbox()); k=18/max(pic.size); pic=pic.resize((max(1,round(pic.width*k)),max(1,round(pic.height*k))),Image.LANCZOS)
    px=pic.load()
    for y in range(pic.height):
        for x in range(pic.width): r,g,b,a=px[x,y]; px[x,y]=(r,g,b,255 if a>110 else 0)
    out.alpha_composite(pic,(16-pic.width//2,16-pic.height//2)); out.save(I+'bless_%s.png'%m[1])
