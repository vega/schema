#!/usr/bin/env bash
# Fail if any symlink is dangling or resolves outside the repo.
# GitHub Pages (Jekyll) refuses to build in either case.
# Usage: scripts/check-symlinks.sh [repo-root]   (default: current directory)
set -euo pipefail
cd "${1:-.}"
root=$(pwd -P)
status=0

while IFS= read -r -d '' link; do
  link=${link#./}
  if [[ ! -e "$link" ]]; then
    echo "::error file=$link::dangling symlink -> $(readlink "$link")"
    status=1
  elif [[ "$(realpath "$link")" != "$root"/* ]]; then
    echo "::error file=$link::symlink points outside repo -> $(readlink "$link")"
    status=1
  fi
done < <(find . -path ./.git -prune -o -type l -print0)

exit "$status"
