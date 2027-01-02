# Icons, stickers, the smith Mei Lin and boxes for the Jadewood and the Jianmu. Run from the project folder, after jadewood.js:
# python3 tools/placeholder_art/jadewood_icons.py
import os, math, sys
H=os.path.dirname(os.path.abspath(__file__))
exec(open(H+'/outfits.py').read().split("def crest(")[0].replace('__file__','(H+"/outfits.py")'))
exec(open(H+'/outfits.py').read().split("# ---------- small drawings, made large and shrunk")[1].split("G,GL,GD=")[0])
G,GL,GD=(255,200,64,255),(255,240,170,255),(196,122,36,255)
hx=lambda s: tuple(int(s[i:i+2],16) for i in (1,3,5))+(255,)
mx=lambda a,b,t: tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))+(255,)
WH,BK=(255,255,255,255),(40,26,50,255)
src=open(R+'data/outfits.gd').read(); new=open(R+'data/jadewood_items.gd').read()
CR={'ninescale':lambda d,s:[d.polygon([(16+k*3-1,9),(16+k*3+1,9),(16+k*4,2)],fill=(255,214,110),outline=DARK) for k in(-2,0,2)] if s=='head' else [d.arc((9+x*5,11+y*4,15+x*5,16+y*4),0,180,fill=(250,220,120)) for x in range(3) for y in range(3)] if s=='chest' else 0,
'serpentstalker':lambda d,s:[d.ellipse((11,9,13,11),fill=(160,255,120)),d.ellipse((19,9,21,11),fill=(160,255,120))] if s=='head' else d.line([(10,9),(20,14),(11,19),(20,24)],fill=(160,255,150),width=2) if s=='chest' else 0,
'immortal':lambda d,s:[d.line([(6,10),(26,4)],fill=(255,210,90),width=2),d.ellipse((24,2,28,6),fill=(90,230,170),outline=DARK)] if s=='head' else [d.line([(16,8),(16,25)],fill=(90,200,160),width=2),d.ellipse((13,13,19,19),fill=(255,240,190),outline=(200,140,80))] if s=='chest' else 0,
'jadesilk':lambda d,s:d.ellipse((13,12,19,18),fill=(240,255,240),outline=(50,130,100)) if s=='chest' else 0,'redlamellar':lambda d,s:[d.line([(9,y),(23,y)],fill=(255,206,100)) for y in(12,16,20)] if s=='chest' else 0,'mistwalker':lambda d,s:d.polygon([(3,13),(16,3),(29,13),(16,16)],fill=(206,180,110),outline=DARK) if s=='head' else 0}
for m in re.finditer(r'^\t"(\w+)": \{"type".*?"look": "(\w+)", "hue": (\d+)',src,re.M):
    if m[1] not in CR: continue
    for i,slot in enumerate(SLOTS):
        im=dye(Image.open(I+WORN[m[2]][i]+'.png'),int(m[3])); CR[m[1]](ImageDraw.Draw(im),slot); im.save(I+'%s_%s.png'%(m[1],slot))
# weapons: the tomb's, in new lacquer, each with something of its own
for n,old,h in [("jade_jian","dynasty_khopesh",25),("heavenmender","sun_kings_verdict",26),("dragonparting_qiang","pharaohs_lance",26),("moondrinker","horizon_bow",27),("zhuge_ninebolt","scorpion_ballista",25),("houyis_tenth","ray_of_noon",26),("serpents_tongue","scorpion_fang",25),("falling_petals","mirage_needles",26),("bamboo_whisper","asps_kiss",25),("tengshes_shadow","jackals_hush",27),("ruyi_scepter","sunken_scepter",25),("rainwriter","ankh_wand",27),("ferrymans_lantern","crook_of_kings",26),("tigerstep_wraps","pharaoh_fists",27),("firecracker_king","sandblaster",26),("new_years_regret","canopic_keg",26)]:
    im=dye(Image.open(I+old+'.png'),h,.88); d=ImageDraw.Draw(im)
    if h!=27: d.line([(24,20),(26,25),(24,30)],fill=(216,53,47),width=2); d.point([(25,30),(23,31)],fill=(255,140,120)) # a red tassel
    im.save(I+n+'.png')
