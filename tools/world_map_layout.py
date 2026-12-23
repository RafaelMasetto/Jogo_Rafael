"""The first try of the world map's new drawing (step 41a, docs/world_map_overhaul.md): cuts Gemini's sheets off their magenta, shrinks and snaps
the pieces, makes the grounds repeat without a seam (the cheapest cut through the overlap of opposite edges), and lays out a range, a wood, a swamp and hills
to look at: art_source/gemini/world_map/first_layout.png. A sketch for 41b, not the game's own drawing: the sizes, gaps and mixes in it are the ones that looked right.

    python tools/world_map_layout.py
"""
from PIL import Image,ImageFilter
import random,math,sys,warnings; warnings.simplefilter("ignore")
import numpy as np
SHEETS='art_source/gemini/world_map/'; P='art_source/gemini/map_pilot/'
PAL=[tuple(int(h[i:i+2],16) for i in(0,2,4)) for h in "1b1a1d 2a2a2e 3d3e42 55565a 72726f 8f8d86 aba79c c9c4b6 2c3326 3a4430 4b5638 5e6a44 737d52 8a9162 2f261f 45372b 5c4a37 765f45 917a58 a8946c 1f2a33 2b3a45 3a4d59 4f6470 6a7f88 b9c0c4 d6dadb 4a2320 6b2f27 8a4232 b8873e d4b46a".split()]
pal=np.array(PAL,float)
def snap(a):
    f=a.reshape(-1,3).astype(float); d=np.zeros((len(f),len(pal)))
    for k,c in enumerate(pal):
        m=(f[:,0]+c[0])/2; e=f-c; d[:,k]=(2+m/256)*e[:,0]**2+4*e[:,1]**2+(2+(255-m)/256)*e[:,2]**2
    return pal[d.argmin(1)].reshape(a.shape).astype(np.uint8)
