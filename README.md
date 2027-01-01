# Warroid - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Warroid** (ASCII, 1985) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 10,371 bytes of code and 22,397 of named data; not one byte unassigned.
- **43.6 %** of the instructions commented, 486 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The four hidden scenes and the other tricks: [SECRETS](docs/SECRETS.md).
- The sixteen scenes and how clever the computer is in each: [THE SCENES](docs/THE-SCENES.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Warroid-disassembly/>
(in Spanish: <https://antxiko.github.io/Warroid-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `warroid.rom` (sha1 `de6db54c...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
