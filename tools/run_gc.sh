#!/bin/sh
# Point a local dtk-template checkout at an extracted GameCube DOL.
# dtk-template does not decompile an ISO, RVZ, or RBZ.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
DTK="${DTK_TEMPLATE_DIR:-$ROOT/../dtk-template}"
DUMP="$ROOT/dumps/gc"
PY="${PYTHON:-python3}"

if [ ! -f "$DTK/configure.py" ]; then
    echo "dtk-template not found at $DTK" >&2
    echo "git clone https://github.com/encounter/dtk-template.git \"$ROOT/../dtk-template\"" >&2
    exit 2
fi

mkdir -p "$DUMP"
for candidate in "$DUMP"/*.iso "$DUMP"/*.rvz "$DUMP"/*.rbz "$DUMP"/*.gcm; do
    if [ -f "$candidate" ]; then
        echo "identifying $candidate"
        "$PY" "$ROOT/tools/identify_image.py" "$candidate" || true
    fi
done

DOL=""
for candidate in "$DUMP"/main.dol "$DUMP"/*.dol; do
    if [ -f "$candidate" ]; then
        DOL=$candidate
        break
    fi
done

if [ -z "$DOL" ]; then
    echo "No DOL in $DUMP." >&2
    echo "Extract main.dol from the GameCube disc (Dolphin: right click -> Properties -> filesystem, or a GCM tool)." >&2
    echo "dtk-template then needs config/<GAMEID>/symbols.txt and splits.txt. That work is manual." >&2
    exit 2
fi

mkdir -p "$DTK/orig/freaky"
cp "$DOL" "$DTK/orig/freaky/main.dol"
echo "Copied DOL to $DTK/orig/freaky/main.dol (that tree should stay out of this repo)."
echo "Configure symbols and splits in the dtk-template checkout. Do not commit the DOL."
