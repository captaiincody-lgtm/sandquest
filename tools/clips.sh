#!/bin/bash
# Films the class clips on the New Game and Class Advancement screens into assets/clips. Run it from the project folder after the art changes:
#   tools/clips.sh path/to/godot     (needs ffmpeg; on a machine with no screen, put xvfb-run -a in front)
godot=${1:-godot}
dir=$(mktemp -d)
mkdir -p assets/clips
for c in ${2:-fighter ranger thief magician pirate knight spearman berserker crossbowman bowman longbowman rogue ninja stalker blaze_mage blitz_mage cleric brawler gunslinger bomber}; do
	HOME="$dir" XDG_DATA_HOME="$dir" timeout 1800 "$godot" --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 832x468 --fixed-fps 60 --write-movie "$dir/$c.avi" -- --clips --class=$c > "$dir/$c.log" 2>&1
	[ -s "$dir/$c.avi" ] || { echo "$c did not film"; cat "$dir/$c.log"; continue; }
	from=$(grep -oP 'ACTION at frame \K\d+' "$dir/$c.log")
	ffmpeg -y -loglevel error -ss "$(python3 -c "print($from / 60)")" -i "$dir/$c.avi" -an -r 30 -vf scale=384:216:flags=area -c:v libtheora -q:v 5 "assets/clips/$c.ogv" && rm -f "$dir/$c.avi" && ls -la "assets/clips/$c.ogv"
done
rm -rf "$dir"
