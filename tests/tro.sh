#!/usr/bin/env bash
# Các trò tối 6-15: bốn nhóm trò do máy chơi bằng ngón tay, và mọi câu chuyện có trò. Chạy song song, dưới một phút rưỡi.
cd "$(dirname "$0")/.." || exit 1
G="${GODOT:-$LOCALAPPDATA/Programs/Godot/godot_console.exe}"; S="${1:?cần thư mục xuất}"; mkdir -p "$S"; P=()
for k in 0 1 2 3 chuyen; do timeout 110 "$G" --path . --resolution 540x1170 res://tests/mini_late.tscn -- "$S" $k > "$S/$k.txt" 2>&1 & P+=($!); done
r=0; for p in "${P[@]}"; do wait $p || r=1; done
grep -hE "LỖI|XONG|câu chuyện|SCRIPT ERROR|at: .*res:" "$S"/{0,1,2,3,chuyen}.txt; exit $r
