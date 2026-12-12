#!/bin/bash
# Parallel shallow clone helper. Usage: clone_all.sh <manifest-urls> <dest-root>
set -u
MANIFEST="$1"; DEST="$2"
mkdir -p "$DEST" /kaggle/working/astra-env/logs/clones
clone_one() {
  local url="$1" dest="$2"
  local name="${url##*/}"
  local dir="$dest/$name"
  if [ -d "$dir/.git" ]; then
    echo "SKIP $name"
    return 0
  fi
  rm -rf "$dir"
  GIT_TERMINAL_PROMPT=0 GIT_LFS_SKIP_SMUDGE=1 \
    git clone --depth 1 --no-tags "$url" "$dir" \
    > "/kaggle/working/astra-env/logs/clones/$name.log" 2>&1
  local rc=$?
  if [ $rc -eq 0 ]; then
    echo "OK   $name $(git -C "$dir" rev-parse --short HEAD)"
  else
    echo "FAIL $name rc=$rc"
  fi
}
export -f clone_one
export DEST
awk '{print $1}' "$MANIFEST" | xargs -P 4 -I{} bash -c 'clone_one "$1" "$DEST"' _ {}
