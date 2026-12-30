# Under the hood

The whole cartridge, 32,768 bytes, is explained: 10,651 bytes of code and 22,117 of data. Of its 5,272 instructions, 2,291 are commented (43.5%).

## Rebuilding the ROM

You need the ROM, which is not distributed here, under the name `thexder.rom`.

    make verify    rebuilds the listing and compares it byte by byte
    make sanity    checks that no byte is left unexplained
    make web       this website

The dump is the one GoodMSX marks as good (sha1 a2109da08b1921c4b3b47c6847598d424581b508).

## One turn of the game

The loop is at `vuelta` (0x40B1). It waits four frames, so there are **15 turns a second**, and on each one:

1. it moves every object (`mueve_fichas`, 0x4889);
2. it copies the 21 rows of the playing area to the screen (`pinta_zona`, 0x41EF);
3. it checks whether anything hurts you (`mira_golpes`, 0x5603);
4. it checks whether you have reached the way out (`mira_final`, 0x5E2F);
5. it adds or takes energy (`cambia_energia`, 0x5968).

The music, the sprites and Thexder's figure go separately, in `interrupcion` (0x4339), sixty times a second.

## The objects

There are 56 records of 32 bytes from 0xE300: Thexder, 42 enemies, 5 explosions and 8 pieces of laser. The first byte gives the class, and that chooses the routine.

## How a level is stored

The map of a level is 480 x 44 = 21,120 cells. In the ROM it comes in three parts:

| | What it is |
|---|---|
| **pieces** | the distinct columns, of 44 cells at 2 bits each: 11 bytes |
| **columns** | which piece goes in each of the 480 |
| **enemies** | four lists: row, column, type, and hits together with the way of moving |

All three have their repeats compressed. The level that takes most, 9, is 1,701 bytes, and 10 is only 207. `monta_plano` (0x6A41) leaves it whole in RAM, at 0xCE58, in 5,280 bytes.

Each cell is 0 (empty), 1 (spikes), 2 or 3 (wall). **Enemies are marked on the map as if they were wall**, so none can get inside another without having to compare them.

## The robot's laser

`apunta` (0x6105) goes through the enemies from the last one it shot at and divides the distances to get the slope. With it, it places eight sprites in a row, and each looks at two points to see whether it has touched anything.

## The memory

| | |
|---|---|
| 0xC000 | Thexder's figures, already unpacked |
| 0xCE58 | the map of the level |
| 0xE300 | the 56 records |
| 0xEAD8 | the playing area, one byte per cell |
| 0xEEEB | the five voices of the sound |
| 0xEF70 | the level's list of enemies |
| 0xF280 | the variables |

## How it was checked

- The ten maps, the ten lists of enemies and the pictures of each type, taken from the ROM with a program of ours, are the same as those the game leaves in memory and on screen: **211,200 cells, 913 enemies, 0 differences**.
- The points, energy and maximum of the 46 types of enemy were measured one by one, destroying them in the running game.
- The way out was tried in all ten levels.

**What was not done:** playing each level from start to finish. Each situation is reached by setting the state in memory, so we cannot give a full route through any of them.
