"""Pack original dark-fantasy sheets and render low-res ambience textures.

Usage: python tools/prepare_dark_art.py HEROES.png OBJECTS.png
Requires Pillow, numpy, scipy; committed output does not require these tools.
"""
import math
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw
import prepare_pixel_art as packer

OUT=Path(__file__).resolve().parents[1]/"assets/dark"
OUT.mkdir(parents=True,exist_ok=True)
packer.OUT=OUT
PALETTE=[
  [["#34423a","#39473c","#43533f","#68745a","#25372f"],["#55534a","#5b584e","#6e6555","#8b7b62","#423f39"],["#343d42","#3c454a","#4a5354","#67706c","#283037"],["#20303b","#243540","#304550","#49606a","#172630"]],
  [["#546775","#5c6e7c","#6b808d","#93a4ad","#445768"],["#616770","#676d75","#7e8992","#99a7ae","#4c5560"],["#3b4e60","#43576b","#566b7a","#86a3b4","#304353"],["#2e485c","#314d62","#3e5b72","#6689a0","#24394e"]],
  [["#46363a","#4b3b40","#5a4545","#836353","#342b32"],["#625044","#69564b","#7c6452","#98755b","#4c3b39"],["#37323f","#3e3543","#504452","#73565b","#282633"],["#562b33","#603137","#7f3b35","#c87846","#3c252c"]]
]
def terrain():
    atlas=Image.new("RGBA",(60*4,30*12))
    clip=Image.new("L",(60,30),0)
    ImageDraw.Draw(clip).polygon([(29,0),(59,14),(30,29),(0,15)],fill=255)
    for biome in range(3):
      for kind in range(4):
        for v in range(4):
          rng=random.Random(3017+biome*193+kind*83+v*19)
          pal=PALETTE[biome][kind]
          t=Image.new("RGBA",(60,30),pal[(v%2)])
          d=ImageDraw.Draw(t)
          for _ in range(45 if kind==0 else 28):
            x,y=rng.randrange(60),rng.randrange(30)
            c=rng.choices(pal,[5,6,3,.6,1])[0]
            w=rng.choice([1,1,2,2,3])
            d.rectangle((x,y,x+w-1,y+rng.choice([0,0,1])),fill=c)
          for _ in range(6):
            x,y=rng.randrange(60),rng.randrange(30)
            if kind==0 and biome==0:
              d.line((x,y,x-1,y-2),fill=pal[4])
              d.point((x+1,y-2),fill=pal[3])
            elif kind in (0,2) and biome==1:
              d.line((x,y,x+2,y),fill=pal[3])
            elif kind==3:
              d.line((x,y,x+rng.randrange(3,8),y),fill=pal[2])
              if biome==2 and rng.random()<.3:d.point((x+2,y+1),fill=pal[3])
            elif biome==2:
              d.line((x,y,x+2,y+1,x+5,y-1),fill=pal[4])
              if rng.random()<.25:d.point((x+2,y),fill="#b66c43")
            else:
              d.rectangle((x,y,x+1,y+1),fill=pal[4])
          t.putalpha(clip)
          atlas.alpha_composite(t,(v*60,(biome*4+kind)*30))
    atlas.save(OUT/"terrain.png",optimize=True)

def readable_atlas(name,gamma):
    im=Image.open(OUT/name).convert("RGBA")
    a=im.getchannel("A")
    lut=[round(255*(v/255)**gamma) for v in range(256)]
    rgb=im.convert("RGB").point(lut*3).convert("RGBA")
    rgb.putalpha(a)
    rgb.save(OUT/name,optimize=True)

def effects():
    # Pixel-resolution radial light falloff, translucent atmosphere, vignette.
    light=Image.new("RGBA",(48,48))
    for y in range(48):
      for x in range(48):
        r=math.hypot((x-23.5)/23.5,(y-23.5)/23.5)
        a=max(0,1-r)**1.55
        light.putpixel((x,y),(255,255,255,round(a*15)*17))
    light.save(OUT/"light.png",optimize=True)
    mist=Image.new("RGBA",(96,24))
    for y in range(24):
      for x in range(96):
        rx=(x-47.5)/47.5
        ry=(y-11.5+math.sin(x*.17)*2.1)/11.5
        silhouette=max(0,1-rx*rx-ry*ry)**1.8
        a=round(silhouette*5)*12
        mist.putpixel((x,y),(181,197,209,a))
    mist.save(OUT/"mist.png",optimize=True)
    vignette=Image.new("RGBA",(80,50))
    for y in range(50):
      for x in range(80):
        r=math.hypot((x-39.5)/39.5,(y-24.5)/24.5)
        a=min(95,round(max(0,(r-.48))*110/8)*8)
        vignette.putpixel((x,y),(8,12,22,a))
    vignette.save(OUT/"vignette.png",optimize=True)
    a=Image.open(OUT/"objects.png")
    sprite=a.crop((0,0,96,96)); sprite=sprite.crop(sprite.getbbox())
    icon=Image.new("RGBA",(96,96),"#171922");d=ImageDraw.Draw(icon)
    d.rounded_rectangle((4,4,91,91),radius=8,fill="#30292c",outline="#b79564",width=2)
    d.rectangle((10,76,85,83),fill="#1b1b25")
    sprite.thumbnail((74,72),Image.Resampling.NEAREST)
    icon.alpha_composite(sprite,((96-sprite.width)//2,80-sprite.height))
    icon.resize((192,192),Image.Resampling.NEAREST).save(OUT/"icon.png")

if __name__=="__main__":
    assert len(sys.argv)==3,"Supply two original dark-fantasy sprite sheets"
    packer.pack(sys.argv[1],"heroes.png",[56]*12)
    packer.pack(sys.argv[2],"objects.png",[80,60,58,60,66,50,59,59,54,32,36,28])
    readable_atlas("heroes.png",.84)
    readable_atlas("objects.png",.90)
    terrain()
    effects()