def cut(f,cols,rows,wid):
    """pieces of a sheet; wid: art width of the widest, scale shared by the sheet, or a list a piece"""
    im=np.asarray(Image.open(f).convert('RGB')).astype(int); H,WW=im.shape[:2]; cw,ch=WW/cols,H/rows; out=[]
    for k in range(cols*rows):
        c=im[int(k//cols*ch):int((k//cols+1)*ch),int(k%cols*cw):int((k%cols+1)*cw)]
        mag=(c[:,:,0]>c[:,:,1]+70)&(c[:,:,2]>c[:,:,1]+70)
        ys,xs=np.where(~mag); x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
        w=wid[k] if isinstance(wid,list) else wid
        s=w/(x1-x0); h=max(1,round((y1-y0)*s))
        a=(~mag[y0:y1,x0:x1]).astype(float); rgb=c[y0:y1,x0:x1]*a[:,:,None]
        A=np.asarray(Image.fromarray((a*255).astype(np.uint8)).resize((w,h),Image.BOX)).astype(float)/255
        R=np.stack([np.asarray(Image.fromarray(rgb[:,:,i].astype(np.float32),'F').resize((w,h),Image.BOX)) for i in range(3)],2)/np.maximum(A,.01)[:,:,None]
        o=np.dstack([snap(np.clip(R,0,255)),((A>.5)*255).astype(np.uint8)]); out.append(Image.fromarray(o.astype(np.uint8),'RGBA'))
    return out
def seam(cost):
    """the cheapest path down a strip (min-error cut)"""
    h,w=cost.shape; c=cost.copy()
    for y in range(1,h):
        l=np.r_[np.inf,c[y-1,:-1]]; r=np.r_[c[y-1,1:],np.inf]; c[y]+=np.minimum(np.minimum(l,r),c[y-1])
    p=[int(c[-1].argmin())]
    for y in range(h-2,-1,-1):
        x=p[-1]; lo=max(0,x-1); p.append(lo+int(c[y,lo:x+2].argmin()))
    return p[::-1]
def wrap(a,n,m):
    """a (n+m wide) made n wide so that its right edge runs on into its left: along the cheapest cut in the overlap"""
    o=a[:,:n].copy(); L=a[:,:m]; R=a[:,n:n+m]
    p=seam(((L-R)**2).sum(2))
    for y,x in enumerate(p): o[y,:x]=R[y,:x]
    return o
def ground(f,n=128,light=1.0):
    m=n//4
    a=np.asarray(Image.open(f).convert('RGB').resize((n+m,n+m),Image.BOX)).astype(float)
    a=snap(np.clip(a*light,0,255)).astype(float)
    a=wrap(a,n,m); a=wrap(a.transpose(1,0,2),n,m).transpose(1,0,2)
    return Image.fromarray(a.astype(np.uint8))

d=dict(big=cut(SHEETS+'mountains_a.jpeg',3,2,96),mid=cut(SHEETS+'mountains_b.jpeg',4,3,[52,56,50,46,60,54,38,50,48,52,56,46]),
  crag=cut(SHEETS+'mountains_c.jpeg',4,4,[26,20,28,32,26,22,30,28,30,20,24,32,22,28,28,28]),
  fir=cut(SHEETS+'trees_a.jpeg',4,4,[12,13,17,14,20,22,10,20,26,18,13,24,8,9,20,20]),
  leaf=cut(SHEETS+'trees_b.jpeg',4,4,[20,14,9,20,13,14,24,10,15,18,12,20,9,7,24,22]),
  hill=cut(SHEETS+'hills_a.jpeg',4,3,[48,52,32,42,40,40,48,42,44,40,40,36]),
  open=cut(SHEETS+'open_land_a.jpeg',4,4,[18,8,22,22,16,20,16,8,22,18,18,22,12,18,20,18]),
  swamp=cut(SHEETS+'swamp_a.jpeg',4,4,[16,20,10,22,20,24,24,20,12,24,20,22,8,18,24,22]))
g=dict(rock=ground(SHEETS+'ground_rock.jpeg'),wood=ground(SHEETS+'ground_wood.jpeg',128,1.15),bog=ground(SHEETS+'ground_bog_b.jpeg',256),moor=ground(P+'ground_moor.jpeg',256),road=ground(P+'ground_road.jpeg'))
W,H,T=40,24,32
def noise(seed,f):
    r=np.random.RandomState(seed); n=r.rand(int(H*f)+3,int(W*f)+3); im=Image.fromarray((n*255).astype(np.uint8)).resize((W*T,H*T),Image.BICUBIC); return np.asarray(im).astype(float)/255
def field(fn): # soft terrain fields at pixel size
    y,x=np.mgrid[0:H*T,0:W*T]/T; return fn(x,y)
wob=noise(3,.35)*1.6-.8+(noise(4,1.1)-.5)*.9+(noise(5,4)-.5)*.35
mount=field(lambda x,y:3.6-np.hypot((x-9.5)*.42+(y-7)*.35,(y-7)*.95-(x-9.5)*.18))+wob
wood=field(lambda x,y:4.2-np.hypot((x-28)*.62,(y-7.5)*.8))+noise(8,.35)*1.6-.8+(noise(9,1.1)-.5)*.9+(noise(5,4)-.5)*.35
bog=field(lambda x,y:3.0-np.hypot((x-12)*.42,(y-19.3)*.95))+wob
hills=field(lambda x,y:2.6-np.hypot((x-29)*.4,(y-18.5)*.8))+wob
def tile(k): 
    a=np.asarray(g[k]); n=a.shape[0]; return np.tile(a,(H*T//n+1,W*T//n+1,1))[:H*T,:W*T]
im=tile('moor').copy()
for f,k in((mount,'rock'),(wood,'wood'),(bog,'bog')):
    m=f>0; im[m]=tile(k)[m]
im=Image.fromarray(im).convert('RGBA')
rng=random.Random(11); items=[]
at=lambda f,x,y:f[min(H*T-1,max(0,int(y))),min(W*T-1,max(0,int(x)))]
def flip(p): return p.transpose(0) if rng.random()<.5 else p
def put(p,x,y): items.append((y,x,p))
# mountains, the largest first, by how deep in the range
occ=[]
def scatter(f,lst,lo,hi,n,gap,squash=.55):
    for _ in range(n):
        x,y=rng.random()*W*T,rng.random()*H*T
        v=at(f,x,y)
        if not lo<v<hi: continue
        i=rng.randrange(len(lst)); p=lst[i]; r=p.width*gap
        if any(abs(x-a)<(r+b)/2 and abs(y-c)<(r+b)/2*squash for a,c,b in occ): continue
        occ.append((x,y,r)); put(flip(p),x,y)
scatter(mount,d['big'],1.5,9,900,.72); scatter(mount,d['mid'],.7,9,2500,.62); scatter(mount,[p for i,p in enumerate(d['crag']) if i not in(1,9,14)],.0,9,5000,.6); 
occ=[]
fir=[(0,3),(1,3),(2,1),(4,7),(5,6),(6,1),(7,1),(8,6),(9,1),(10,1),(11,6),(12,2),(13,2),(14,1),(15,1)]
mix=[d['fir'][i] for i,n in fir for _ in range(n)]
leaf=[d['leaf'][i] for i in(0,0,1,2,4,6,6,6,6,8,9,12,14,14,14,14,15,3)]
for _ in range(26000):
    x,y=rng.random()*W*T,rng.random()*H*T; v=at(wood,x,y)
    if v<-.03: continue
    p=rng.choice(leaf if x/T-28+wob[int(y),int(x)]*2>1.5 and rng.random()<.85 else mix)
    if v<.5 and p.width>18: continue
    r=p.width*(.40 if v>.35 else .5)
    if any(abs(x-a)<(r+b)/2 and abs(y-c)<(r+b)/2*.5 for a,c,b in occ): continue
    occ.append((x,y,r)); put(flip(p),x,y)
occ=[]; scatter(hills,[d['hill'][i] for i in(0,0,1,1,2,3,4,5,6,7,8,8,9,10,11)],.25,9,5000,.42,.5); scatter(hills,[d['hill'][i] for i in(2,6,0)],-.15,.5,1500,.5,.5)
occ=[]; scatter(bog,[d['swamp'][i] for i in(0,1,2,3,4,5,5,5,6,8,13,14,0,1,9,10,12)],.1,9,1500,.95,.7)
free=-np.maximum.reduce([mount,wood,bog,hills]); occ=[]
scatter(free,[d['open'][i] for i in(0,1,2,3,3,4,5,6,7,8,9,9,8,10,11,12,13,14,15)]+[d['fir'][0],d['fir'][12],d['leaf'][0],d['leaf'][12]],.6,99,70,3.6,.9)
for y,x,p in sorted(items,key=lambda t:t[0]): im.alpha_composite(p,(max(0,int(x-p.width/2)),max(0,int(y-p.height)))) if x-p.width/2<W*T-1 and y>0 else None
im.convert('RGB').save(SHEETS+'first_layout.png'); print(len(items),'pieces',im.size)
