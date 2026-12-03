# Freaky Fliers

One PC build for a Freaky Flyers port. This repository does **not** contain the
retail game, a decompilation of it, or disc images.

Freaky Flyers (Midway, 2003) shipped as three different programs:

| Disc | CPU | Tool you named | What that tool actually emits |
| --- | --- | --- | --- |
| Xbox | x86 + NV2A | [xboxrecomp](https://github.com/sp00nznet/xboxrecomp) | Mechanical C from `default.xbe`. Still needs the original assets beside the exe. |
| PlayStation 2 | R5900 + VU | [ps2recomp](https://github.com/ran-j/ps2recomp) | C++ from an ELF **after** a hand-written TOML (Ghidra). It does not read an ISO. |
| GameCube | PowerPC Gekko | [dtk-template](https://github.com/encounter/dtk-template) | A matching-decomp **project skeleton**. It does not decompile a disc. |

Those outputs cannot be linked together. x86, MIPS, and PowerPC are not one
binary. The PC build tracks the Xbox lift, because that is the only one of the
three that is already the same instruction family as a PC and can be generated
without a multi-year matching decomp. PS2 and GameCube stay reference dumps on
your machine so behavior can be compared. They are not compiled in.

## What is not in git

`dumps/`, executables (`.xbe`, `.elf`, `.dol`), disc images (`.iso`, `.xiso`,
`.rvz`, `.rbz`, `.xindu`), and `src/recomp/gen/` are gitignored. xboxrecomp's
own template treats generated C as a build artifact of a game you own, not as
something to publish. This repo is public. Do not commit any of that.

`.xindu` is not a format xboxrecomp, ps2recomp, or dtk-template read. `.rbz` is
not a GameCube container those tools read either; Dolphin's container is
`.rvz`. `tools/identify_image.py` prints the header class of whatever you
actually have.

## Layout

```
include/ff/platform.h   host seam
src/main.c              process entry
src/platform.c          host boot; does not link retail code
src/recomp/gen/         gitignored xboxrecomp output
dumps/xbox|ps2|gc/      gitignored discs and extracted files
tools/identify_image.py header classifier
tools/run_xbox.sh       local xboxrecomp steps
tools/run_ps2.sh        local ps2recomp steps
tools/run_gc.sh         local dtk-template steps
```

## Build the host (no game required)

```bash
cmake -S . -B build
cmake --build build
./build/freaky_fliers
```

Expected run with no local lift: it prints that, and exits 0.

This binary is the one shared build in the repo. It does not swallow generated
C. xboxrecomp's output calls that project's runtime (`templates/new-game`),
so the lifted exe is built there, on your machine, after `tools/run_xbox.sh`.

## Local Xbox lift

Clone the toolkit **next to** this repo (not inside it):

```bash
git clone https://github.com/sp00nznet/xboxrecomp.git ../xboxrecomp
```

Put the disc you own at `dumps/xbox/game.iso` or an extracted `dumps/xbox/default.xbe`,
then:

```bash
sh tools/run_xbox.sh
```

The script shells out to xboxrecomp's documented Python pipeline
(`tools.xiso`, `tools.xbe_parser`, `tools.disasm`, `tools.func_id`,
`tools.abi_analysis`, `tools.recomp`) and writes C under `src/recomp/gen/`.
A retail lift is not readable game source. It is a translation of that binary,
and the game will not match or even boot until Xbox kernel, NV2A, and audio
shims from that toolkit are wired per its Getting Started guide.

## Local PS2 and GameCube reference

```bash
git clone --recurse-submodules https://github.com/ran-j/ps2recomp.git ../ps2recomp
git clone https://github.com/encounter/dtk-template.git ../dtk-template
sh tools/run_ps2.sh
sh tools/run_gc.sh
```

`run_ps2.sh` only identifies a local ISO and stops until an ELF is already in
`dumps/ps2/`. ps2recomp will not produce a faithful port from a stripped retail
ELF until you build `config.toml` in Ghidra. `run_gc.sh` only copies an
extracted `main.dol` into a local dtk directory. Splits, symbols, and matching
C are manual.

## Identify a dump

```bash
python3 tools/identify_image.py dumps/xbox/game.iso dumps/gc/game.rvz
```

Classes: `xbox-xbe`, `xbox-xdvdfs`, `xbox-redump-xdvdfs`, `ps2-iso9660`,
`iso9660`, `gamecube-iso`, `wii-iso`, `gamecube-rvz`, `elf`, `unknown`.
