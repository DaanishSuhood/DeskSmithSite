#!/bin/bash
# Git Bash: tools/screenshots/run.sh <new empty folder>. Takes every app picture from scratch copies of the apps beside this repo.
set -e
here="$(cd "$(dirname "$0")" && pwd)"; repo="$here/../.."; tmp="$1"
mkdir -p "$tmp/app" "$tmp/out"
rm -f "$tmp"/out/*
for a in MergeTool SheetSplit CSVSweep; do cp "$repo/../$a/$a.ahk" "$repo/../$a/$a.ico" "$tmp/app/"; done
cp "$here"/*.ahk "$tmp/app/"
python -I "$here/patch.py" "$tmp/app"
python -I "$here/make_csv.py" "$tmp/csv"
# A window is sometimes captured half-drawn. to_webp.py notices, and the whole set is taken again.
for try in 1 2 3 4; do
  rm -f "$tmp"/out/*
  for a in MergeTool SheetSplit CSVSweep; do echo "$a"; timeout 150 "/c/Program Files/AutoHotkey/v2/AutoHotkey64.exe" //ErrorStdOut "$(cygpath -w "$tmp/app/$a.ahk")" || { cat "$tmp/out/log.txt"; exit 1; }; done
  python -I "$here/to_webp.py" "$tmp/out" "$repo/tools/demo/img" && exit 0
done
exit 1
