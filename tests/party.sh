#!/bin/bash
# Plays the game with three connected copies on this computer. From the project folder: tests/party.sh path/to/godot [--lag]
# Each copy gets its own home folder, so your saves are left alone. --lag adds 120 ms of round trip and loses 3% of packets.
godot=${1:-godot}
dir=$(mktemp -d)
mkdir "$dir/meet"
if [ "$2" = --lag ]; then
	python3 tests/lag.py 25680 24680 60 20 3 & relay=$!
	through=--through=25680
fi
copies=()
for who in host ann bob; do
	mkdir "$dir/$who"
	HOME="$dir/$who" timeout 520 "$godot" --headless --path . -- --party --no-upnp --as=$who --meet="$dir/meet" $through > "$dir/$who.log" 2>&1 & copies+=($!)
done
wait "${copies[@]}"
[ -n "$relay" ] && kill $relay
grep -hE "FAIL|bitten|PARTY|SCRIPT ERROR|res://" "$dir"/*.log
echo "Logs: $dir"
[ "$(grep -h "all good" "$dir"/*.log | wc -l)" = 3 ]
