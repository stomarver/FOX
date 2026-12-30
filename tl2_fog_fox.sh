#!/bin/bash
# tl2_fog_fox - fog fix for the native Linux version of Torchlight II.
#
# The skinning shaders write a negative fog distance: fogPos.z is negative
# in front of the camera, and Mesa ignores that. This script rewrites that
# line in the files under programs/ and keeps the originals in FOX/ inside
# the game folder. Patch rules follow the torchlight2-arm64-linux project.
#
# usage:
#   ./tl2_fog_fox.sh                      find the game, patch it
#   ./tl2_fog_fox.sh /path/to/game        patch this folder
#   ./tl2_fog_fox.sh restore              copy backups from FOX/ back
#   ./tl2_fog_fox.sh restore /path/to/game

set -u

find_game() {
    local roots="
$HOME/.local/share/Steam/steamapps/common
$HOME/.steam/steam/steamapps/common
$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common
$HOME/snap/steam/common/.local/share/Steam/steamapps/common
"
    local root d lower
    for root in $roots; do
        [ -d "$root" ] || continue
        for d in "$root"/*; do
            [ -d "$d/programs" ] || continue
            lower=$(basename "$d" | tr '[:upper:]' '[:lower:]')
            case "$lower" in
                *torchlight*) echo "$d"; return 0 ;;
            esac
        done
    done
    return 1
}

MODE="patch"
if [ "${1:-}" = "restore" ]; then
    MODE="restore"
    shift
fi

if [ $# -ge 1 ]; then
    GAME=$1
else
    GAME=$(find_game) || {
        echo "error: game folder not found. pass it as an argument:"
        echo "  $0 '/path/to/Torchlight II'"
        exit 1
    }
fi

[ -d "$GAME/programs" ] || {
    echo "error: no programs/ folder in $GAME"
    exit 1
}

command -v perl >/dev/null || {
    echo "error: perl not found"
    exit 1
}

if [ "$MODE" = "restore" ]; then
    [ -d "$GAME/FOX" ] || {
        echo "error: no FOX/ backup folder in $GAME"
        exit 1
    }
    echo "game: $GAME"
    n=0
    while IFS= read -r -d '' bak; do
        rel=${bak#"$GAME"/FOX/}
        mkdir -p "$(dirname "$GAME/$rel")"
        cp "$bak" "$GAME/$rel"
        echo "restored: $rel"
        n=$((n + 1))
    done < <(find "$GAME/FOX" -type f -print0)
    echo ""
    echo "restored $n file(s). FOX/ stays where it is; delete it by hand if you do not need it."
    exit 0
fi

echo "game: $GAME"
patched=0
fixed=0
skipped=0
unknown=0

while IFS= read -r -d '' f; do
    grep -Iq 'gl_FogFragCoord' "$f" || continue
    rel=${f#"$GAME"/}
    if grep -Iq 'Caster' "$f" || grep -Iq 'Behind' "$f"; then
        echo "skip (shadow/outline shader): $rel"
        skipped=$((skipped + 1))
        continue
    fi
    if grep -IqE 'gl_FogFragCoord[[:space:]]*=[[:space:]]*fogPos\.z' "$f"; then
        bak="$GAME/FOX/$rel"
        if [ ! -f "$bak" ]; then
            mkdir -p "$(dirname "$bak")"
            cp "$f" "$bak"
        fi
        if grep -IqE '\([[:space:]]*gl_ModelViewMatrix[[:space:]]*\*[[:space:]]*blendPos[[:space:]]*\)' "$f" \
           && grep -IqE 'uniform[[:space:]]+mat4[[:space:]]+viewProjectionMatrix[[:space:]]*;' "$f"; then
            perl -i -pe 's/\(\s*gl_ModelViewMatrix\s*\*\s*blendPos\s*\)/(viewProjectionMatrix * blendPos)/g; s/gl_FogFragCoord\s*=\s*fogPos\.z\s*;/gl_FogFragCoord = fogPos.w;/g' -- "$f"
        else
            perl -i -pe 's/gl_FogFragCoord\s*=\s*fogPos\.z\s*;/gl_FogFragCoord = -fogPos.z;/g' -- "$f"
        fi
        echo "patched: $rel"
        patched=$((patched + 1))
    elif grep -IqE 'gl_FogFragCoord[[:space:]]*=[[:space:]]*(-fogPos\.z|fogPos\.w)' "$f"; then
        echo "already fixed: $rel"
        fixed=$((fixed + 1))
    else
        echo "unknown fog line, left alone: $rel"
        unknown=$((unknown + 1))
    fi
done < <(find "$GAME/programs" -type f -size -2M -print0)

echo ""
echo "patched $patched file(s), already fixed $fixed, skipped $skipped, unknown $unknown"
[ "$patched" -gt 0 ] && echo "originals are in FOX/ in the game folder"
[ "$unknown" -gt 0 ] && echo "send the content of the unknown file(s) if fog is still wrong"
exit 0
