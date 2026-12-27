-- Veterans, the player's half: chevrons over the units with a rank, the rank of the one under the pointer in the bar at the bottom,
-- and there too what its rank gives it, when it is the player's own. build.sh puts DAMAGE, from ladders.py, above this.
-- The match half (ranks.c) gives the bonuses; the two share the numbers and the list of construction units.
local KILLS_FOR, BUILT_FOR, RANKS = {3, 8, 15}, {5, 12, 25}, {"Veteran", "Elite", "Heroic"}
local RANK_DAMAGE, RANK_ARMOUR, RANK_RATE, RANK_REPAIR, RANK_BUILDING = {12, 24, 36}, {8, 16, 24}, {0, 14, 32}, {20, 35, 50}, {12, 24, 36}
local BUILDER = {}
for name in ("CK CV CA CS CH CSA ACK ACV ACA ACSUB"):gmatch("%u+") do BUILDER["ARM" .. name], BUILDER["COR" .. name] = true, true end

local palette = Client.file("palettes/palette.pal")
local function nearest(rgb)
  local best, found = math.huge, 255
  for i = 1, 255 do
    local r, g, b = palette:byte(4 * i + 1, 4 * i + 3)
    local d = (r - rgb[1]) ^ 2 + (g - rgb[2]) ^ 2 + (b - rgb[3]) ^ 2
    if d < best then best, found = d, i end
  end
  return found
end
local GREY, CREAM, DARK = 83, nearest({232, 226, 176}), nearest({20, 22, 14})

-- The panel font, which Draw.text writes in.
local console = Client.file("fonts/console.fnt")
local function consoleWidth(text)
  local w = 0
  for i = 1, #text do
    local at = string.unpack("<I2", console, 5 + 2 * text:byte(i))
    w = w + (at > 0 and console:byte(at + 1) or 0)
  end
  return w
end

local bars = {ARM = Image.gaf("anims/armint.gaf", "PANELBOT", 0), COR = Image.gaf("anims/corint.gaf", "PANELBOT", 0)}
local bar = bars.ARM  -- the player's side's, once it is known

local built, working = {}, {}  -- by a builder of the player's: how many it has been seen to finish, and what it was building when last seen

local function rankOf(id, kills)
  local n, need, rank = built[id] or kills, built[id] and BUILT_FOR or KILLS_FOR, 0
  while need[rank + 1] and n >= need[rank + 1] do rank = rank + 1 end
  return rank, n, need == BUILT_FOR
end

-- What the player's own builders finish is seen by looking: what one was at is no longer being built.
local function watch_builders(u)
  local building, mine = {}, {}
  for i = 1, u.n do
    building[u.id[i]] = u.building[i]
    if u.own[i] then
      local d = UnitDefs[u.type[i]]
      bar = bars[d.unitname:upper():sub(1, 3)] or bar
      if BUILDER[d.unitname:upper()] and not u.building[i] then mine[u.id[i]] = true end
    end
  end
  -- a unit number is used again
  for id in pairs(built) do if not mine[id] then built[id] = nil end end
  for id in pairs(working) do if not mine[id] then working[id] = nil end end
  for id in pairs(mine) do
    local o = View.orders(id, {"target"})
    local now = o.n > 0 and o.target[1] or 0
    local was = working[id]
    if was and building[was] == false then built[id], working[id], was = (built[id] or 0) + 1, nil, nil end
    if building[now] then working[id] = now elseif was and was ~= now then working[id] = nil end
  end
end

local function chevrons(x, y, rank)
  for r = 0, rank - 1 do
    local top = y - r * 4
    for i = 0, 4 do
      for _, at in ipairs({x - 1 - i, x + i}) do Draw.rect(at, top + i - 1, at + 1, top + i + 3, DARK) end
    end
    for i = 0, 3 do
      for _, at in ipairs({x - 1 - i, x + i}) do Draw.rect(at, top + i, at + 1, top + i + 2, CREAM) end
    end
  end
end

