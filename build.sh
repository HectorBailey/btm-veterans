#!/bin/sh
# Builds mod/ranks.wasm from ranks.c and puts the mod in btm's mod store. Prints the mod's digest.
# BTM is the btm checkout (its tools), LLVM and WASM_TOOLS the compiler and wasm-tools 1.262.0, STORE the mod store.
set -eu
cd "$(dirname "$0")"
BTM=${BTM:-../btm}
LLVM=${LLVM:-$HOME/.local/opt/llvm-22.1.8/bin}
[ -n "${WASM_TOOLS:-}" ] || WASM_TOOLS=$(find "$HOME/.local/opt/wasm-tools-1.262.0" -name wasm-tools -type f | head -1)
export WASM_TOOLS
STORE=${STORE:-$HOME/.local/share/btm/store}
mkdir -p work
uv run -q --no-project python ladders.py
uv run -q --no-project python dink.py
cat work/ladders.lua panel.lua > mod/ranks.lua
"$LLVM/clang" --target=wasm32-unknown-unknown -mcpu=mvp -msign-ext -mmutable-globals -O2 -fPIC -fvisibility=hidden -ffreestanding -fno-builtin -nostdlib \
  -Wall -Wextra -Werror -Wno-int-to-pointer-cast -Wno-pointer-to-int-cast -c ranks.c -o work/ranks.o
"$LLVM/wasm-ld" --experimental-pic -shared --no-entry --gc-sections --strip-all --export=on_frame --export=on_created --export=on_finished --export=on_damage --export=on_level --export=on_shot \
  --export=g_game --export=g_simGlobals --export=g_extTdf --export=g_blockBase --export=g_modRegion work/ranks.o -o work/linked.wasm
"$WASM_TOOLS" strip -a work/linked.wasm -o work/stripped.wasm
uv run -q --no-project python -I "$BTM/tools/wasm_nan.py" work/stripped.wasm -o work/nan.wasm
uv run -q --no-project python -I "$BTM/tools/wasm_fuel.py" work/nan.wasm -o mod/ranks.wasm
uv run -q --no-project python -I "$BTM/tools/wasm_nan.py" mod/ranks.wasm --check
uv run -q --no-project python -I "$BTM/tools/mod_store.py" --fix "$STORE" mod
