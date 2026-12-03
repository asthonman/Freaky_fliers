#!/bin/sh
# Locate a PS2 ELF from a local ISO. Does not recompile a retail game.
# ps2recomp needs a TOML you build in Ghidra before it will emit C++.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
PS2RECOMP="${PS2RECOMP_DIR:-$ROOT/../ps2recomp}"
DUMP="$ROOT/dumps/ps2"
PY="${PYTHON:-python3}"

if [ ! -d "$PS2RECOMP" ]; then
    echo "ps2recomp not found at $PS2RECOMP" >&2
    echo "git clone --recurse-submodules https://github.com/ran-j/ps2recomp.git \"$ROOT/../ps2recomp\"" >&2
    exit 2
fi

mkdir -p "$DUMP"
ISO=""
for candidate in "$DUMP"/*.iso; do
    if [ -f "$candidate" ]; then
        ISO=$candidate
        break
    fi
done

if [ -n "$ISO" ]; then
    echo "identifying $ISO"
    "$PY" "$ROOT/tools/identify_image.py" "$ISO"
fi

ELF=""
for candidate in "$DUMP"/*.elf "$DUMP"/SLUS_* "$DUMP"/SLES_* "$DUMP"/SCUS_*; do
    if [ -f "$candidate" ]; then
        ELF=$candidate
        break
    fi
done

if [ -z "$ELF" ]; then
    echo "No ELF in $DUMP." >&2
    echo "ps2recomp does not read an ISO. Extract the game ELF (and its IRX modules) yourself into $DUMP." >&2
    echo "Then create config.toml with ps2xAnalyzer or Ghidra, and run ps2_recomp from $PS2RECOMP." >&2
    exit 2
fi

echo "ELF candidate: $ELF"
echo "Next, in $PS2RECOMP, follow that repo's README: analyzer -> config.toml -> ps2_recomp."
echo "Do not copy the generated C++ into this git repo."
