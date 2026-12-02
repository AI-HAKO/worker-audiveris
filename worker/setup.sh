#!/usr/bin/env bash
# setup of worker-audiveris (AIBOS spec 07, kind: script).
# Downloads the macOS arm64 DMG of Audiveris 5.11.0 (Java runtime included) from the
# GitHub release, checks its SHA-256, copies Audiveris.app into $AIBOS_WORKER_DIR and
# provides bin/audiveris (the command line of the app).
# The DMG shows the license of Audiveris (GNU AGPL 3.0) before mounting; this script
# accepts it. The user agreed to the AGPL 3.0 for Audiveris when the package was made.
set -euo pipefail

: "${AIBOS_WORKER_DIR:?AIBOS_WORKER_DIR is not set}"

VERSION="5.11.0"
URL="https://github.com/Audiveris/audiveris/releases/download/${VERSION}/Audiveris-${VERSION}-macosx-arm64.dmg"
SHA256="17491af8b6d40153b031dd1f0815e37213f0999ef23f10586af46706e59b2eb6"

if [ "$(uname -s)" != "Darwin" ] || [ "$(uname -m)" != "arm64" ]; then
    echo "*** worker-audiveris needs a Mac with Apple Silicon (found $(uname -s) $(uname -m))" >&2
    exit 1
fi

tmp="$(mktemp -d)"
mnt="$tmp/mnt"
cleanup() {
    hdiutil detach -quiet "$mnt" 2>/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

echo "download: $URL"
curl -fsSL -o "$tmp/audiveris.dmg" "$URL"
got="$(shasum -a 256 "$tmp/audiveris.dmg" | cut -d' ' -f1)"
if [ "$got" != "$SHA256" ]; then
    echo "*** worker-audiveris: SHA-256 mismatch ($got, expected $SHA256)" >&2
    exit 1
fi

mkdir -p "$mnt"
{ yes || true; } | hdiutil attach -nobrowse -readonly -noverify -mountpoint "$mnt" "$tmp/audiveris.dmg" >/dev/null
ditto "$mnt/Audiveris.app" "$AIBOS_WORKER_DIR/Audiveris.app"

mkdir -p "$AIBOS_WORKER_DIR/bin"
cat > "$AIBOS_WORKER_DIR/bin/audiveris" <<'EOF'
#!/usr/bin/env bash
# audiveris: command line of Audiveris.app (worker-audiveris)
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$here/../Audiveris.app/Contents/MacOS/Audiveris" "$@"
EOF
chmod +x "$AIBOS_WORKER_DIR/bin/audiveris"
echo "audiveris: $VERSION"
