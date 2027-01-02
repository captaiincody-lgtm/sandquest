# The two bosses behind the last boss: the chieftains' own sheets, grown darker and set alight. Run from the project folder after any
# change to goblin_chieftain.png or sandgoblin_chieftain.png: python3 tools/placeholder_art/risen.py
import os, math
import numpy as np
from PIL import Image
D=os.path.dirname(os.path.abspath(__file__))+'/../../assets/sprites/creatures/'
COLS=29
def ramp(l,stops):
    xs=[s[0] for s in stops]; return np.stack([np.interp(l,xs,[s[1][k] for s in stops]) for k in range(3)],-1)
def near(a,c,tol): return np.abs(a[...,:3].astype(int)-np.array(c)).sum(-1)<tol
def rise(src,out,skin,stops,fire,eyes,crown):
    im=np.array(Image.open(D+src).convert('RGBA')); n=im.shape[0]//8; im=im[:,:COLS*n].copy()
    rgb=im[...,:3].astype(float); hi=rgb.max(-1); lo=rgb.min(-1); sat=(hi-lo)/np.maximum(hi,1); lum=rgb@np.array([.3,.59,.11])
    r,g,b=rgb[...,0],rgb[...,1],rgb[...,2]
    flesh=skin(r,g,b)&(im[...,3]>0)&(sat>.18)
    new=rgb.copy(); new[flesh]=ramp(lum[flesh],stops)
    rest=~flesh&(im[...,3]>0)&(lum>40); new[rest]=new[rest]*.62+np.array(fire[0])*.2 # everything it wears is scorched
    im[...,:3]=np.clip(new,0,255).astype(np.uint8)
    pad=np.zeros_like(im)
    for f in range(COLS):
        for d in range(8):
            c=im[d*n:(d+1)*n,f*n:(f+1)*n].copy(); a=c[...,3]>0
            if not a.any(): continue
            ys,xs=np.where(a); o=np.zeros((n,n,4),np.uint8)
            tops={}
            for x in range(xs.min(),xs.max()+1):
                col=np.where(a[:,x])[0]
                if len(col): tops[x]=col.min()
            mid=(xs.min()+xs.max())/2
            for x,top in tops.items(): # fire licking off every edge that faces up
                k=.5+.5*math.sin(x*1.7+f*2.1+d)+.6*math.sin(x*.6-f*1.3)
                h=int(max(0,(2+5*max(0,k))*n/120))
                for j in range(h):
                    y=top-1-j
                    if y<0: break
                    u=j/max(1,h); o[y,x]=(*fire[2 if u<.35 else 1 if u<.7 else 0],255)
            left=np.pad(a,1)[1:-1,:-2]; right=np.pad(a,1)[1:-1,2:]
            edge=~a&(left|right); yy,xx=np.where(edge)
            for y,x in zip(yy,xx):
                if (y*3+x*5+f*7)%11<5: o[y,x]=(*fire[1],255)
            head=[tops[x] for x in tops]; top=min(head); hx=int(np.mean([x for x in tops if tops[x]<=top+2]))
            c2=np.where(o[...,3:]>0,o,c); c2=np.where(a[...,None],c,c2)
            pad[d*n:(d+1)*n,f*n:(f+1)*n]=c2
    for e in eyes: 
        m=near(np.array(Image.open(D+src).convert('RGBA'))[:,:COLS*n],e,40); pad[m]=(*fire[2],255)
    # cracks of light through the hide
    yy,xx=np.mgrid[0:pad.shape[0],0:pad.shape[1]]; w=np.sin((xx%n)*.55+np.sin((yy%n)*.31)*2.4)+np.sin((yy%n)*.47+(xx%n)*.13)
    m=flesh&(np.abs(w)<.13)&(lum>60); pad[m]=(*fire[1],255)
    Image.fromarray(pad).save(D+out)
green=lambda r,g,b:(g>r*1.02)&(g>b*1.15)
tan=lambda r,g,b:(r>g*1.05)&(g>b*1.08)&(r<245)
rise('goblin_chieftain.png','deathless_chieftain.png',green,[(0,(16,14,30)),(70,(44,40,66)),(130,(98,96,124)),(200,(196,202,206)),(255,(246,255,240))],[(20,110,92),(60,224,150),(226,255,206)],[(255,210,61),(255,225,74)],None)
rise('sandgoblin_chieftain.png','sunken_king.png',tan,[(0,(12,8,26)),(70,(32,22,62)),(130,(64,44,116)),(200,(132,96,190)),(255,(226,206,255))],[(120,40,190),(196,90,255),(255,236,170)],[(255,210,61),(255,225,74)],None)
