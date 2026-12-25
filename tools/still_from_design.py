"""Step 43a: a creature's design still (Gemini, one big picture on white) shrunk to a figure of the board, to stand in the game until its
animation sheets are painted: the white flooded out, box-shrunk to HEIGHT pixels, its edge darkened as the other beasts' outline.

Usage: python tools/still_from_design.py PICTURE OUT.png HEIGHT [white]
white: a white animal (the white hound): what its outline shuts in is itself, never the ground, so it must have no closed gap to show.
Used: war_dog_design.jpeg 32, bull_mastiff_design.jpeg 33 (into art_source/pixellab/beasts/dog_*/east.png; then tools/import_beasts.gd)."""
import sys
from PIL import Image, ImageDraw
import numpy as np
GAP=150  # a pure white patch shut in by the figure (between two legs) is ground from this many pixels of the halved picture on; a smaller one is a glint
def cut(src,h,whole=False):
    im=Image.open(src).convert('RGB'); im=im.resize((im.width//2,im.height//2),Image.BOX)
    a=np.asarray(im).astype(int); white=(a.min(axis=2)>=(251 if whole else 226))  # (the rusalka's feet are 240: a white creature's ground is only what is purest)
    m=Image.fromarray((white*255).astype('uint8')).convert('L')
    p=Image.new('L',(m.width+2,m.height+2),255); p.paste(m,(1,1)); ImageDraw.floodfill(p,(0,0),128)
    # the holes between legs, under the chin and in the chain: any other big white patch
    q=np.asarray(p)[1:-1,1:-1].copy()
    clear=q==128
    pure=Image.fromarray(((a.min(axis=2)>=250)&~clear).astype('uint8')*255).copy(); left=np.asarray(pure).copy()
    for y,x in zip(*np.where(left==255)):
        if pure.getpixel((int(x),int(y)))!=255: continue
        before=np.asarray(pure).copy()==128; ImageDraw.floodfill(pure,(int(x),int(y)),128); part=(np.asarray(pure)==128)&~before
        if part.sum()>=GAP and not whole: clear=clear|part
    al=(~clear).astype(float)
    ys,xs=np.where(al>0); 
    # drop JPEG specks far from the figure: keep rows/cols with some mass
    r=np.where(al.sum(1)>6)[0]; c=np.where(al.sum(0)>6)[0]; y0,y1,x0,x1=r[0],r[-1]+1,c[0],c[-1]+1
    al=al[y0:y1,x0:x1]; rgb=a[y0:y1,x0:x1].astype(float)
    w=round((x1-x0)*h/(y1-y0))
    def sh(z): return np.asarray(Image.fromarray(z.astype('float32')).resize((w,h),Image.BOX))
    A=sh(al); C=np.stack([sh(rgb[...,i]*al)/np.maximum(A,1e-3) for i in range(3)],-1)
    on=A>=0.5
    # an unbroken dark outline, as the other beasts have: the figure's own edge pixels darkened
    pad=np.pad(on,1); edge=on&~(pad[:-2,1:-1]&pad[2:,1:-1]&pad[1:-1,:-2]&pad[1:-1,2:])
    C[edge]=C[edge]*0.38+np.array([20,12,10])*0.3
    # a little contrast lost by shrinking
    C[~edge]=(C[~edge]-128)*1.12+124
    out=np.dstack([np.clip(C,0,255),on*255]).astype('uint8'); return Image.fromarray(out)


cut(sys.argv[1], int(sys.argv[3]), 'white' in sys.argv[4:]).save(sys.argv[2])
