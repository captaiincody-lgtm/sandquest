# The eight gods' symbols and their banners in five grades. Run from the project folder: python3 tools/placeholder_art/worship.py
import os, re, math
H=os.path.dirname(os.path.abspath(__file__))
exec(open(H+'/devotion_icons.py').read().split("im,d=cv(); g=hx('#8fe07a')")[0].replace('os.path.dirname(os.path.abspath(__file__))','H'))
G=re.findall(r'^\t"(\w+)": \{"name": "[^"]+", "of": "[^"]+", "ink": "(#\w+)", "cloth": "(#\w+)"',open(R+'data/worship.gd').read(),re.M)
def sym(d,g,c):
    k=mx(c,BK,.45); w=mx(c,WH,.55)
    if g=='aurelle': E(d,16,16,11,11,k); E(d,16,16,9.4,9.4,c); E(d,16,16,6.4,6.4,k); E(d,16,16,5,5,c); P(d,[(16,10),(18,16),(16,22),(14,16)],w); E(d,11,9.5,2.4,1.4,w)
    if g=='mnema': P(d,[(3,9),(15,12),(15,26),(3,23)],c); P(d,[(29,9),(17,12),(17,26),(29,23)],mx(c,BK,.15)); L(d,[(16,12),(16,27)],1.6,k); [L(d,[(5.5,13+i*3),(13,14.8+i*3)],1,k) for i in range(3)]; [L(d,[(26.5,13+i*3),(19,14.8+i*3)],1,k) for i in range(3)]; P(d,[(16,1),(18,6),(16,10),(14,6)],w)
    if g=='sorrel': [P(d,[(5,24-i*5),(27-i*3,8-i*1.5+i*4),(24-i*3,15+i*3),(12,26-i*3)],mx(c,BK,.22*i) if i else c) for i in(2,1,0)]; L(d,[(5,24),(27,8)],1.4,w); E(d,5.5,25,2.4,2.4,k)
    if g=='korrag': [(L(d,[(16-s*10,26),(16+s*9,6)],3.4,k),L(d,[(16-s*6,21.6),(16+s*9,6)],2.2,c),L(d,[(16-s*9.5,18.5),(16-s*3.5,24.5)],2.2,w)) for s in(-1,1)]; E(d,16,15.5,2.4,2.4,w)
    if g=='hesta': P(d,[(16,2),(23,11),(25,19),(21,26),(11,26),(7,19),(10,13),(12,15)],c); P(d,[(16,11),(20,18),(19,24),(13,24),(12,18)],w); L(d,[(5,28),(27,28)],2.6,k)
    if g=='verdane': L(d,[(16,30),(16,8)],1.8,k); [(E(d,16-4.4,10+i*5,3.6,2.6,c),E(d,16+4.4,10+i*5,3.6,2.6,mx(c,BK,.15))) for i in range(4)]; E(d,16,5,2.6,3.8,w)
    if g=='bram': L(d,[(8,27),(20,13)],3.2,k); L(d,[(8,27),(20,13)],1.8,w); P(d,[(12,6),(18,3),(29,12),(25,18),(20,15),(17,11)],c); L(d,[(14,6.4),(26,15)],1.2,w)
    if g=='vey': P(d,[(3,16),(10,9),(16,7),(22,9),(29,16),(22,23),(16,25),(10,23)],c); E(d,16,16,6.4,6.4,k); E(d,16,16,2,5.6,w); [L(d,[(16+x,5),(16+x*1.5,1.5)],1.4,c) for x in(-7,0,7)]
for g,ink,_ in G: im,d=cv(); sym(d,g,hx(ink)); icon('god_'+g,im)
im,d=cv(); [L(d,[(16+x*.3,16),(16+x,3+abs(x)*.5)],1.5,hx('#ffe08a')) for x in(-10,-5,0,5,10)]; E(d,16,23,12.5,6,hx('#b8872a')); E(d,16,21.6,11.6,5,hx('#ffcf4a')); E(d,16,21.6,8.6,3.4,hx('#fff4c8')); icon('worship',im)
O=R+'assets/worship/'; os.makedirs(O,exist_ok=True)
for g,ink,cloth in G:
    s=Image.open(I+f'god_{g}.png').convert('RGBA')
    for n in range(1,6):
        W,T=40,80; im=Image.new('RGBA',(W,T),(0,0,0,0)); px=im.load(); c,k=hx(cloth),hx(ink); tr=[mx(hx(cloth),BK,.35),hx('#c8814a'),hx('#f0c850'),hx('#ffd75e'),hx('#fff0b0')][n-1]
        for y in range(T):
            for x in range(W):
                cut=T-1-abs(x-W/2+.5)*(.55 if n<3 else .9) if n!=2 and n!=4 else T-1-(6 if (x//5)%2 else 0)   # a point, or tassels
                if y>cut: continue
                q=mx(c,BK,.10*((x//4)%2)+.12*(y/T)); edge=min(x,W-1-x,y)
                if n>=4 and (x+y)%8==0 and 4<edge: q=mx(q,k,.28)                                                   # woven in
                if edge<1 or cut-y<1: q=mx(c,BK,.5)
                elif edge<(2 if n<3 else 3) or cut-y<2: q=tr
                elif n>=3 and edge==4: q=mx(tr,BK,.25)
                px[x,y]=q
        if n==5:                                                                                                    # rays behind the symbol
            d=ImageDraw.Draw(im)
            for i in range(16): a=i*math.pi/8; d.line((20,36,20+math.cos(a)*15,36+math.sin(a)*19),fill=mx(hx(cloth),k,.55))
        im.alpha_composite(s,(4,20))
        if n>=3: [ImageDraw.Draw(im).polygon([(20,y-3),(23,y),(20,y+3),(17,y)],fill=tr) for y in((11,60) if n<5 else (10,60,67))]
        im.save(O+f'{g}_{n}.png')
# a night by the fire: what the camp on the Ladder Tree gives you
im,d=cv(); E(d,16,16,14,14,hx('#2c3a5a')); [E(d,x,y,.9,.9,WH) for x,y in((7,9),(24,7),(26,14),(11,5))]; L(d,[(6,26),(26,22)],3.2,hx('#7a4a2c')); L(d,[(6,22),(26,26)],3.2,hx('#9a6238')); P(d,[(16,6),(21,13),(22,19),(19,24),(13,24),(10,19),(12,13),(14,14)],hx('#ff8a2e')); P(d,[(16,13),(19,18),(18,23),(14,23),(13,18)],hx('#ffe08a')); icon('canopy_rest',im)
