# Other editions

We compared every *Thexder* dump we have with the ROM of this disassembly. Addresses are those of the cartridge, and dates are the ones in the names of the dumps.

**Every copy changes byte 0x48AF.** It is [the zero that breaks copies](SECRETS-AND-BUGS.html): the original cartridge has a 36 there.

## The other ROMs

| | How it differs |
|---|---|
| Three more dumps of the cartridge, and one on disk | 0x48AF is 00, or 18 in one of them: they are ready to be loaded into RAM |
| One of those three | also has **a cheat somebody put in**: it changes byte 0x410B, so that any pause fills your energy, without pressing W, A, O and SELECT. We tried it. It also has eight bytes of the enemy pictures set to zero |

## The European tapes

| | |
|---|---|
| Philips, *Chexder*, 1987 | three dumps: one tape on its own and two compilations |
| System 4, *Thexder*, 1986 | |

Inside they are the same game. They change the trap's byte and remove the order that puts the cartridge in the upper half of memory (0x4335), because on a tape there is no cartridge. Wao's greeting is still there.

The logo is the same, THEXDER in heavily drawn letters. *Our guess:* the name *Chexder* may come from reading that T as a C.

## The Italian magazines

Several magazines with a tape sold it under another name: **Xyder**, **Derex**, **Laserman**, **Reactor**, **Fortress**, **Lazer** and **Xerider**. They all remove the trap, and almost all wipe Wao's greeting and change the texts. Xyder leaves it in.

## Translations and improvements

There is a translation into Spanish and another into Italian, and two versions by fans that add sound from another chip. We have not taken them apart; we only looked at which bytes change.
