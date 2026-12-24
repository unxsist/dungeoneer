# Dungeoneer

![A dungeon room with torches, imps and a seam of gold](docs/dungeon.png)

A small prototype from May and June 2023 of a dungeon builder seen from above, inspired by Dungeon Keeper. You
don't dig yourself: you mark the rock, and imps come to dig it out, claim the floor and carry the gold home.

The part that got the most care is how the imps share the work without all running to the same tile.

## How it grew

- **15 May 2023**: imps that dig. One script hands out the work, so each marked tile gets one imp. Then claiming
  the floor they dug free.
- **16 and 17 May**: particles while claiming, livelier imps, and marking a whole block of rock by dragging.
- **22 to 24 May**: real tiles in place of coloured squares, walls that cast shadow, and torches that hang
  themselves on new walls and flicker.
- **31 May and 1 June**: gold. Imps carry it to the treasury, where the heap grows; point at it to see how much
  there is.
- **6 and 7 June**: picking imps up with the hand and dropping them somewhere else.

## What works, and what doesn't

Works: digging, claiming, torches, gold, picking up and dropping imps.

Not there: rooms to build, other creatures, enemies, a goal, saving, sound. Work stopped in June 2023.

## Running it

Open the folder in [Godot](https://godotengine.org) 4 and press play. It was made in 4.0 and still starts in
4.7; there the editor reports errors from the bundled beehave plugin, which the game itself survives.

Move the camera with WASD or the arrow keys. Click rock to mark it, or drag to mark a block. The imp button picks
an imp up; the right mouse button drops it.

## Credits

- Tiles: [DungeonTileset II](https://0x72.itch.io/dungeontileset-ii) by 0x72 (CC0)
- Particles: [Particle Pack](https://kenney.nl/assets/particle-pack) by Kenney (CC0)
- Gold: "Gold Treasure Icons" by Clint Bellanger ([CC-BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/))
- Plugins: [beehave](https://github.com/bitbrain/beehave) (MIT) and Tile Set Polygon Snapper by nklbdev (MIT)

The sounds and one set of interface pictures belong to others and may not be passed on, so they were left out.

No licence chosen yet for the game itself: all rights reserved.

The history was tidied before publishing: times, sounds and pictures by others were left out.