for n,old,h in [("seafiller_wings","buzzard_cloak",27),("ninetails_mantle","moonpelt_cloak",27),("floodgods_mantle","buzzard_cloak",25),("wupo_mantle","suncaller_mantle",23),("white_tiger_gauntlets","colossus_gauntlets",27),("azure_scale_plate","duneswallower_plate",25),("phoenix_crown","sphinx_nemes",26),("xuanwu_greaves","scarab_greaves",23),("rootwalker_sabatons","bulwark_sabatons",11),("cloudserpent_boots","jackal_sandals",23),("bruiser_greaves","bronzebound_greaves",22),("stiffbone_gauntlets","colossus_gauntlets",22),("hundred_pace_grips","falconer_grips",25),("ghostscript_robe","suncaller_mantle",25),("millipede_greaves","scarab_greaves",27),("xiangliu_crown","crown_of_teeth",22),("eye_of_the_storm","lookout_lenses",27),("willow_lens","lookout_lenses",25),("hermits_spectacles","lookout_lenses",24),("cloudsilk_cape","duneweave_cape",19)]: dye(Image.open(I+old+'.png'),h,.85).save(I+n+'.png')
LEAN={'light':(1.12,1.02,1.18),'medium':(1.08,.86,.62),'heavy':(.84,.94,1.1)}
for m in re.finditer(r'^\t"(\w+)": \{"own": "(\w+)"',src,re.M):
    if '"%s":'%m[1] not in new: continue
    for t,k in LEAN.items():
        if t==m[2]: continue
        im=Image.open(I+m[1]+'.png').convert('RGBA'); p=im.load()
        for y in range(im.height):
            for x in range(im.width):
                r,g,b,a=p[x,y]
                if not a or r+g+b<150: continue
                l=(r*.3+g*.55+b*.15)/255*.9+.08; p[x,y]=tuple(max(0,min(255,int(c*.55+v*l*255*.45))) for c,v in zip((r,g,b),k))+(a,)
        im.save(I+'%s_%s.png'%(m[1],t))
# rings: a band and a stone, or whatever sits where the stone should be
def ring(n,band,gem,shape='round'):
    im,d=cv(); E(d,16,20,9.5,9,mx(band,BK,.35)); E(d,16,19.4,9.5,8.6,band); E(d,16,20,5.8,5.4,(0,0,0,0)); d.ellipse([(16-5.8)*S,(20-5.4)*S,(16+5.8)*S,(20+5.4)*S],fill=(0,0,0,0)); L(d,[(8.5,15),(10.5,12.6)],1.4,mx(band,WH,.6))
    if shape=='round': E(d,16,9,5.4,5.2,gem); E(d,14.4,7.4,1.8,1.5,mx(gem,WH,.75)); E(d,17.4,11,2.4,1.6,mx(gem,BK,.25))
    if shape=='square': B(d,10,3,22,15,gem,1); B(d,12,5,20,13,mx(gem,BK,.3),1); B(d,13,6,19,12,mx(gem,WH,.35)); L(d,[(14.5,7),(14.5,11),(17.5,11)],1,mx(gem,BK,.5))
    if shape=='flame': P(d,[(10,13),(11,7),(13,9),(16,1),(19,8),(22,6),(22,13),(16,16)],gem); P(d,[(13,13),(16,6),(19,13),(16,15)],mx(gem,(255,250,180,255),.7))
    if shape=='fang': P(d,[(11,14),(21,14),(20,6),(15,0),(17,7)],gem); P(d,[(13,13),(16,13),(16,7)],mx(gem,WH,.6))
    if shape=='legs': E(d,16,8,7,4.6,gem); [L(d,[(16+x,11),(16+x*1.5,15)],1,(255,180,80,255)) for x in(-6,-3,0,3,6)]; E(d,14,7,2,1.4,mx(gem,WH,.7))
    icon(n,im)
ring('jingwei_pebble',hx('#dfe8f4'),hx('#6fc8f0')); ring('azure_pearl_ring',hx('#3fae78'),hx('#e8fff4')); ring('phoenix_ash_ring',hx('#c8452e'),hx('#ff8a2e'),'flame'); ring('tortoise_seal',hx('#4c4a72'),hx('#5fe0d0'),'square'); ring('galeborn_ring',hx('#e8c88a'),hx('#cfe8ff'),'fang'); ring('hundredfold_ring',hx('#2f7fc0'),hx('#3fa8e8'),'legs'); ring('ninefold_seal',hx('#1f8a70'),hx('#ffd24a'),'square'); ring('pillarbreaker_ring',hx('#3f6ab8'),hx('#ff5a3c'),'fang'); ring('rootbound_ring',hx('#8a5a3a'),hx('#7ac04a')); ring('sapglass_ring',hx('#b07a3a'),hx('#ffb43a'))
def studs(n,c,kind):
    im,d=cv()
    for x,y in((9,9),(23,13)):
        L(d,[(x,y-5),(x,y)],1.2,G)
        if kind=='flame': P(d,[(x-5,y+6),(x-3,y+1),(x,y-3),(x+2,y+1),(x+5,y+5),(x+2,y+13),(x-3,y+12)],c); P(d,[(x-2,y+8),(x,y+3),(x+2,y+8),(x,y+11)],WH)
        if kind=='pin': L(d,[(x-3,y),(x+4,y+14)],2,G); E(d,x-3,y,3.4,3.4,c); E(d,x-4,y-1,1.2,1.2,WH)
        if kind=='drop': E(d,x,y+5,4.6,5.4,c); E(d,x-1.5,y+3.4,1.4,1.8,mx(c,WH,.75)); L(d,[(x,y+10),(x,y+15)],1.4,hx('#d8352f'))
        if kind=='brush': B(d,x-3,y,x+3,y+9,c,1.5); L(d,[(x-1.4,y+2.5),(x+1.4,y+2.5)],1,WH); L(d,[(x,y+2),(x,y+7)],1,WH)
    icon(n,im)
