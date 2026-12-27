# Veterans

A mod for Total Annihilation, played with [btm](https://github.com/ozgb/btm) 0.5.1 or later: units earn ranks for their kills, shown as
chevrons, and a rank brings a better weapon that you can see.

You need your own copy of Total Annihilation, and everyone in a match needs the same version of the mod. It holds none of the game's files.

- With [btm-lobby](https://github.com/ozgb/btm-lobby): find "Veterans" under Mods and add it to the room.
- By hand: load the `mod/` folder as btm's [user guide](https://github.com/ozgb/btm/blob/v0.5.1/USER_GUIDE.md#loading-a-mod) says, with `--mod-set`.

| Rank | Kills | Buildings, for a construction unit | Bonus |
| --- | --- | --- | --- |
| Veteran | 3 | 5 | a better weapon, +8% armour, repairs itself; +12% build speed |
| Elite | 8 | 12 | a better one, +16% armour, +14% fire rate, repairs faster; +24% build speed |
| Heroic | 15 | 25 | the best, +24% armour, +32% fire rate, repairs fastest; +36% build speed |

A new rank also makes the unit whole again, but not a Commander. Rings and the rank's name show it, with a dink for your own. Point at a unit of yours with a rank to see what the rank gives it, in the bar at the bottom.

Damage of a shot, plain and at each rank:

| | Plain | Veteran | Elite | Heroic |
| --- | --- | --- | --- | --- |
| Thud, Hammer | 80, 85 | 110 | 200 | 360, a Guardian's |
| Bulldog, Reaper, artillery | 130 to 147 | 200 | 300 | 450 |
| Guardian, Punisher | 360, 320 | 450 | 650 | 1000, bursting as a Bertha's |
| Light laser tower | 60, red | 85, lime | 135, green | 220, blue |
| Heavy laser tower | 180, green | 250, pale green | 360, blue | 550, white and blue |
| Peewee, Flash | 8 | 12 | 18 | 28 |
| Rocko, Storm | 105, 100 | 150 | 240 | 400 |

`ladders.py` has them all. Range stays the unit's own. Torpedoes, bombs, flames, flak, vertical rockets, the D-gun and the biggest guns
(Annihilator, Bertha) have no better weapon: those units do +12, +24 and +36% damage. The ranks replace the game's own hidden bonus every 5 kills.

It goes with other mods. With [Factory roulette](https://github.com/HectorBailey/btm-factory-roulette), which needs to be 0.12.0 or later as older ones have these ranks themselves, load this one last: the bar then shows what was rolled and what the rank gives in turn.

## How it works

- `ranks.c` is the match's half. When a veteran's shot leaves its gun (btm's `ProjectileCreated`), a better weapon's shot is spawned in its
  place and gets its path, target and owner; then the unit's own ends. So the unit aims, and pays, as ever.
- `ladders.py` writes the weapons (`mod/weapons/veterans.tdf`, IDs the game doesn't use) and which takes the place of which.
- `dink.py` makes the sounds of a new rank.
- `panel.lua` draws the chevrons and the stats. It counts what builders finish by watching them, so helpers on one building may show a rank early.

`build.sh` needs LLVM 22, wasm-tools 1.262.0, uv, a btm checkout and a reader of the game's files that is only on the author's machine. `./play.sh --fullscreen`
builds the mod and starts btm. `tests/run.sh` plays a match with no window: `LUA=ladder SCENARIO=net` says each rank's weapon and hits,
`LUA=builder SCENARIO=builder FRAMES=24000` the build times. `LUA=heal SCENARIO=heal`, or `SCENARIO=commander`, the health before and after a new rank.
`tests/two_players.sh` looks for desyncs.
