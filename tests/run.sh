#!/bin/sh
# Plays tests/ranks.lua with no window: run.sh [off]. "off" leaves the mod out, for comparison. PLAY is a btm-playtest.
set -eu
cd "$(dirname "$0")/.."
BTM=${BTM:-../btm} PLAY=${PLAY:-$HOME/.local/share/btm-lobby/versions/v0.5.1/btm-playtest}
export STORE=$PWD/work/store
mod=$(./build.sh | tail -1)
[ "${1:-}" = off ] && set -- || set -- --mod-set "$mod"
name=${LUA:-ranks}
mkdir -p work/director; cp "tests/$name.lua" work/director/main.lua
printf '{"format":1,"name":"Test","version":"1","requires":{"client_lua":1},"parts":[{"kind":"lua","digest":"","name":"main.lua","synced":false}]}' > work/director/mod.json
dir=$(uv run -q --no-project python -I "$BTM/tools/mod_store.py" --fix "$STORE" work/director)
printf "${CLICK:-1 shot\n}" > work/script.txt
timeout 100 "$PLAY" --game "${GAME:-$HOME/.rwe/Data}" --size 640x480 --scenario "tests/${SCENARIO:-ranks}.txt" --headless --script work/script.txt --shots work \
  --frames "${FRAMES:-400}" --mod-store "$STORE" "$@" --client-mod "$dir" 2>&1 | grep -vE "^frame|shot of"
