#!/usr/bin/env bash
# Fail if any symlink is dangling or resolves outside the repo root.
set -euo pipefail
root=$(realpath "${1:-.}")
status=0
while IFS= read -r -d '' link; do
  target=$(realpath -m "$root/$link")
  if [[ ! -e "$target" ]]; then
    echo "::error file=${link#./}::dangling symlink -> $(readlink "$root/$link")"; status=1
  elif [[ "$target" != "$root"/* ]]; then
    echo "::error file=${link#./}::symlink points outside repo -> $(readlink "$root/$link")"; status=1
  fi
done < <(cd "$root" && find . -path ./.git -prune -o -type l -print0)
exit $status