studs('ghostlight_hairpin',hx('#8affc8'),'pin'); studs('foxfire_studs',hx('#6fc8ff'),'flame'); studs('inkjade_studs',hx('#2f8a6a'),'brush'); studs('tea_masters_studs',hx('#9ad0a8'),'drop')
def beads(n,cs,mid,draw=None):
    im,d=cv()
    for i in range(15):
        a=-.6+i*(math.pi+1.2)/14; E(d,16-math.cos(a)*11.5,11+math.sin(a)*11.5,2.5,2.5,cs[i%len(cs)]); E(d,15.3-math.cos(a)*11.5,10.3+math.sin(a)*11.5,.8,.8,WH)
    if draw: draw(d)
    else: E(d,16,23.5,4.4,4.4,mid); E(d,14.7,22,1.3,1.3,WH); L(d,[(16,27.5),(16,31)],1.8,hx('#d8352f'))
    icon(n,im)
beads('tigerseye_mala',[hx('#f2f2ff'),BK],hx('#ffd24a')); beads('heartwood_mala',[hx('#a8683a'),hx('#7a4a2a')],hx('#7ad05a')); beads('tengshe_fang',[hx('#5a8a3a'),hx('#86c84a')],0,lambda d:(P(d,[(12,20),(20,20),(18,31),(16,26)],hx('#fff4d8')),P(d,[(12,20),(15,20),(16,26)],WH),E(d,18,30.6,1.2,1.2,hx('#9fe04a'))))
beads('moongate_pendant',[hx('#8fa8b0'),hx('#c8d8dc')],0,lambda d:(E(d,16,23,6.4,6.4,hx('#e8f4f0')),E(d,16,23,3.4,3.4,hx('#3f8a7a')),E(d,15,22,1,1,hx('#c0fff0'))))
# wood and boards
for n,c,bk,leaf in(('bamboo_log','#9ccc5a','#5f8a3a',1),('camphor_log','#b0705a','#7a4438',0),('spiritwood_log','#e8ecff','#a8b0dc',0),('heavenwood_log','#ffd86a','#b8782a',0)):
    c,bk=hx(c),hx(bk); im,d=cv()
    for k,(x,y) in enumerate(((2,15),(6,8),(5,21))):
        P(d,[(x,y),(x+19,y-5),(x+21,y+1),(x+3,y+7)],mx(c,BK,.12*k)); P(d,[(x,y),(x+19,y-5),(x+19.6,y-3),(x+1,y+2)],mx(c,WH,.4)); E(d,x+1.5,y+3.4,2.6,3.6,bk); E(d,x+1.5,y+3.4,1.4,2,mx(bk,WH,.5) if not leaf else BK)
        if leaf: L(d,[(x+9,y-2),(x+11,y+4.6)],1.2,hx('#eef0b0'))
    icon(n,im)
    im,d=cv()
    for x,y in((3,20),(5,13),(2,6)): P(d,[(x,y+3),(x+19,y-2),(x+26,y+1),(x+7,y+6)],mx(c,WH,.3)); P(d,[(x,y+3),(x+7,y+6),(x+7,y+9),(x,y+6)],mx(c,BK,.45)); P(d,[(x+7,y+6),(x+26,y+1),(x+26,y+4),(x+7,y+9)],mx(c,BK,.15)); L(d,[(x+6,y+3),(x+18,y)],.8,mx(c,BK,.1))
    icon(n+'_plank',im)
def ore(n,rock,c,hi):
    im,d=cv(); P(d,[(3,20),(8,10),(18,8),(27,13),(29,22),(22,28),(8,28)],rock); P(d,[(8,10),(18,8),(20,14),(10,17)],mx(rock,WH,.25)); P(d,[(22,28),(29,22),(27,13),(21,18)],mx(rock,BK,.3))
    for x,y,r in((10,18,4),(18,15,5),(20,23,4),(12,25,2.6)): P(d,[(x-r,y),(x-r*.3,y-r*1.3),(x+r,y-r*.3),(x+r*.5,y+r*.9)],c); P(d,[(x-r,y),(x-r*.3,y-r*1.3),(x,y)],hi)
    icon(n,im)
