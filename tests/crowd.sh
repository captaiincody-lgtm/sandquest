#!/bin/bash
# Nine connected copies on this computer: a full party of eight, and one who doesn't fit. From the project folder: tests/crowd.sh path/to/godot
godot=${1:-godot}
dir=$(mktemp -d)
mkdir "$dir/meet"
for who in 0 1 2 3 4 5 6 7 8; do
	mkdir "$dir/$who"
	HOME="$dir/$who" timeout 400 "$godot" --headless --path . -- --crowd --no-upnp --as=$who --meet="$dir/meet" > "$dir/$who.log" 2>&1 &
done
wait
grep -hE "FAIL|CROWD|sends|SCRIPT ERROR|res://" "$dir"/*.log
echo "Logs: $dir"
[ "$(grep -h "all good" "$dir"/*.log | wc -l)" = 9 ]
