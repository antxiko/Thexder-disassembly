# Thexder - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Thexder** (Game Arts, 1986) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 10,651 bytes of code and 22,117 of named data; not one byte unassigned.
- **43.5 %** of the instructions commented, 671 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The ten whole levels as maps, with their 913 enemies: [THE LEVELS](docs/THE-LEVELS.md).
- Every enemy, animated, with the hits it takes and what it gives: [THE ENEMIES](docs/THE-ENEMIES.md).
- The W, A, O and SELECT cheat, and the zero that breaks copies: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Thexder-disassembly/>
(in Spanish: <https://antxiko.github.io/Thexder-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `thexder.rom` (sha1 `a2109da0...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
