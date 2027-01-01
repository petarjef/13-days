#!/bin/bash
# Sve provere odjednom: bash tests/run.sh FOLDER_ZA_SLIKE
cd "$(dirname "$0")/.."; G="C:/PROJEKTI/Godot/4.8/Godot_v4.8-stable_win64_console.exe"; O="$1"
mkdir -p "$O/pc" "$O/tel" "$O/lap"
timeout 60 "$G" --headless --fixed-fps 60 --path . res://tests/secret.tscn -- --test-secret > "$O/secret.txt" 2>&1 &      # tajni checkpoint pred bosom u svih 13 dana
timeout 100 "$G" --headless --fixed-fps 60 --path . res://tests/petar_10.tscn -- --test-petar --seed=1 --tries=3 > "$O/petar.txt" 2>&1 &      # 10. dan: Petar ne prolazi kroz zid, smet i pingvina
python -B tests/tiho.py 55 "$O/petartel.txt" "$G" --fixed-fps 60 --disable-vsync --max-fps 0 --path . res://tests/petar_10.tscn --windowed --resolution 1266x510 --audio-driver Dummy -- --test-petartel --phone --seed=1 --tries=3 &      # isto to na sirini telefona
timeout 40 "$G" --headless --path . res://tests/tests.tscn -- --test > "$O/tests.txt" 2>&1
[ $? = 0 ] || { cat "$O/tests.txt"; exit 1; }          # ako logika ne prolazi, obilazak nema smisla
N=$(grep -cE "^func _run[0-9]*\(" tests/tour.gd)      # koliko delova ima obilazak
tour() {  # ime velicina [jos]; najvise 18 prozora odjednom, da se racunar ne zagusi
	for p in $(seq $N); do
		while [ "$(jobs -rp | wc -l)" -ge 18 ]; do wait -n; done
		python -B tests/tiho.py 58 "$O/$1$p.txt" "$G" --path . res://tests/tour.tscn --windowed --resolution $2 --audio-driver Dummy -- --test-$1$p --part=$p --out="$O/$1" $3 &
	done
}
# bez zvuka i na nevidljivom desktopu (tiho.py), da ne smeta onome ko radi za racunarom
tour pc 1280x720; tour tel 1266x510 --phone; tour lap 1366x768
wait; for f in tests secret petar petartel $(for k in pc tel lap; do seq -f "$k%g" $N; done); do echo "== $f: $(grep -vE "^Godot Engine|^OpenGL|^$|leaked at exit|still in use at exit" "$O/$f.txt" | head -25)"; done
