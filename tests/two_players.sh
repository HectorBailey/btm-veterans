#!/bin/sh
# Two copies of btm play each other with no window, one gaining ranks. A desync shows in the logs.
set -eu
cd "$(dirname "$0")/.."
BTM=${BTM:-../btm} play=${PLAY:-$HOME/.local/share/btm-lobby/versions/v0.5.1/btm-playtest}
export STORE=${STORE:-$HOME/.local/share/btm/store}
mod=${WITH:+$WITH,}$(./build.sh | tail -1)
mkdir -p work/director; cp tests/ladder.lua work/director/main.lua
printf '{"format":1,"name":"Test","version":"1","requires":{"client_lua":1},"parts":[{"kind":"lua","digest":"","name":"main.lua","synced":false}]}' > work/director/mod.json
dir=$(uv run -q --no-project python -I "$BTM/tools/mod_store.py" --fix "$STORE" work/director)
echo "1 shot" > work/script.txt
n=$(mktemp -d work/net-XXXX); mkdir "$n/a" "$n/b"
common="--game ${GAME:-$HOME/.rwe/Data} --size 640x480 --headless --realtime --frames ${FRAMES:-800} --mod-store $STORE --mod-set $mod --client-mod $dir --script work/script.txt"
timeout 80 "$play" $common --host --lan --players 2 --scenario tests/net.txt --auto-start --name A --net-out "$n/a" --shots "$n/a" >"$n/a.log" 2>&1 </dev/null &
i=0; while [ ! -s "$n/a/invite.txt" ] && [ $i -lt 100 ]; do sleep .1; i=$((i + 1)); done
timeout 80 "$play" $common --join "$(tr -d ' \n' <"$n/a/invite.txt")" --name B --net-out "$n/b" --shots "$n/b" >"$n/b.log" 2>&1 </dev/null || echo "B ended with $?"
wait || echo "A ended with $?"
for p in a b; do echo "== $p"; grep -vE "^frame|shot of" "$n/$p.log" | tail -n 22 | cut -c1-200; ls "$n/$p"; done
