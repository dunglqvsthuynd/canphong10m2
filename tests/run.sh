#!/usr/bin/env bash
# Chạy song song kiểm tra luật và bốn lượt chơi qua giao diện (2 tuần x 2 hướng). Ảnh chụp nằm trong thư mục $1.
cd "$(dirname "$0")/.." || exit 1
G="${GODOT:-$LOCALAPPDATA/Programs/Godot/godot_console.exe}"; S="${1:?cần thư mục xuất}"
mkdir -p "$S"/{plant,none}{,2} "$S/thua" "$S/look" "$S/moves" "$S/motion" "$S/secret" "$S/last" "$S/mini"
timeout 60 "$G" --headless --path . res://tests/logic_test.tscn > "$S/logic.txt" 2>&1 & A=$!
timeout 70 "$G" --path . --resolution 540x1170 res://tests/ui_play.tscn -- "$S/plant" > "$S/ui1.txt" 2>&1 & B=$!
timeout 70 "$G" --path . --resolution 540x960 res://tests/ui_play.tscn -- "$S/none" none > "$S/ui2.txt" 2>&1 & C=$!
timeout 70 "$G" --path . --resolution 540x1170 res://tests/ui_play.tscn -- "$S/plant2" plant 2 > "$S/ui3.txt" 2>&1 & X=$!
timeout 70 "$G" --path . --resolution 540x960 res://tests/ui_play.tscn -- "$S/none2" none 2 > "$S/ui4.txt" 2>&1 & Y=$!
timeout 70 "$G" --path . --resolution 540x1170 res://tests/ui_play.tscn -- "$S/thua" plant 3 > "$S/ui5.txt" 2>&1 & Z=$!
timeout 70 "$G" --path . --resolution 540x1170 res://tests/look.tscn -- "$S/look" > "$S/ui6.txt" 2>&1 & V=$!
timeout 100 "$G" --path . --resolution 540x1170 res://tests/moves.tscn -- "$S/moves" 0 > "$S/ui7.txt" 2>&1 & M=$!
timeout 100 "$G" --path . --resolution 540x1170 res://tests/moves.tscn -- "$S/moves" 1 > "$S/ui9.txt" 2>&1 & O=$!
UI_MOTION=m timeout 100 "$G" --path . --resolution 540x1170 res://tests/ui_play.tscn -- "$S/motion" plant 2 > "$S/ui8.txt" 2>&1 & N=$!
timeout 70 "$G" --path . --resolution 540x1170 res://tests/secret.tscn -- "$S/secret" > "$S/ui10.txt" 2>&1 & Q=$!
timeout 60 "$G" --headless --path . res://tests/roads.tscn > "$S/ui11.txt" 2>&1 & R=$!
timeout 70 "$G" --path . --resolution 540x1170 res://tests/last_choice.tscn -- "$S/last" > "$S/ui12.txt" 2>&1 & LC=$!
timeout 60 "$G" --path . --resolution 540x1170 res://tests/touch.tscn > "$S/ui13.txt" 2>&1 & TC=$!
timeout 90 "$G" --path . --resolution 540x1170 res://tests/mini.tscn -- "$S/mini" tro > "$S/ui14.txt" 2>&1 & MA=$!
timeout 60 "$G" --path . --resolution 540x960 res://tests/mini.tscn -- "$S/mini" > "$S/ui15.txt" 2>&1 & MB=$!
timeout 80 "$G" --path . --disable-vsync --resolution 540x1230 res://tests/fit.tscn > "$S/ui16.txt" 2>&1 & FT=$!
timeout 60 "$G" --headless --path . res://tests/foley.tscn > "$S/tiengdong.txt" 2>&1 & FO=$!
timeout 60 "$G" --path . --resolution 540x1170 res://tests/traces.tscn > "$S/dauvet.txt" 2>&1 & TR=$!
mkdir -p "$S/pha"; PH=()
for k in "1" "2 4" "3 9"; do set -- $k; timeout 75 "$G" --path . --resolution 480x1066 res://tests/monkey.tscn -- "$S/pha" $k > "$S/pha/$1.txt" 2>&1 & PH+=($!); done
ft=0; wait $FT || ft=1; ph=0; for p in "${PH[@]}"; do wait $p || ph=1; done
fo=0; wait $FO || fo=1; tr=0; wait $TR || tr=1; echo "tieng_dong=$fo dau_vet=$tr"
wait $M; m=$?; wait $MA; ma=$?; wait $MB; mb=$?; wait $TC; tc=$?; wait $R; rd=$?; wait $LC; lc=$?; wait $Q; q=$?; wait $O; o=$?; wait $N; n=$?; wait $V; v=$?; wait $Z; z=$?; wait $X; x=$?; wait $Y; y=$?; wait $A; a=$?; wait $B; b=$?; wait $C; c=$?
echo "logic=$a ui_co_gai=$b ui_khong_gai=$c tuan2_meo=$x tuan2_khong_nuoi=$y thua=$z khong_khi=$v ket_an=$q duong_toi_ket=$rd chon_cuoi=$lc cham_that=$tc tro_choi=$ma giay_cua_T=$mb dong_tac=$m/$o chu_vua=$ft bam_loan=$ph choi_co_chuyen_dong=$n"
for f in tiengdong dauvet logic ui1 ui2 ui3 ui4 ui5 ui6 ui7 ui8 ui9 ui10 ui11 ui12 ui13 ui14 ui15 ui16 pha/1 pha/2 pha/3; do echo "== $f"; tail -n +3 "$S/$f.txt" | head -c 4000; done
exit $((fo|tr|a|b|c|x|y|z|v|m|n|o|q|rd|lc|tc|ma|mb|ft|ph))
