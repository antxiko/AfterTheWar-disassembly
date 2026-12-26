# After the War - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **After the War** (Dinamic, 1989) for the MSX, a two-sided tape, with a different game on each.

- **100 %** of the binary explained: 16,401 bytes of code and 71,234 of named data; not one byte unassigned.
- **45.2 %** of the instructions commented, 1,019 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- Both parts, with their maps, their enemies and played in full: [PART ONE](docs/PART-ONE.md) and [PART TWO](docs/PART-TWO.md).
- The loader that wipes itself out, the points without firing and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the tape or running it on our own emulator.

The site: <https://antxiko.github.io/AfterTheWar-disassembly/>
(in Spanish: <https://antxiko.github.io/AfterTheWar-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `afterwar_a.tsx` (sha1 `82ba0195...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
