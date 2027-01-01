# Embervale original pixel-art atlas pack

All sprite art is newly generated specifically for the fictional Embervale world using the built-in image generation tool. No sprites, textures, models, or game screenshots from Top Heroes or other games were used. The production assets are deliberately reduced to native pixel-art resolution with hard transparent silhouettes and packed into 96×96 cells, bottom-center anchors. Godot uses nearest-neighbour filtering. Terrain is a deterministic original procedural pixel atlas, in matching palette.

## Atlas mapping

- heroes.png: 4×3, Alden, Liora, Mira, Vey / Bram, Sera, Nym, Rook / Iona, Fenn, Elara, Orin.
- enemies.png: 4×3, forest wolf, bandit, stone golem, void guardian / ice lynx, crystal guardian, winter witch, winter king / ash hound, echo knight, shade, lord of ash.
- objects.png: 4×3, castle, sawmill, mine, smithy / tavern, tent, green pine, snow pine / burnt tree, rock, ice crystal, gold chest.
- terrain.png: 4×12 grid of 60×30 isometric tile cells: four variants of grass/path/rock/water-or-lava per biome (green, snowy, ash).
- icon.png: app icon composed from Embervale's own castle sprite, nearest-neighbour scaled.

## Asset authoring brief

Each generated sheet used exactly 4 columns and 3 rows, generous transparent padding, full isolated standalone sprite in each cell, no text/labels/branding, crisp limited-palette medieval fantasy pixel art, isometric three-quarter view, dark aubergine outlines, warm light from upper left.
Characters: ten class-specific hero silhouettes, village elder, silver-blue captain, with distinct class weapons and clothes. Enemies: twelve different creatures and bosses with appropriate elemental themes. Environment: five distinctive medieval buildings, expedition tent, three regional trees, stone ore, ice crystals, treasure chest.

The committed atlases are all game-ready. Optional source-atlas packaging and terrain generation script: `tools/prepare_pixel_art.py`. It expects the three original transparent image-generation sheets, not included in the repository to keep download size low; no generator dependencies are required to play or build.
