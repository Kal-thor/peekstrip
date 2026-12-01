#!/bin/bash
# Build dist/peekstrip-<version>.plasmoid (a zip of package/) for GitHub releases and the KDE Store.
# Install it with "Install Widget From Local File…" in Add Widgets, or kpackagetool6 -t Plasma/Applet -i <file>.
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
python3 - "$root" <<'EOF'
import json, os, sys, zipfile
root = sys.argv[1]
pkg = os.path.join(root, "package")
ver = json.load(open(os.path.join(pkg, "metadata.json")))["KPlugin"]["Version"]
os.makedirs(os.path.join(root, "dist"), exist_ok=True)
out = os.path.join(root, "dist", f"peekstrip-{ver}.plasmoid")
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for d, _, files in sorted(os.walk(pkg)):
        for f in sorted(files):
            full = os.path.join(d, f)
            z.write(full, os.path.relpath(full, pkg))
print(out)
EOF
