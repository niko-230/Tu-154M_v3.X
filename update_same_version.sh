#!/bin/bash
# update_same_version.sh
# Same as release_update.sh, but WITHOUT a new version number:
#   1. rebuilds the SkunkCrafts file lists (checksums + sizes) from your current files
#   2. uploads your changed aircraft files to GitHub
#   3. uploads the lists last
# The version number in skunkcrafts_updater.cfg is not changed.
# Place this file in the aircraft root folder (next to release_update.sh) and run:  bash update_same_version.sh

set -e
REPO_URL="https://github.com/niko-230/Tu-154M_v3.X.git"
cd "$(dirname "$0")"

for f in skunkcrafts_updater.cfg push_to_github.sh .gitignore; do
  [ -f "$f" ] || { echo "Missing $f in this folder. Nothing was changed."; exit 1; }
done
command -v python3 >/dev/null || { echo "python3 not found. Run:  xcode-select --install   then try again."; exit 1; }

VER=$(grep -m1 '^version|' skunkcrafts_updater.cfg | cut -d'|' -f2 | tr -d '\r')
echo "Version stays: ${VER:-none}"
echo

# Retired files: same as release_update.sh
if [ -f skunkcrafts_updater_blacklist.txt ]; then
  echo "== Removing retired files listed in skunkcrafts_updater_blacklist.txt =="
  python3 - << 'PY'
import os
root = os.path.realpath(os.getcwd())
removed = 0
dirs = set()
for line in open("skunkcrafts_updater_blacklist.txt", encoding="utf-8"):
    p = line.strip().replace("\\", "/")
    if not p or p.startswith("#"):
        continue
    full = os.path.realpath(os.path.join(root, p))
    if not full.startswith(root + os.sep):
        continue
    if os.path.isfile(full):
        os.remove(full)
        removed += 1
        dirs.add(os.path.dirname(full))
for d in sorted(dirs, key=len, reverse=True):
    while d.startswith(root + os.sep):
        try:
            jp = os.path.join(d, ".DS_Store")
            if os.path.isfile(jp):
                os.remove(jp)
            os.rmdir(d)
        except OSError:
            break
        d = os.path.dirname(d)
print(f"   {removed} retired files removed" if removed else "   nothing to remove (already gone)")
PY
  echo
fi

echo "== Step 1 of 3: building the update lists =="
TMP=$(mktemp -d)
python3 - "$TMP" << 'PY'
import os, sys, zlib, subprocess
tmp = sys.argv[1]
skip_exact = {".gitignore", ".gitattributes", "push_to_github.sh", "release_update.sh",
              "update_same_version.sh", "skunkcrafts_updater.cfg"}
out = subprocess.run(["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
                     capture_output=True, check=True).stdout
paths = sorted({p.decode("utf-8") for p in out.split(b"\0") if p})
white, sizes = [], []
for p in paths:
    if p in skip_exact or p.startswith(".github/") or p.startswith("skunkcrafts_updater") or not os.path.isfile(p):
        continue
    crc = 0
    with open(p, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            crc = zlib.crc32(chunk, crc)
    white.append(f"{p}|{crc & 0xFFFFFFFF}")
    sizes.append(f"{p}|{os.path.getsize(p)}")
open(os.path.join(tmp, "skunkcrafts_updater_whitelist.txt"), "w", newline="\n").write("\n".join(white) + "\n")
open(os.path.join(tmp, "skunkcrafts_updater_sizeslist.txt"), "w", newline="\n").write("\n".join(sizes) + "\n")
print(f"   {len(white)} files listed")
PY
echo

echo "== Step 2 of 3: uploading the aircraft files =="
bash push_to_github.sh "$REPO_URL"
echo

echo "== Step 3 of 3: uploading the update lists (version unchanged) =="
mv "$TMP/skunkcrafts_updater_whitelist.txt" "$TMP/skunkcrafts_updater_sizeslist.txt" .
rmdir "$TMP"
bash push_to_github.sh "$REPO_URL"
echo
echo "Done. Files uploaded, version still ${VER:-none}."