ore('raw_jade',hx('#5f7068'),hx('#3fd08a'),hx('#c0ffe0')); ore('cinnabar',hx('#6a5458'),hx('#e8402f'),hx('#ffb08a')); ore('moonsilver_ore',hx('#4f5478'),hx('#c8d8ff'),WH); ore('dragonvein_ore',hx('#4a3a48'),hx('#ff5a3a'),hx('#ffd08a'))
im,d=cv(); L(d,[(16,10),(17,3)],1.6,hx('#7a4a30')); P(d,[(17,6),(27,2),(25,9)],hx('#5fb05a')); E(d,13,18,8.6,10,hx('#ff8a90')); E(d,19,18,8.6,10,hx('#ffa8a0')); E(d,12,14,3.4,4,hx('#ffe0d4')); L(d,[(16,9),(17.4,18),(16,27)],1.1,hx('#d8586a')); icon('immortal_peach',im)
im,d=cv(); [ (B(d,x-2,y,x+2,29,hx('#b0543c'),1),E(d,x,y,w,w*.55,hx('#b8302c')),E(d,x,y-1,w*.9,w*.4,hx('#f08058')),E(d,x,y+w*.35,w*.9,1,hx('#f6e2b0'))) for x,y,w in((10,17,7.5),(21,9,8.5)) ]; icon('lingzhi',im)
im,d=cv(); P(d,[(12,11),(20,11),(22,18),(20,24),(23,31),(18,27),(15,31),(13,26),(8,30),(11,22),(9,17)],hx('#f0cf90')); L(d,[(11,15),(5,20)],2,hx('#f0cf90')); L(d,[(21,15),(28,19)],2,hx('#f0cf90')); L(d,[(13,19),(18,18.6)],1,hx('#b88a4a')); E(d,14,15.4,.9,1.1,BK); E(d,18,15.4,.9,1.1,BK); [P(d,[(16,11),(16+x,3-abs(x)*.1),(16+x*.5,9)],hx('#4fa05a')) for x in(-9,-5,5,9)]; E(d,16,4,2.6,2.6,hx('#e8402f')); icon('spirit_ginseng',im)
im,d=cv(); E(d,16,26,12,3.6,hx('#3f9a80')); [P(d,[(16,25),(16+x,y),(16+x*.45,y-1.5)],c) for x,y,c in((-13,16,hx('#a8d8ff')),(13,16,hx('#a8d8ff')),(-9,10,hx('#dff2ff')),(9,10,hx('#dff2ff')))]; [P(d,[(16+x,25),(16+x*1.3-4,14),(16+x*1.3,5),(16+x*1.3+4,14)],c) for x,c in((-5,hx('#e8f6ff')),(5,hx('#e8f6ff')),(0,WH))]; E(d,16,21,3,2.4,hx('#ffe27a')); icon('snow_lotus',im)
def fish(n,c,fin,extra=None):
    im,d=cv(); P(d,[(21,16),(30,8),(28,16),(30,24)],fin); P(d,[(12,10),(18,4),(21,11)],fin); P(d,[(13,21),(17,27),(20,21)],fin); E(d,13,16,10.5,6.6,c); E(d,12,18.6,8,3.4,mx(c,WH,.55)); [d.arc([(x-2)*S,(12)*S,(x+2)*S,(18)*S],270,90,fill=mx(c,BK,.35),width=S) for x in(12,16,19)]; E(d,6.5,14.4,1.9,1.9,WH); E(d,6.2,14.4,1,1,BK)
    if extra: extra(d)
    icon(n,im)
lan=lambda d:(L(d,[(6,10),(4,4),(8,2)],1.2,hx('#8a5a3a')),E(d,8.6,3.4,3,3,hx('#ffe27a')),E(d,8,3,1.2,1.2,WH)); wh=lambda d:(L(d,[(3.5,18),(1,23),(4,27)],1.2,hx('#ffe9a0')),L(d,[(5,19.6),(6,25),(9,27)],1.2,hx('#ffe9a0')),L(d,[(8,10),(10,4),(8,1)],1.4,hx('#e8d8b0')))
fish('jadefin',hx('#3fbf80'),hx('#1f8a6a')); fish('imperial_jadefin',hx('#5fe8a8'),G); fish('lanternfish',hx('#c8763a'),hx('#e8a04a'),lan); fish('festival_lanternfish',hx('#e8402f'),G,lan); fish('little_dragonfish',hx('#e0583c'),hx('#ffb04a'),wh); fish('true_dragonfish',hx('#ffc83a'),hx('#e8402f'),wh); sp=lambda c:(lambda d:[E(d,x,y,r,r*.7,c) for x,y,r in((14,12.6,2.6),(19,16,2.2),(9,11.6,1.8))]); fish('moon_koi',hx('#e8ecff'),hx('#b8c4ff'),sp(hx('#8fa0f0'))); fish('eclipse_koi',hx('#2c2448'),hx('#ff8a3a'),sp(hx('#ffc84a')))
def bottle(n,c,tie,lab=None):
    im,d=cv(); E(d,16,21,9.5,9.5,mx(c,BK,.25)); E(d,15.4,20.4,9,9,c); B(d,12.5,6,19.5,13,mx(c,WH,.2),1); B(d,11,4,21,7.5,hx('#8a5a3a'),1); B(d,11.5,10,20.5,12.5,tie,1); E(d,12,17,2.2,3.4,mx(c,WH,.75)); B(d,14,17,22,26,hx('#f6e2a8'),.6); L(d,[(16,19.4),(20,19.4)],1.1,hx('#c02a2a')); L(d,[(18,19),(18,24.5)],1.1,hx('#c02a2a')); L(d,[(16,22.4),(20,22.4)],1.1,hx('#c02a2a')); icon(n,im)
