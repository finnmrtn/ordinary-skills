#!/bin/sh
# Refresh the ordinary-interfaces skills from their own repository.
# Board-ly/ordinary-interfaces stays the source; edit there, then run this.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
git clone -q --depth 1 https://github.com/Board-ly/ordinary-interfaces.git "$tmp/repo"
for dir in "$tmp"/repo/skills/*/; do
  name=$(basename "$dir")
  rm -rf "$root/skills/$name"
  cp -R "$dir" "$root/skills/$name"
done
cp "$tmp/repo/LICENSE" "$root/licenses/ordinary-interfaces-LICENSE"
echo "ordinary-interfaces synced at $(git -C "$tmp/repo" rev-parse --short HEAD)"
rm -rf "$tmp"