-- Over the units, at the corner of the ground each stands on.
Client.on("draw", function()
  local u = View.units({"id", "type", "own", "x", "y", "z", "kills", "building"})
  watch_builders(u)
  for i = 1, u.n do
    local rank = u.building[i] and 0 or rankOf(u.id[i], u.kills[i])
    if rank > 0 then
      local x, y = UI.toScreen(u.x[i], u.y[i], u.z[i])
      local d = UnitDefs[u.type[i]]
      if x then chevrons(math.floor(x) + 8 * d.footprintX, math.floor(y) - 8 * d.footprintZ, rank) end
    end
  end
end)

local ROULETTE, TURN_MS = false, 2000  -- Factory roulette has what was rolled in the same place of the bar, so the two take turns
for i = 1, 65535 do
  local d = UnitDefs[i]
  if not d then break end
  if d.unitname:upper() == "RLROLL1" then ROULETTE = true end
end

-- Clears a part of the bar at the bottom.
local function wipe(screenH, x1, y1, x2)
  Draw.clip(x1, screenH - 32 + y1, x2, screenH)
  Draw.image(bar, 129, screenH - 32)
  Draw.clip()
end
local function wipeAll(screenH)
  wipe(screenH, 196, 18, 308)
  wipe(screenH, 472, 1, 640)
end

-- What its rank gives one of the player's units, in three lines.
local function linesOf(d, rank, builds)
  local first, second = "Build speed +" .. RANK_BUILDING[rank] .. "%", "Armour +" .. RANK_ARMOUR[rank] .. "%"
  if not builds then
    local now, was, told = {}, {}, {}
    for _, w in ipairs(d.weapons) do
      if DAMAGE[w] and not told[w] then told[w], now[#now + 1], was[#was + 1] = true, DAMAGE[w][rank], DAMAGE[w][0] end
    end
    first = now[1] and ("Damage %s, was %s"):format(table.concat(now, "/"), table.concat(was, "/")) or #d.weapons > 0 and "Damage +" .. RANK_DAMAGE[rank] .. "%" or ""
    if RANK_RATE[rank] > 0 and #d.weapons > 0 then second = "Rate +" .. RANK_RATE[rank] .. "%  " .. second end
  end
  local need = (builds and BUILT_FOR or KILLS_FOR)[rank + 1]
  local third = ("Repairs %d/s"):format(math.max(1, RANK_REPAIR[rank] * d.health // 4500))
  return {first, second, need and ("%s  %s at %d"):format(third, RANKS[rank + 1], need) or third}
end

-- The unit under the pointer, when it has a rank. One of the player's has the rank under its name, over the game's own word for it, and what
-- the rank gives at the right of the bar. Another's has only the rank, at the right end.
local function drawRank(ui)
  local u = View.units({"id", "type", "own", "kills", "building"})
  for i = 1, u.n do
    if u.id[i] == ui.hover and not u.building[i] then
      local rank, n, builds = rankOf(u.id[i], u.kills[i])
      if rank == 0 then return false end
      local y, count = ui.screenH - 32, ("%d %s"):format(n, builds and "built" or "kills")
      if u.own[i] then
        wipe(ui.screenH, 196, 18, 308)
        local text = count .. " - " .. RANKS[rank]
        Draw.text(245 - consoleWidth(text) // 2, y + 19, text, CREAM)
        if not ROULETTE or Client.time() // TURN_MS % 2 == 0 then
          wipe(ui.screenH, 472, 1, 640)
          for k, line in ipairs(linesOf(UnitDefs[u.type[i]], rank, builds)) do Draw.text(477, y + ({0, 10, 19})[k], line, GREY) end
        end
      else
        wipe(ui.screenH, 578, 1, 640)
        for k, text in ipairs({RANKS[rank], count}) do Draw.text(636 - consoleWidth(text), y + 4 + 13 * (k - 1), text, k == 1 and CREAM or GREY) end
      end
      return true
    end
  end
  return false
end

local named = false  -- whether the bar had words of ours in the last frame

Client.on("drawscreen", function()
  local ui = UI.state()
  if (ui.screenX or ui.pointerX) < 128 then return end  -- the build panel, whose words are the game's
  if ui.hover and drawRank(ui) then
    named = true
  elseif named then
    -- the game wiped its own words before ours were drawn a last time
    if not ui.hover then wipeAll(ui.screenH) end
    named = false
  end
end)