bottle('spirit_potion',hx('#f04a5a'),G); bottle('spirit_tonic',hx('#4a9af0'),G); bottle('black_turtle_soup',hx('#5a4a9a'),hx('#5fe0d0')); bottle('nine_suns_elixir',hx('#ffc23a'),hx('#e8402f')); bottle('peach_wine',hx('#ff9aa8'),hx('#7ad05a'))
im,d=cv(); E(d,16,20,13,8.5,hx('#7a2a1c')); E(d,16,18,13,8.5,hx('#e8a02e')); E(d,16,17.4,10.6,6.6,hx('#ffd870')); [L(d,[(x,13),(x+1.6,16),(x-.4,21)],2,BK) for x in(11,16,21)]; icon('tiger_balm',im)
def bowl(n,c,fill,top):
    im,d=cv(); top(d); P(d,[(2,15),(30,15),(25,27),(7,27)],c); B(d,10,26,22,29,mx(c,BK,.3),1); E(d,16,15,14,3.8,mx(c,WH,.5)); E(d,16,15.2,12,2.8,fill); L(d,[(6,20),(26,20)],1.4,G); icon(n,im)
st=lambda d:[L(d,[(x,12),(x-2,8),(x+1,5),(x-1,1)],1.5,(236,246,255,255)) for x in(11,17,22)]
bowl('crane_tea',hx('#f0f4f4'),hx('#a8c86a'),st); bowl('jadefin_congee',hx('#3f9a7a'),hx('#fff8e6'),st); bowl('lantern_hotpot',hx('#b8302c'),hx('#ff9a4a'),lambda d:(st(d),E(d,11,13,3,2.4,hx('#f6e2b0')),E(d,20,13,3.4,2.4,hx('#7ad05a')))); bowl('immortal_banquet',hx('#d8a83a'),hx('#ffb8a8'),lambda d:(st(d),E(d,11,13,3.6,2.8,hx('#ff8a90')),E(d,20,13,3.6,2.6,hx('#dfe4ff')),E(d,15.6,11.6,2.6,2,hx('#7ad05a')))); bowl('longevity_noodles',hx('#3f5aa8'),hx('#f6d88a'),lambda d:(L(d,[(20,15),(29,1)],1.4,hx('#8a4a2a')),L(d,[(23,15),(31,3)],1.4,hx('#8a4a2a')),[L(d,[(8+x*3,14),(9+x*3,9),(20,8)],1.3,hx('#ffe9a8')) for x in range(4)]))
im,d=cv(); P(d,[(2,13),(30,13),(25,25),(7,25)],hx('#8fc8a8')); B(d,11,24,21,28,hx('#5f9a80'),1); E(d,16,13,14,3.6,hx('#c8f0d8')); E(d,16,13.4,12,2.6,hx('#4f8a72')); P(d,[(24,11.6),(28,11),(26,16)],(0,0,0,0)); L(d,[(8,18),(12,22),(14,18)],1,hx('#4f8a72')); icon('celadon_bowl',im)
im,d=cv(); E(d,16,15,12.5,12.5,hx('#8a6a2a')); E(d,16,15,11,11,hx('#d8a84a')); E(d,16,15,8,8,hx('#a8e0d0')); P(d,[(11,20),(19,9),(21,11),(13,22)],hx('#e8fff6')); L(d,[(16,27),(16,31)],2.4,hx('#d8352f')); icon('bronze_mirror',im)
def plume(n,c,tip,eye=None,bend=6):
    im,d=cv(); pts=[(6+i*1.15+math.sin(i/18*math.pi)*-bend*.4,29-i*1.5) for i in range(18)]
    for i,(x,y) in enumerate(pts[3:]): w=5.5*math.sin(min(1,(i+2)/12)*math.pi*.62+.3); k=mx(c,tip,i/14); L(d,[(x,y),(x-w,y-3)],1.9,k); L(d,[(x,y),(x+w,y+2.4)],1.9,mx(k,BK,.18))
    L(d,pts,1.2,mx(tip,WH,.5))
    if eye: E(d,pts[15][0],pts[15][1],3.6,3.6,eye); E(d,pts[15][0],pts[15][1],1.8,1.8,BK)
    icon(n,im)
