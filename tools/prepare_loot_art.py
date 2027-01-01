"""Pack original dungeon monsters and 16 equipment icons from their transparent source sheets."""
import sys
from pathlib import Path
import numpy as np
from scipy import ndimage
from PIL import Image
import prepare_pixel_art as packer
OUT=Path(__file__).resolve().parents[1]/"assets/loot"
OUT.mkdir(parents=True,exist_ok=True)
packer.OUT=OUT
def pack_items(path):
    im=Image.open(path).convert("RGBA")
    arr=np.array(im)
    labs,_=ndimage.label(arr[:,:,3]>128); sizes=np.bincount(labs.ravel()); bounds=ndimage.find_objects(labs)
    ids=sorted((int(i) for i in np.argsort(sizes[1:])[-16:]+1),key=lambda j:bounds[j-1][0].start+bounds[j-1][0].stop)
    assert len(ids)==16 and min(sizes[i] for i in ids)>6000
    ordered=[]
    for row in range(4):ordered.extend(sorted(ids[row*4:row*4+4],key=lambda j:bounds[j-1][1].start+bounds[j-1][1].stop))
    atlas=Image.new("RGBA",(384,384))
    for k,j in enumerate(ordered):
        yy,xx=bounds[j-1]; cut=arr[yy,xx].copy(); cut[:,:,3]=np.where(labs[yy,xx]==j,cut[:,:,3],0)
        sprite=Image.fromarray(cut,"RGBA");sprite.thumbnail((44,44),Image.Resampling.BOX)
        a=sprite.getchannel("A").point(lambda x:255 if x>=128 else 0)
        sprite=sprite.convert("RGB").quantize(colors=80,dither=Image.Dither.NONE).convert("RGBA");sprite.putalpha(a)
        sprite=sprite.crop(sprite.getbbox())
        atlas.alpha_composite(sprite,(k%4*96+(96-sprite.width)//2,k//4*96+96-sprite.height))
    atlas.save(OUT/"items.png",optimize=True)
if __name__=="__main__":
    assert len(sys.argv)==3,"items.png source, dungeon monsters source"
    pack_items(sys.argv[1])
    packer.pack(sys.argv[2],"dungeon_enemies.png",[55,43,60,70,42,58,65,68,55,61,64,74])
