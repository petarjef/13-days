#!/bin/bash
# Izveze web verziju u ../izlaz/web, a sa "objavi" je i posalje na GitHub Pages (grana gh-pages).
# bash igra/objavi.sh            samo izvoz
# bash igra/objavi.sh objavi     izvoz i objava
set -e
cd "$(dirname "$0")"
G="${GODOT:-C:/PROJEKTI/Godot/4.8/Godot_v4.8-stable_win64_console.exe}"
OUT="$(cd .. && pwd)/izlaz/web"
mkdir -p "$OUT"
rm -f "$OUT"/*
"$G" --headless --path . --export-release Web "$(cygpath -m "$OUT" 2>/dev/null || echo "$OUT")/index.html"
cp web/*.png web/manifest.webmanifest "$OUT/"
rm -f "$OUT/index.png"
touch "$OUT/.nojekyll"
for f in index.html index.js index.wasm index.pck manifest.webmanifest; do
	[ -s "$OUT/$f" ] || { echo "GRESKA: nema $f"; exit 1; }
done
echo "izvezeno u $OUT"
[ "$1" = objavi ] || exit 0

# Objava ide iz posebnog foldera, da se glavna grana i nesacuvane izmene ne diraju.
W="$(mktemp -d)"
trap 'git worktree remove --force "$W" 2>/dev/null || true' EXIT
git fetch -q origin gh-pages 2>/dev/null && git branch -f gh-pages FETCH_HEAD || true
if git show-ref -q refs/heads/gh-pages; then
	git worktree add -q "$W" gh-pages
else
	git worktree add -q --orphan -b gh-pages "$W"
fi
find "$W" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -r "$OUT"/. "$W/"
git -C "$W" add -A
if git -C "$W" diff --cached --quiet; then
	echo "nema nista novo za objavu"
	exit 0
fi
git -C "$W" commit -qm "Publish web build $(date +%Y-%m-%d)"
git -C "$W" push origin gh-pages
