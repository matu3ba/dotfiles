#!/usr/bin/env sh
# POSIX.1-2024 has pipefail
# shellcheck disable=SC3040
set -euo pipefail

ZSF_PUBKEY="RWSGOq2NVecA2UPNdBUZykf1CCb147pkmdtYxgb3Ti+JO/wCYvhbAb/U"

test $# -eq 1 -o $# -eq 2 || { echo "Usage: $0 <zig_version> [target_tuplet]" >&2; exit 1; }

#ZIGVERSION="0.17.1"
#TARGET=x86_64-linux

ZIGVERSION="$1"
TARGET="${2:-x86_64-linux}"
OUTDIR="./zig-$ZIGVERSION"

case "$ZIGVERSION" in
    master|0.17.1|0.17.0|0.16.0|0.15.2|0.15.1|0.14.1|0.14.0|0.13.0|0.12.1|0.12.0|0.11.0|0.10.1|0.10.0|0.9.1|0.9.0|0.8.1|0.8.0|0.7.1|0.7.0|0.6.0)
        ;;
    *)
        echo "Error: zig_version must be >= 0.6.0 (or master) for minisign support" >&2
        exit 1
        ;;
esac
test -x "$OUTDIR/zig" && exit 0
test -x "./minisign" || { echo "Error: Need minisign at ./minisign" >&2; exit 1; }
# curl -fsSL https://github.com/jedisct1/minisign/releases/download/2.0.1/minisign-2.0.1-linux.tar.gz | tar -xz --strip-components=2 "minisign-linux/$(uname -m)/minisign"

for cmd in curl jq sha256sum tar; do
    command -v "$cmd" >/dev/null || { echo "Error: $cmd is required" >&2; exit 1; }
done

INDEX=$(curl -fsSL https://ziglang.org/download/index.json)
# only advantage: handling of overly long argument lists
# TARBALL_URL=$(jq -re --arg v "$ZIGVERSION" --arg t "$TARGET" '.[$v][$t].tarball' <<< "$INDEX")
# SHASUM=$(jq -re --arg v "$ZIGVERSION" --arg t "$TARGET" '.[$v][$t].shasum' <<< "$INDEX")
TARBALL_URL=$(jq -nre --argjson idx "$INDEX" --arg v "$ZIGVERSION" --arg t "$TARGET" '$idx[$v][$t].tarball')
SHASUM=$(jq -nre --argjson idx "$INDEX" --arg v "$ZIGVERSION" --arg t "$TARGET" '$idx[$v][$t].shasum')

TARBALL=$(basename -- "$TARBALL_URL")
echo "fetching $TARBALL_URL"
echo "shasum: $SHASUM"
echo "tarball: $TARBALL"

echo "fetching $TARBALL_URL .."
# https://ziglang.org/download/0.17.1/zig-x86_64-linux-0.17.1.tar.xz
## curl curl -SsO "$TARBALL_URL"
curl -fL -o "./$TARBALL" -- "$TARBALL_URL"

echo "fetching $TARBALL_URL.minisig .."
## curl curl -SsO "$TARBALL_URL.minisig"
curl -fsSL -o "./$TARBALL.minisig" -- "$TARBALL_URL.minisig"

printf '%s  %s\n' "$SHASUM" "$TARBALL" > "./$TARBALL.sha256"
sha256sum -c -- "./$TARBALL.sha256"
./minisign -Vm "./$TARBALL" -x "./$TARBALL.minisig" -P "$ZSF_PUBKEY" | tr '\t' '\n' | grep -Fxq "file:$TARBALL"

ZIG_EXTRACTED_DIR=$(basename "$TARBALL" .tar.xz)
tar -xf "$TARBALL"

mv "$ZIG_EXTRACTED_DIR" "$OUTDIR"
