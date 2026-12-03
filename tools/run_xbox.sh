#!/bin/sh
# Run the public xboxrecomp pipeline against a dump you already have.
# Writes untracked C to src/recomp/gen. Does not clone game data.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
XBOXRECOMP="${XBOXRECOMP_DIR:-$ROOT/../xboxrecomp}"
DUMP="$ROOT/dumps/xbox"
GEN="$ROOT/src/recomp/gen"
PY="${PYTHON:-python3}"

if [ ! -d "$XBOXRECOMP/tools" ]; then
    echo "xboxrecomp not found at $XBOXRECOMP" >&2
    echo "git clone https://github.com/sp00nznet/xboxrecomp.git \"$ROOT/../xboxrecomp\"" >&2
    exit 2
fi

mkdir -p "$DUMP" "$GEN"

if [ ! -f "$DUMP/default.xbe" ]; then
    ISO=""
    for candidate in "$DUMP"/*.iso "$DUMP"/*.xiso "$DUMP"/*.xindu; do
        if [ -f "$candidate" ]; then
            ISO=$candidate
            break
        fi
    done
    if [ -z "$ISO" ]; then
        echo "Put default.xbe or a disc image in $DUMP" >&2
        exit 2
    fi
    echo "identifying $ISO"
    "$PY" "$ROOT/tools/identify_image.py" "$ISO"
    echo "extracting default.xbe"
    (cd "$XBOXRECOMP" && "$PY" -m tools.xiso get "$ISO" default.xbe -o "$DUMP")
fi

if [ ! -f "$DUMP/default.xbe" ]; then
    echo "default.xbe was not extracted. The image may be a redump, not an XISO." >&2
    echo "See https://xemu.app/docs/disc-images/ and xboxrecomp docs/formats/disc-image.md" >&2
    exit 2
fi

(cd "$XBOXRECOMP" && "$PY" -m tools.xbe_parser "$DUMP/default.xbe" --json "$DUMP/default_analysis.json")
(cd "$XBOXRECOMP" && "$PY" -m tools.disasm "$DUMP/default.xbe" --text-only)
(cd "$XBOXRECOMP" && "$PY" -m tools.func_id "$DUMP/default.xbe" -v)
(cd "$XBOXRECOMP" && "$PY" -m tools.abi_analysis "$DUMP/default.xbe" -v)
(cd "$XBOXRECOMP" && "$PY" -m tools.recomp "$DUMP/default.xbe" --all --split 250 --gen-dir "$GEN")

echo "Generated C is in $GEN and is gitignored."
echo "Build the lifted exe from $XBOXRECOMP/templates/new-game, with --gen-dir $GEN."
echo "Do not commit $GEN."
