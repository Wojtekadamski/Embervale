"""Pack original dark-fantasy HUD icons and map landmarks. See assets/world/README.md."""
from pathlib import Path
import sys
import prepare_pixel_art as packer
OUT=Path(__file__).resolve().parents[1]/"assets/world"
OUT.mkdir(parents=True,exist_ok=True)
packer.OUT=OUT
if __name__=="__main__":
    assert len(sys.argv)==3,"Supply landmark and icon source sheets"
    packer.pack(sys.argv[1],"landmarks.png",[73,78,56,55,50,59,61,40,52,36,54,49])
    packer.pack(sys.argv[2],"icons.png",[32]*12)
