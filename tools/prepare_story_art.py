"""Pack the generated transparent marsh sheet and create deterministic marsh terrain."""
from pathlib import Path
import random,sys
from PIL import Image,ImageDraw
import prepare_pixel_art as packer
OUT=Path(__file__).resolve().parents[1]/"assets/story"
OUT.mkdir(exist_ok=True,parents=True)
packer.OUT=OUT
packer.pack(sys.argv[1],"marsh.png",[50,55,61,72,65,68,34,65,55,63,38,70])
palette=[
["#354a42","#3d5045","#455c4e","#657260","#293b37"],
["#605e53","#6d6c5a","#7c7966","#928d73","#474d46"],
["#41494f","#4c5558","#596567","#71837d","#2b3940"],
["#263f43","#2e4b50","#365c60","#4c7573","#1e363d"]]
atlas=Image.new("RGBA",(240,120))
clip=Image.new("L",(60,30),0)
ImageDraw.Draw(clip).polygon([(29,0),(59,14),(30,29),(0,15)],fill=255)
for kind in range(4):
 for v in range(4):
  rng=random.Random(38491+kind*83+v*19)
  pal=palette[kind]
  tile=Image.new("RGBA",(60,30),pal[v%2])
  d=ImageDraw.Draw(tile)
  for _ in range(80):
   x,y=rng.randrange(60),rng.randrange(30)
   d.rectangle((x,y,x+rng.randrange(1,4),y+rng.randrange(1,3)),fill=rng.choices(pal,[5,6,3,1,1])[0])
  for _ in range(12):
   x,y=rng.randrange(60),rng.randrange(30)
   if kind==3:d.line((x,y,x+5,y),fill=pal[3])
   else:d.line((x,y,x+2,y-2),fill=pal[4])
  tile.putalpha(clip)
  atlas.alpha_composite(tile,(v*60,kind*30))
atlas.save(OUT/"terrain.png",optimize=True)
