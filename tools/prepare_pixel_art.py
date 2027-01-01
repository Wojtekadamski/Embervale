"""Pack the three original generated sprite sheets and build seamless pixel terrain.

Usage: python tools/prepare_pixel_art.py HEROES.png ENEMIES.png OBJECTS.png
Requires Pillow, numpy, scipy. Result atlases are committed, so Godot needs none.
Sprite order is row-major, as documented in assets/pixel/README.md.
"""
import sys
import random
from pathlib import Path
import numpy as np
from scipy import ndimage
from PIL import Image, ImageDraw

OUT=Path(__file__).resolve().parents[1]/"assets/pixel"
OUT.mkdir(parents=True,exist_ok=True)
CELL=96

def pack(source, target, heights):
    image=Image.open(source).convert("RGBA")
    arr=np.array(image)
    labels,_=ndimage.label(arr[:,:,3]>128)
    sizes=np.bincount(labels.ravel())
    bounds=ndimage.find_objects(labels)
    big=sorted((int(i) for i in np.argsort(sizes[1:])[-12:]+1),key=lambda j:(sum((bounds[j-1][0].start,bounds[j-1][0].stop))/2))
    assert len(big)==12 and min(sizes[i] for i in big)>12000, "Unexpected atlas contents"
    ordered=[]
    for row in range(3):
        ordered.extend(sorted(big[row*4:(row+1)*4],key=lambda j:bounds[j-1][1].start+bounds[j-1][1].stop))
    atlas=Image.new("RGBA",(CELL*4,CELL*3))
    for k,j in enumerate(ordered):
        yy,xx=bounds[j-1]
        cut=arr[yy,xx].copy()
        mask=labels[yy,xx]==j
        cut[:,:,3]=np.where(mask,cut[:,:,3],0)
        im=Image.fromarray(cut,"RGBA")
        scale=min(heights[k]/im.height,90/im.width)
        # Resample the original pixels to native asset resolution. Use crisp
        # nearest-neighbour scaling and binary silhouette with preserved alpha.
        small=im.resize((max(1,round(im.width*scale)),max(1,round(im.height*scale))),Image.Resampling.BOX)
        alpha=small.getchannel("A")
        # Remove barely visible fringe; preserve full transparency outside the actual sprite.
        mask=alpha.point(lambda x:255 if x>=128 else 0)
        colors=small.convert("RGB").quantize(colors=80,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert("RGBA")
        colors.putalpha(mask)
        colors=colors.crop(colors.getbbox())
        atlas.alpha_composite(colors,(k%4*CELL+(CELL-colors.width)//2,k//4*CELL+CELL-colors.height))
    atlas.save(OUT/target,optimize=True)

def terrain():
    # 3 biomes, 4 terrain kinds, 4 variations of each 60x30 diamond.
    # All tiles share the exact same footprint to avoid seams.
    palette=[
      [["#456c43","#557a42","#638549","#6d9454","#31523b"],["#aa9263","#b59d70","#c2ac82","#d1b892","#92764e"],["#596b65","#67766e","#758075","#859187","#455850"],["#30717a","#3a8290","#4d939f","#73adb4","#285b68"]],
      [["#819fa5","#95b0b0","#a8c1be","#c7d9d4","#688c93"],["#9a9f91","#b1b5a8","#c4c9c1","#dce0d4","#818a82"],["#657d8a","#7f98a2","#a0bbc2","#c9dfe0","#4f6773"],["#78a9c1","#91bacb","#abccda","#d1e6e9","#5d8ca6"]],
      [["#76564e","#875f50","#986b54","#b17c5c","#59454a"],["#987a5c","#b28d6a","#c19f7c","#d3ae85","#815e52"],["#61525a","#766068","#8c7171","#aa8880","#4b414d"],["#a64c38","#c6603e","#ec894b","#f7c171","#783c36"]]
    ]
    atlas=Image.new("RGBA",(60*4,30*12))
    clip=Image.new("L",(60,30),0)
    ImageDraw.Draw(clip).polygon([(29,0),(59,14),(30,29),(0,15)],fill=255)
    for biome in range(3):
      for kind in range(4):
        for v in range(4):
          rng=random.Random(3017+biome*193+kind*83+v*19)
          pal=palette[biome][kind]
          # base and clusters; intentionally restrained contrast for legible gameplay
          t=Image.new("RGBA",(60,30),pal[(v%2)])
          d=ImageDraw.Draw(t)
          for _ in range(82 if kind==0 else 48):
            x,y=rng.randrange(60),rng.randrange(30)
            c=rng.choices(pal,[5,6,3,1,1])[0]
            w=rng.choice([1,1,2,2,3])
            d.rectangle((x,y,x+w-1,y+rng.choice([0,0,1])),fill=c)
          for _ in range(10):
            x,y=rng.randrange(60),rng.randrange(30)
            if kind==0 and biome==0:
              d.line((x,y,x-1,y-2),fill=pal[4])
              d.point((x+1,y-2),fill=pal[3])
              if rng.random()<.3:d.point((x,y-3),fill="#d6b975")
            elif kind in (0,2) and biome==1:
              d.line((x,y,x+2,y),fill=pal[3])
              d.point((x+3,y+1),fill=pal[2])
            elif kind==3:
              d.line((x,y,x+5,y),fill=pal[3])
              if biome==2:d.line((x+1,y+1,x+4,y+1),fill=pal[2])
            elif biome==2:
              d.line((x,y,x+2,y+1,x+5,y-1),fill=pal[4])
              if rng.random()<.4:d.point((x+2,y),fill="#eab06b")
            else:
              d.rectangle((x,y,x+1,y+1),fill=pal[4])
              d.point((x,y),fill=pal[2])
          t.putalpha(clip)
          atlas.alpha_composite(t,(v*60,(biome*4+kind)*30))
    atlas.save(OUT/"terrain.png",optimize=True)

if __name__=="__main__":
    assert len(sys.argv)==4,"Supply three original generated PNG sheets"
    pack(sys.argv[1],"heroes.png",[48]*12)
    pack(sys.argv[2],"enemies.png",[40,48,53,64,43,54,54,64,45,56,52,68])
    pack(sys.argv[3],"objects.png",[78,58,58,58,66,50,53,53,51,30,36,26])
    terrain()
