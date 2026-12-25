#!/usr/bin/env bash
# Câu đố trên hai cỡ màn hình, và mọi trò chơi nhỏ ở mức khó nhất. Song song, khoảng một phút.
cd "$(dirname "$0")/.." || exit 1
G="${GODOT:-$LOCALAPPDATA/Programs/Godot/godot_console.exe}"; S="${1:?cần thư mục xuất}"; mkdir -p "$S"; P=()
E=$(timeout 30 "$G" --headless --path . --import 2>&1 | grep -E "Parse Error|Compile Error|at: .*res:"); [ -n "$E" ] && { echo "$E" | head -6; exit 1; }
timeout 75 "$G" --path . --resolution 540x1170 res://tests/puzzle.tscn -- "$S" > "$S/do1.txt" 2>&1 & P+=($!)
timeout 75 "$G" --path . --resolution 540x960 res://tests/puzzle.tscn > "$S/do2.txt" 2>&1 & P+=($!)
timeout 90 "$G" --path . --resolution 540x1170 res://tests/mini.tscn -- "$S" tro muc4 > "$S/kho_dau.txt" 2>&1 & P+=($!)
for k in 0 1 2 3; do timeout 90 "$G" --path . --resolution 540x1170 res://tests/mini_late.tscn -- "$S" $k muc4 > "$S/kho$k.txt" 2>&1 & P+=($!); done
r=0; for p in "${P[@]}"; do wait $p || r=1; done
grep -E "LỖI|XONG|SCRIPT ERROR|at: .*res:" "$S"/*.txt | sed 's/.*\///' | head -30; exit $r
