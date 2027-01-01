#!/bin/bash
# Sve provere odjednom: bash tests/run.sh FOLDER_ZA_SLIKE
cd "$(dirname "$0")/.."; G="C:/PROJEKTI/Godot/4.8/Godot_v4.8-stable_win64_console.exe"; O="$1"
mkdir -p "$O/pc" "$O/tel" "$O/lap"
timeout 40 "$G" --headless --path . res://tests/tests.tscn -- --test > "$O/tests.txt" 2>&1
[ $? = 0 ] || { cat "$O/tests.txt"; exit 1; }          # ako logika ne prolazi, obilazak nema smisla
tour() {  # ime velicina [jos]; jedanaest delova, a najvise 18 prozora odjednom, da se racunar ne zagusi
	for p in 1 2 3 4 5 6 7 8 9 10 11; do
		while [ "$(jobs -rp | wc -l)" -ge 18 ]; do wait -n; done
		python -B tests/tiho.py 58 "$O/$1$p.txt" "$G" --path . res://tests/tour.tscn --windowed --resolution $2 --audio-driver Dummy -- --test-$1$p --part=$p --out="$O/$1" $3 &
	done
}
# bez zvuka i na nevidljivom desktopu (tiho.py), da ne smeta onome ko radi za racunarom
tour pc 1280x720; tour tel 1266x510 --phone; tour lap 1366x768
wait; for f in tests {pc,tel,lap}{1,2,3,4,5,6,7,8,9,10,11}; do echo "== $f: $(grep -vE "^Godot Engine|^OpenGL|^$|leaked at exit|still in use at exit" "$O/$f.txt" | head -25)"; done
