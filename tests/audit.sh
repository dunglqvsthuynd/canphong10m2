#!/usr/bin/env bash
# Rà toàn app trên bốn tỉ lệ màn hình, chạy song song. Ảnh nằm trong $1/<cỡ>.
cd "$(dirname "$0")/.." || exit 1
G="${GODOT:-$LOCALAPPDATA/Programs/Godot/godot_console.exe}"; S="${1:?cần thư mục xuất}"; r=0; P=()
Z="540x960 540x1170 480x1120 768x1024"
# Mỗi lượt hai cỡ màn hình, mỗi cỡ bốn phần, để máy không quá tải.
for pair in "540x960 540x1170" "480x1120 768x1024"; do
	P=()
	for z in $pair; do
		mkdir -p "$S/$z"
		for k in a 0 1 2; do timeout 56 "$G" --path . --resolution $z res://tests/audit.tscn -- "$S/$z" $k > "$S/$z-$k.txt" 2>&1 & P+=($!); done
	done
	for p in "${P[@]}"; do wait $p || r=1; done
done
for z in $Z; do for k in a 0 1 2; do echo "== $z $k"; tail -n +4 "$S/$z-$k.txt" | head -c 2000; done; done
exit $r
