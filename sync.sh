#!/bin/zsh
# Copy blog.md from the HW repo as index.md and copy every image it links to.
set -e
SRC=/Users/bugra/Desktop/HDRI/homewroks/hw2
DST=/Users/bugra/Desktop/HDRI/hw2-blog
cd "$DST"
rm -rf figures
cp "$SRC/blog.md" index.md
grep -o '](figures/[^)]*)' "$SRC/blog.md" | sed 's/^](//; s/)$//' | sort -u | while read -r f; do
  mkdir -p "$(dirname "$f")"; cp "$SRC/$f" "$f"
done
echo "synced: $(find figures -type f | wc -l | tr -d ' ') images"
