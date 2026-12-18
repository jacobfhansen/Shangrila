#!/usr/bin/env bash
# Runs the developer tour fast, and saves its screenshots in .tour/.
#   tools/tour.sh                 every part below, side by side (one Godot each)
#   tools/tour.sh mines battle    just those parts, side by side
# The parts:
#   start      the title, the prologue's screens, the inn, a character, the shop, a first mines fight, saving
#   road       a new game: the prologue, the road to Lehan with the ambush, Lehan and the market
#   roads      chance meetings on the world map's roads: every scene, some fights, a real trip
#   magic      spells: every class's book, each spell cast, Knit the Wound, studying at the inn
#   quests     the Lehan quests and the council
#   mines      the mines job, from the entrance to the report; dying, wounds and saves
#   marsh      the marsh road, Oggal, the shrine grounds and the drowned temple
#   north      the north road, Aubermont's districts and the drains under the docks
#   lehan      Lehan as a paper theatre (and the world map from town)
#   oggal      Oggal as a paper theatre
#   aubermont  Aubermont in cut paper, its four districts
#   battle     the fight window's paper stage, on the road and in the tunnels
# (The cutscenes are played at normal speed by tools/cutscenes.sh.)
# Vsync is off, so the game draws as fast as it can (a hidden window is no longer throttled to
# about one frame a second), and time runs 5x faster, so the tour's waits, walks and typing
# go by quicker. Each part writes its own save files (tour_save_<part>_*.json), never the
# player's, and leaves the player's settings alone, so parts never get in each other's way.
# Each part's log is .tour/tour_<part>.log; the summary at the end lists every part's errors.
set -u
cd "$(dirname "$0")/.."
ALL=(start road roads magic quests mines marsh north lehan oggal aubermont battle)
parts=("$@")
[ ${#parts[@]} -eq 0 ] && parts=("${ALL[@]}")
[ "${parts[0]}" = "all" ] && parts=("${ALL[@]}")
mkdir -p .tour
start=$(date +%s)

run_part() {
	local part=$1
	local log="$PWD/.tour/tour_$part.log"
	local t0=$(date +%s)
	local args=(--path . --disable-vsync --max-fps "${TOUR_FPS:-60}" --time-scale "${TOUR_TIME_SCALE:-5}" -- "--tour=$PWD/.tour" "--part=$part")
	# `script` gives Godot a terminal, so its output isn't buffered until the end.
	timeout -s KILL "${TOUR_TIMEOUT:-900}" script -qfc "/snap/bin/godot-4 ${args[*]}" "$log" > /dev/null
	local status=$?
	local errors=$(grep -a -c -E "SCRIPT ERROR|^ERROR|[^_]ERROR:" "$log")
	local done_line=$(grep -a -c -E "part done|tour done" "$log")
	echo "$part: $(( $(date +%s) - t0 ))s, exit $status, errors $errors$([ "$done_line" -eq 0 ] && echo ', DID NOT FINISH')" > ".tour/.result_$part"
}

for p in "${parts[@]}"; do
	run_part "$p" &
	sleep 1   # all starting at once, the desktop's DBus can fail to answer one of them
done
wait

echo "tour (${parts[*]}): $(( $(date +%s) - start ))s in all"
total=0
for p in "${parts[@]}"; do
	cat ".tour/.result_$p"
	rm -f ".tour/.result_$p"
	n=$(grep -a -c -E "SCRIPT ERROR|^ERROR|[^_]ERROR:" ".tour/tour_$p.log")
	total=$(( total + n ))
done
echo "errors: $total"
for p in "${parts[@]}"; do
	if grep -a -q -E "SCRIPT ERROR|ERROR:" ".tour/tour_$p.log"; then
		echo "--- $p"
		grep -a -E "SCRIPT ERROR|ERROR:" -A2 ".tour/tour_$p.log" | head -20
	fi
done
