#!/usr/bin/env bash
# Puts the Flutter version that CI uses (.github/workflows/dart.yml, "flutter-version: 3.50.x")
# into $1 (default ~/flutter-ci). For cloud sessions whose image has an older Flutter.
# Usage:  bash tool/install_flutter.sh [dir] [--dry-run]
#         export PATH="<dir>/flutter/bin:$PATH" CI=true
set -euo pipefail

dest="${1:-$HOME/flutter-ci}"
dry="${2:-}"
root="$(cd "$(dirname "$0")/.." && pwd)"

wanted="$(grep -m1 'flutter-version:' "$root/.github/workflows/dart.yml" | sed -E 's/.*: *//; s/\.x$//')"
index="https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json"

# Newest stable release inside the wanted minor (3.50.x -> 3.50.2).
read -r version archive < <(curl -fsS "$index" | python3 -c '
import json, sys
want = sys.argv[1]
rels = [r for r in json.load(sys.stdin)["releases"]
        if r["channel"] == "stable" and r["version"].startswith(want + ".")]
print(rels[0]["version"], rels[0]["archive"])' "$wanted")

echo "Flutter $version"
[ "$dry" = "--dry-run" ] && exit 0

if [ -x "$dest/flutter/bin/flutter" ] && "$dest/flutter/bin/flutter" --version 2>/dev/null | grep -q "Flutter $version"; then
  echo "already installed in $dest/flutter"
else
  mkdir -p "$dest"
  curl -fL -C - --retry 5 --retry-delay 3 -o "$dest/flutter.tar.xz" \
    "https://storage.googleapis.com/flutter_infra_release/releases/$archive"
  rm -rf "$dest/flutter"
  tar -xf "$dest/flutter.tar.xz" -C "$dest"
  rm -f "$dest/flutter.tar.xz"
fi

# The SDK is a git checkout owned by another user in some containers: git refuses it without this.
git config --global --add safe.directory "$dest/flutter"
echo "export PATH=\"$dest/flutter/bin:\$PATH\" CI=true"