plume('spirit_plume',hx('#4aa8d8'),hx('#eafaff')); plume('vermilion_plume',hx('#c82c20'),hx('#ffb83a'),hx('#3fd0c0')); plume('gale_pinion',hx('#8a78a8'),hx('#fff6e4'))
im,d=cv(); P(d,[(9,2),(23,2),(23,26),(19,30),(16,26),(13,30),(9,26)],hx('#f6d66a')); B(d,9,2,23,5,hx('#c02a2a')); L(d,[(12,9),(20,9)],1.5,hx('#c02a2a')); L(d,[(16,7),(16,22)],1.5,hx('#c02a2a')); L(d,[(12,13),(20,13),(12,18),(20,18)],1.4,hx('#c02a2a')); E(d,16,22,2,2,hx('#c02a2a')); icon('witch_talisman',im)
im,d=cv(); P(d,[(6,26),(9,14),(17,5),(28,3),(20,10),(17,20),(12,28)],hx('#e8ecff')); P(d,[(6,26),(9,14),(17,5),(21,4.4),(13,13),(9,24)],WH); [L(d,[(9+k*4,24-k*6),(14+k*3,25-k*6.4)],1.8,BK) for k in range(3)]; icon('white_tiger_claw',im)
im,d=cv(); [L(d,[(4+k*5,29),(6+k*5+math.sin(k)*3,20),(13+k*4,12),(20+k*3,4+k*2)],2.2-.3*k,c) for k,c in enumerate((hx('#2fa86a'),hx('#8fe8b0'),hx('#ffe9a0')))]; E(d,10,26,4.5,3,hx('#1f8058')); icon('azure_whisker',im)
def scale(n,c,hi,sp=False):
    im,d=cv(); P(d,[(16,2),(28,9),(26,22),(16,30),(6,22),(4,9)],c); P(d,[(16,2),(4,9),(6,22),(16,16)],mx(c,hi,.55)); P(d,[(16,16),(6,22),(16,30)],mx(c,hi,.25)); L(d,[(9,11),(16,7),(23,11)],1.4,hi); L(d,[(10,16),(16,12.4),(22,16)],1.2,mx(c,hi,.6))
    if sp: [P(d,[(x,8),(x+s*5,4),(x,13)],hx('#ffb04a')) for x,s in((26,1),(6,-1))]
    icon(n,im)
