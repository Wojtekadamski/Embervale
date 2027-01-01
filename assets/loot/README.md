# Embervale — equipment and dungeon sprites

Two original built-in image-generated dark fantasy pixel-art atlases, specially generated for Embervale. No third-party game assets. They are packed with transparent hard-edged silhouettes, nearest-neighbour scaling and a bottom-center anchor.

- `items.png`: 4×4, 96×96 cells; 16 visible icons in order from `scripts/loot_data.gd`: six weapons, five armors and five amulets. Distinct rarity and effects in code.
- `dungeon_enemies.png`: 4×3, 96×96 cells. 12 original creatures: skeleton, cave spider, spectral monk, lich; frost bat, revenant, troll, dragon; lava elemental, obsidian knight, ash sorcerer, infernal gatekeeper.
- Optional original-sheet packaging script `tools/prepare_loot_art.py`. The shipped Godot project requires no Python or AI generator.

Generation brief: distinct isolated dark medieval inventory objects and dungeon monsters in equal transparent cells, retro crisp square-pixel silhouettes with readable highlights, charcoal iron, worn brass and cold/warm elemental contrast, no text, no gore, no scenery/background.
