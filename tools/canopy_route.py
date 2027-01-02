# Lays out the climb in world/dungeons/canopy.gd and checks every jump in it. Run from the project folder: python3 tools/canopy_route.py
# Everything turns round the trunk, so places are given as an angle in degrees, a distance from the middle and a height.
import math, re
G=[]; path=[]; SUM=60.0
def at(a,r): t=math.radians(a); return round(math.cos(t)*r,2), round(math.sin(t)*r,2)
def put(kind,a,r,y,half,main=True,**k):
    if not main: k['side']=True
    x,z=at(a,r); G.append(dict(kind=kind,x=x,z=z,y=round(y,2),half=half,**k))
    if main: path.append((kind,x,z,y,half))
def beam(a0,r0,y0,a1,r1,y1):
    p,q=at(a0,r0),at(a1,r1); G.append(dict(kind='beam',x=p[0],z=p[1],y=y0,to=[q[0],y1,q[1]])); path.append(('beam',*p,y0,.6)); path.append(('beam',*q,y1,.6))
def drift(a0,r0,a1,r1,y,every,lead=0.):
    p,q=at(a0,r0),at(a1,r1); G.append({'kind':'drift','from':list(p),'to':list(q),'every':every,'y':y,'half':1.5,'lead':lead}); path.append(('drift',*p,y,1.5)); path.append(('ride',*q,y,1.5))
def cache(n,a,r,y): x,z=at(a,r); G.append(dict(kind='cache',id='t%d'%n,x=x,z=z,y=y,turn=round(math.atan2(-x,-z),2)))
# 1 Shelf Steps: fungus up the side of the trunk
a=80; y=3.1
for i in range(9): put('shelf',a,7.4,y,1.15); a-=30; y+=1.05
put('shelf',-70,11.2,9.4,1.1,False); cache(1,-70,11.5,9.4)
put('deck',160,9.6,12.6,3.1,stage=1)
# 2 The Long Boughs
beam(142,11.2,12.6,121,18.0,14.4); G.append(dict(kind='blade',x=at(131,14.3)[0],z=at(131,14.3)[1],y=13.5,turn=1.0,every=3.0))
put('pad',118,19.4,14.6,1.5)
for i,b in enumerate((105,92,79)): put('pad',b,19.2,15.6+i,1.15)
put('pad',92,23.4,17.4,1.1,False); cache(2,92,23.8,17.4)
beam(70,18.4,17.9,36,11.6,20.2); G.append(dict(kind='blade',x=at(55,14.4)[0],z=at(55,14.4)[1],y=19.0,turn=-.4,every=2.7,lead=.8))
put('deck',20,10.0,20.4,3.1,stage=2)
# 3 Falling Leaves
drift(-10,11,-36,11,20.6,6.0); put('pad',-55,11,21.4,1.2); drift(-72,12,-72,17.4,21.8,5.6); put('pad',-86,18.6,22.7,1.2); drift(-98,18,-122,18,23.0,6.4,1.5)
put('pad',-137,17.0,24.0,1.2); put('pad',-100,22.6,24.2,1.1,False); cache(3,-100,23,24.2); put('deck',-156,13.0,25.0,3.1,stage=3)
# 4 Rotten Wood: every third one is sound
a=-178; y=25.9
for i in range(9): put('crumble' if i%3!=2 else 'pad',a,12,y,1.1); a-=20; y+=1.0
put('pad',-238,16.2,29.2,1.1,False); cache(4,-238,16.6,29.2)
put('deck',-360,11.4,34.9,3.1,stage=4)
# 5 Springcaps
for i in range(3): put('cap',-26-i*21,11.2,35.2+i*4.4,1.35)
put('pad',-47,15.6,40.6,1.1,False); cache(5,-47,16,40.6)
put('deck',-92,10.6,48.4,3.1,stage=5)
# 6 Into the Leaves
a=-118; y=49.4
for i in range(11): put('shelf' if i%2 else 'pad',a,7.6,y,1.15); a-=29; y+=1.0
last=path[-3:]; hole=(sum(p[1] for p in last)/3,sum(p[2] for p in last)/3)
put('pad',-300,12.0,55.6,1.1,False); cache(6,-300,12.4,55.6)
for p in path: pass
RISE,FAR=1.5,4.4; bad=0
for p,q in zip(path,path[1:]):
    if p[0]=='drift' or (p[0]=='beam' and q[0]=='beam'): continue
    d=math.hypot(p[1]-q[1],p[2]-q[2])-p[4]-q[4]; up=q[3]-p[3]; lim=(4.7,4.6) if p[0]=='cap' else (1.25,3.0 if up<.6 else 2.7)
    ok=up<=lim[0] and d<=lim[1]; bad+=not ok; print('%-8s>%-8s gap %5.2f up %5.2f %s'%(p[0],q[0],d,up,'' if ok else '<<<<'))
def gd(v): return 'true' if v is True else '{'+', '.join('"%s": %s'%(k,gd(x)) for k,x in v.items())+'}' if isinstance(v,dict) else ('"%s"'%v if isinstance(v,str) else '['+', '.join(map(gd,v))+']' if isinstance(v,list) else '%g'%v)
f='world/dungeons/canopy.gd'; s=open(f).read(); i=s.index('	# ROUTE'); j=s.index('	# END')
s=s[:i]+'	# ROUTE: written by tools/canopy_route.py\n'+''.join('	'+gd(g)+',\n' for g in G)+s[j:]
s=re.sub(r'const HOLE := .*','const HOLE := Vector2(%.2f, %.2f)'%hole,s); open(f,'w').write(s); print('hole',hole,'bad',bad,'pieces',len(G))