scale('tortoise_plate',hx('#3a385c'),hx('#5fe0d0')); scale('serpent_scale',hx('#2a9a80'),hx('#d8ffc0')); scale('centipede_plate',hx('#2a70b8'),hx('#a8e8ff'),True)
im,d=cv(); P(d,[(7,4),(24,2),(27,14),(22,30),(9,29),(5,16)],hx('#5a4450')); [L(d,[(9+k*4,5),(8+k*4.4,16),(11+k*3.4,28)],1.3,mx(hx('#5a4450'),hx('#b098a8'),.6)) for k in range(4)]; E(d,16,16,3.6,4.6,BK); E(d,16,16,1.8,2.6,hx('#b06aff')); icon('spirit_bark',im)
im,d=cv(); P(d,[(5,29),(7,18),(13,9),(22,2),(26,6),(27,14),(20,24),(11,29)],hx('#eef8ff')); P(d,[(22,2),(26,6),(27,14),(20,10)],hx('#5fa0f0')); P(d,[(16,7),(22,2),(20,10),(23,18),(17,14)],hx('#a8d8ff')); L(d,[(8,25),(14,17)],1.4,hx('#c8e0f4')); icon('foxfire_tail',im)
im,d=cv(); B(d,6,17,26,29,hx('#3fc08a'),1); B(d,6,17,26,20,hx('#a8ffd0'),1); B(d,8,26,24,29,hx('#c8302a')); P(d,[(10,17),(9,9),(13,12),(16,4),(19,12),(23,9),(22,17)],hx('#2f9a70')); E(d,16,9,3,3,hx('#a8ffd0')); E(d,13.6,14,1,1,BK); E(d,18.4,14,1,1,BK); icon('imperial_seal',im)
im,d=cv(); E(d,16,16,13,13,hx('#7ab8ff')); E(d,15,15,11,11,hx('#c8e8ff')); E(d,12,11,4,3.4,WH); d.arc([7*S,8*S,25*S,26*S],20,200,fill=hx('#3fae78'),width=int(2.6*S)); P(d,[(24,18),(29,13),(27,21)],hx('#3fae78')); [P(d,[(16+math.cos(a)*12,16+math.sin(a)*12),(16+math.cos(a+.2)*16,16+math.sin(a+.2)*16),(16+math.cos(a+.45)*12,16+math.sin(a+.45)*12)],G) for a in(3.6,4.4,5.2)]; icon('dragon_pearl',im)
im,d=cv(); P(d,[(16,1),(25,17),(25,23),(16,31),(7,23),(7,17)],hx('#b07aff')); P(d,[(16,1),(7,17),(7,23),(16,18)],hx('#ff9ad8')); P(d,[(16,18),(25,23),(16,31)],hx('#5fe0d0')); P(d,[(16,8),(12,17),(16,15)],WH); icon('tear_of_nuwa',im)
# companions: the whole creature, small
def crea(n,to,box=(0,0,1,1),row=1,col=1):
    im=Image.open(R+'assets/sprites/creatures/%s.png'%n).convert('RGBA'); k=im.height//8; c=im.crop((col*k,row*k,col*k+k,row*k+k)); c=c.crop(c.getbbox()); c=c.crop((int(c.width*box[0]),int(c.height*box[1]),int(c.width*box[2]),int(c.height*box[3]))); c=c.crop(c.getbbox()); q=30/max(c.size); c=c.resize((max(1,int(c.width*q)),max(1,int(c.height*q))),Image.LANCZOS if q<.6 else 0); px=c.load()
    for y in range(c.height):
        for x in range(c.width): px[x,y]=px[x,y][:3]+(255 if px[x,y][3]>120 else 0,)
    o=Image.new('RGBA',(32,32)); o.alpha_composite(c,((32-c.width)//2,(32-c.height)//2)); o.save(I+to+'.png')
crea('tengshe','noodle'); crea('gonggong','puddle',(0,0,1,.62)); crea('nine_tails','kohaku'); crea('dijiang','gust',(0,0,1,.75)); crea('jingwei','pebble')
# the box
im=Image.open(I+'tomb_box.png').convert('RGBA'); im=dye(im,25,.85); d=ImageDraw.Draw(im); d.rectangle((13,9,19,24),fill=(246,214,106),outline=DARK); d.line([(15,12),(17,12)],fill=(192,42,42)); d.line([(16,11),(16,21)],fill=(192,42,42)); d.line([(15,16),(17,16)],fill=(192,42,42)); im.save(I+'jianmu_box.png')
# Mei Lin, the smith: Zahra's sheet in jade and red, under a bamboo hat
im=Image.open(R+'assets/sprites/creatures/sandsmith.png').convert('RGBA'); px=im.load(); import colorsys
for y in range(im.height):
    for x in range(im.width):
        r,g,b,a=px[x,y]
        if not a: continue
        h,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
        if .42<h<.62 and s>.25: h,s=.0,min(1,s*1.25) # what was blue is red now
        elif .09<h<.17 and s>.3: h,s,v=.42,s*.75,v*.92 # and the gold is jade
        px[x,y]=tuple(int(c*255) for c in colorsys.hsv_to_rgb(h,s,v))+(a,)
im.save(R+'assets/sprites/creatures/jadesmith.png')
# ---- stickers
exec(open(H+'/stickers.py').read().split('# creatures\n')[0].replace('__file__','(H+"/stickers.py")'))
fc=open(H+'/outfits.py').read(); K={'OUT':OUT}; exec(fc[fc.index('def foil(name):'):fc.index('def stick(name,im):')])
def fit(s,n=44): k=n/max(s.size); return s.resize((max(1,int(s.width*k)),max(1,int(s.height*k))),0) if k<1 else s
badge('wing_it',(60,120,170,255),(200,244,255,255),fit(sprite('jingwei',row=0),44),0)
badge('which_witch',(58,36,84,255),(246,214,106,255),fit(sprite('wupo',(0,0,1,.62)),38),0,'shield')
badge('easy_tiger',(216,64,52,255),(255,236,200,255),fit(sprite('white_tiger',row=1),42),1,'burst')
badge('slow_and_steady',(36,84,90,255),(95,224,208,255),fit(sprite('black_tortoise',row=1),42),1)
badge('bark_worse_than_bite',(70,44,86,255),(176,106,255,255),fit(sprite('shuyao',(0,.05,1,1)),42),0,'shield')
badge('hiss_and_make_up',(214,92,120,255),(255,214,224,255),fit(sprite('tengshe',row=1,col=1),42),1)
badge('leg_day',(28,64,120,255),(255,176,74,255),fit(sprite('aqua_centipede',row=1),44),0,'diamond')
im,d=cv() # dumpling
E(d,25,31,20,12,(255,240,214,255)); P(d,[(6,29),(12,15),(25,9),(38,15),(44,29)],(255,240,214,255)); [L(d,[(25,10),(x,26)],1.3,(214,184,150,255)) for x in(10,17,25,33,40)]; E(d,25,10,4,3,(255,250,236,255)); E(d,18,30,1.8,2.4,DARK); E(d,32,30,1.8,2.4,DARK); E(d,14,34,2.6,1.6,(255,160,160,255)); E(d,36,34,2.6,1.6,(255,160,160,255)); L(d,[(22,34),(25,36),(28,34)],1.3,DARK); finish('dim_sum_of_its_parts',down(im))
badge('foxy',(34,58,120,255),(200,240,255,255),fit(sprite('nine_tails',row=0),44),0,'burst')
im,d=cv(); [ (L(d,[(x,0),(x,y-7)],1,(138,90,58,255)),E(d,x,y,r,r*1.05,(226,52,44,255)),E(d,x-r*.3,y,r*.3,r,(255,150,90,255)),B(d,x-r*.5,y-r*1.2,x+r*.5,y-r*.9,G),B(d,x-r*.5,y+r*.9,x+r*.5,y+r*1.2,G),L(d,[(x,y+r*1.2),(x,y+r*1.9)],1.4,G)) for x,y,r in((13,18,9),(35,24,11)) ]; finish('light_reading',down(im))
# from the last chest, in foil
def stick(n,im): finish(n,down(im)); foil(n)
im,d=cv(); [E(d,25+math.cos(k*.698+.35)*17,24+math.sin(k*.698+.35)*17,7.4,7.4,(42,154,128,255) if k%2 else (79,208,160,255)) for k in range(9)]; [(E(d,25+math.cos(k*.698+.35)*18-2,23+math.sin(k*.698+.35)*17,1.4,1.9,(255,236,120,255)),E(d,25+math.cos(k*.698+.35)*18+2,23+math.sin(k*.698+.35)*17,1.4,1.9,(255,236,120,255))) for k in range(9)]; E(d,25,24,12,12,(26,106,104,255)); text(d,'x9',25,24,12,(255,240,170,255)); stick('many_happy_returns',im)
im,d=cv(); E(d,25,25,24,24,(40,110,170,255)); [ (E(d,25+math.cos(a)*11,25+math.sin(a)*11,8,8,c),E(d,25+math.cos(a+.8)*13,25+math.sin(a+.8)*13,5.6,5.6,c2),E(d,25+math.cos(a+1.4)*14,25+math.sin(a+1.4)*14,3.4,3.4,c),P(d,[(25+math.cos(a+1.6)*13,25+math.sin(a+1.6)*13),(25+math.cos(a+2.1)*20,25+math.sin(a+2.1)*20),(25+math.cos(a+2.1)*9,25+math.sin(a+2.1)*9)],c2),E(d,25+math.cos(a-.35)*12,25+math.sin(a-.35)*12,1.5,1.5,DARK)) for a,c,c2 in((0,(255,250,240,255),(240,84,50,255)),(math.pi,(240,84,50,255),(255,250,240,255))) ]; stick('koi_to_the_city',im)
im,d=cv(); [P(d,[(25,25),(25+math.cos(i*math.pi/10-.1)*25,25+math.sin(i*math.pi/10-.1)*25),(25+math.cos(i*math.pi/10+.1)*25,25+math.sin(i*math.pi/10+.1)*25)],(255,206,74,255)) for i in range(20)]; E(d,25,25,17,17,(178,34,44,255)); d.arc([12*S,12*S,38*S,38*S],30,330,fill=(255,206,74,255),width=int(4.5*S)); P(d,[(36,18),(44,14),(41,24)],(255,206,74,255)); E(d,25,25,6,6,(95,240,176,255)); E(d,23,23,2,2,(255,255,255,255)); stick('mandate_of_heaven',im)
im,d=cv(); P(d,[(2,40),(4,22),(14,8),(28,5),(40,12),(38,20),(30,15),(22,18),(24,28),(36,34),(48,33),(48,44),(2,44)],(63,138,224,255)); P(d,[(6,40),(9,24),(17,13),(28,9),(35,13),(27,12),(18,18),(18,30),(30,39)],(143,232,255,255)); [E(d,x,y,r,r,(255,255,255,255)) for x,y,r in((40,12,4),(44,18,2.4),(36,7,2.6),(47,10,1.6),(30,30,2))]; stick('high_tide',im)
im,d=cv(); E(d,25,25,24,24,(28,24,74,255)); P(d,[(25,2),(30,14),(24,20),(33,28),(26,36),(30,48),(20,40),(24,30),(15,24),(22,14)],(255,154,216,255)); P(d,[(25,6),(28,14),(23,20),(30,28),(25,36),(27,43),(22,38),(26,30),(18,24),(24,15)],(255,255,255,255)); [E(d,x,y,1.3,1.3,(255,240,170,255)) for x,y in((10,16),(40,12),(42,32),(9,34),(36,42),(14,42))]; stick('sky_is_falling',im)
def plate(n,back,rim,ink,extra=None,after=None):
    im,d=cv()
    if extra: extra(d)
    B(d,2,14,48,37,rim,3); B(d,4,16,46,35,back,2)
    if after: after(d)
    text(d,'ME',25,26,13,ink); finish(n,down(im))
plate('hand_painted',(246,214,106,255),(192,42,42,255),(140,24,30,255),None,lambda d:[L(d,[(8,20),(14,20),(8,26),(14,26),(11,18),(11,32)],1.3,(192,42,42,255)),L(d,[(36,20),(42,20),(36,26),(42,26),(39,18),(39,32)],1.3,(192,42,42,255))])
plate('bamboozled',(36,70,48,255),(134,186,78,255),(236,255,200,255),lambda d:[B(d,x-3,8,x+3,42,(134,186,78,255),2) for x in(4,46)]+[L(d,[(x-3,y),(x+3,y)],1.2,(236,240,170,255)) for x in(4,46) for y in(17,26,35)])
print('done')
