#!/bin/sh
# Builds the mod and starts btm with it. Everything else goes to btm-playtest: ./play.sh --fullscreen
# GAME is the game directory, PLAY a btm-playtest, and WITH more match mods by digest, separated by commas.
set -eu
cd "$(dirname "$0")"
mod=$(./build.sh | tail -1)
exec "${PLAY:-$HOME/.local/share/btm-lobby/versions/v0.5.1/btm-playtest}" --game "${GAME:-$HOME/.rwe/Data}" --mod-set "$mod${WITH:+,$WITH}" "$@"
