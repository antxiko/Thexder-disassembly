# Secrets and bugs

Everything on this page was read in the listing and checked on the emulator, unless it says otherwise.

## The cheat: W, A, O and SELECT

![the cheat](imagenes/truco.gif)

*With almost no energy left and a maximum of 300, set in memory.*

1. Press **STOP** to pause the game.
2. Hold down **W, A, O and SELECT** together.
3. Press STOP again.

Your energy fills **up to your maximum**. It works **once per game**, and it has a price: that game no longer counts for the high score, and there are no congratulations after the ten levels. `clave_wao` (0x6702) checks it.

WAO is who signs the greeting hidden in the ROM.

## The trap for copies

The game keeps a list of 56 objects and, on every turn, jumps to the routine of each one. **Just before jumping it writes a zero over the first instruction of that very routine** (0x48AF).

In a cartridge nothing happens: ROM cannot be written. But whoever copied the game to tape or disk had to load it into RAM, and there the zero does get written. We tried it: run from RAM, the program crashes as the game starts.

We do not know whether it was put there on purpose, but it has no other use.

Changing **a single byte** disarms the trap. That is exactly what every copy we have looked at does: [here they are](OTHER-EDITIONS.html).

## What the walls hide

There are enemies [disguised as wall](THE-ENEMIES.html) that give 15 energy and raise the maximum, and pieces of wall that break. In [the maps](THE-LEVELS.html) they have a frame. You do not need to know where they are: the robot's laser aims at them by itself, so **if it shoots at a wall, there is something there**.

## Not using the shield pays

Finish a level without raising it: 100,000 points, 100 energy and 30 more maximum. If you use it, just 10 more maximum. The game never explains this on any screen.

## The blind spot

While jumping or falling, the robot cannot shoot an enemy **right below it**. If the line is steeper than two to one, `apunta_demasiado` (0x61D0) leaves that turn without a shot. With the enemy eight rows lower, it only hits if it is at least four columns towards the side it is facing. Upwards there is no such limit.

## From level 100 on

The game never ends, and the level number has only two digits. Level 101 would show as **:1**, because the colon comes after the 9 in the character set. We saw it by setting the number in memory.

## Leftovers

- Those that take a hundred hits take **112** from the second time round: every enemy is given 15 plus the final hit, but instead of replacing the 99 they already had, the game merges the bits of both numbers, which makes 111.
- `manda_otra_cosa` (0x4BBC) and `lee_vram` (0x4662) are bits of program nobody reaches. We know from the listing, where no jump goes to them.
- At 0x43EF and 0x4C35 there is a jump that changes nothing: the first goes to the next instruction and the second is never taken.
- At 0x6855 there is a second copy of the video registers that nobody uses.
