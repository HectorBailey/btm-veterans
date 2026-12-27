-- Made from ladders.py: by a weapon's ID, its damage and that of the ones which take its place at each rank. For a missile, that to aircraft.
local DAMAGE = {
  [16] = {[0] = 8, 12, 18, 28},
  [18] = {[0] = 11, 18, 18, 28},
  [20] = {[0] = 60, 85, 135, 220},
  [21] = {[0] = 70, 85, 135, 220},
  [26] = {[0] = 180, 250, 360, 540},
  [38] = {[0] = 97, 130, 190, 280},
  [40] = {[0] = 310, 450, 650, 1000},
  [44] = {[0] = 295, 450, 650, 1000},
  [46] = {[0] = 55, 75, 110, 200},
  [47] = {[0] = 140, 135, 220, 360},
  [48] = {[0] = 200, 250, 360, 550},
  [49] = {[0] = 195, 250, 360, 550},
  [50] = {[0] = 50, 75, 110, 200},
  [51] = {[0] = 50, 75, 110, 200},
  [52] = {[0] = 112, 200, 300, 450},
  [53] = {[0] = 127, 200, 300, 450},
  [54] = {[0] = 85, 110, 200, 360},
  [55] = {[0] = 80, 110, 200, 360},
  [56] = {[0] = 147, 200, 300, 450},
  [57] = {[0] = 143, 200, 300, 450},
  [58] = {[0] = 130, 200, 300, 450},
  [59] = {[0] = 140, 200, 300, 450},
  [60] = {[0] = 120, 220, 400, 600},
  [62] = {[0] = 196, 300, 450, 650},
  [64] = {[0] = 165, 300, 450, 650},
  [65] = {[0] = 180, 300, 450, 650},
  [66] = {[0] = 208, 300, 450, 650},
  [67] = {[0] = 220, 300, 450, 650},
  [68] = {[0] = 260, 300, 450, 650},
  [69] = {[0] = 270, 300, 450, 650},
  [70] = {[0] = 360, 450, 650, 1000},
  [71] = {[0] = 320, 450, 650, 1000},
  [75] = {[0] = 140, 130, 190, 280},
  [76] = {[0] = 140, 130, 190, 280},
  [77] = {[0] = 108, 190, 280, 400},
  [78] = {[0] = 108, 190, 280, 400},
  [80] = {[0] = 60, 85, 135, 220},
  [81] = {[0] = 60, 85, 135, 220},
  [82] = {[0] = 30, 55, 90, 150},
  [83] = {[0] = 40, 55, 90, 150},
  [85] = {[0] = 44, 55, 90, 150},
  [88] = {[0] = 30, 55, 90, 150},
  [89] = {[0] = 13, 15, 25, 40},
  [90] = {[0] = 10, 15, 25, 40},
  [91] = {[0] = 180, 250, 360, 550},
  [92] = {[0] = 180, 250, 360, 550},
  [93] = {[0] = 180, 250, 360, 550},
  [94] = {[0] = 220, 250, 360, 550},
  [95] = {[0] = 130, 130, 190, 280},
  [96] = {[0] = 140, 130, 190, 280},
  [97] = {[0] = 140, 130, 190, 280},
  [98] = {[0] = 130, 130, 190, 280},
  [100] = {[0] = 83, 130, 190, 280},
  [101] = {[0] = 80, 130, 190, 280},
  [102] = {[0] = 111, 190, 280, 400},
  [103] = {[0] = 108, 190, 280, 400},
  [104] = {[0] = 90, 130, 190, 280},
  [105] = {[0] = 92, 130, 190, 280},
  [106] = {[0] = 97, 130, 190, 280},
  [107] = {[0] = 95, 130, 190, 280},
  [108] = {[0] = 130, 130, 190, 280},
  [109] = {[0] = 136, 130, 190, 280},
  [111] = {[0] = 8, 15, 25, 40},
  [112] = {[0] = 150, 190, 280, 400},
  [113] = {[0] = 155, 190, 280, 400},
  [114] = {[0] = 155, 190, 280, 400},
  [115] = {[0] = 150, 190, 280, 400},
  [120] = {[0] = 105, 150, 240, 400},
  [121] = {[0] = 100, 150, 240, 400},
  [135] = {[0] = 125, 150, 240, 400},
  [136] = {[0] = 125, 150, 240, 400},
  [148] = {[0] = 95, 130, 190, 280},
  [150] = {[0] = 480, 600, 600, 900},
  [153] = {[0] = 80, 130, 220, 400},
  [154] = {[0] = 85, 110, 200, 360},
  [156] = {[0] = 60, 85, 135, 220},
  [159] = {[0] = 80, 110, 200, 360},
  [161] = {[0] = 47, 55, 90, 150},
  [171] = {[0] = 12, 18, 18, 28},
  [172] = {[0] = 180, 300, 450, 650},
  [174] = {[0] = 290, 360, 550, 800},
  [176] = {[0] = 60, 75, 110, 200},
  [178] = {[0] = 108, 190, 280, 400},
  [179] = {[0] = 108, 190, 280, 400},
  [190] = {[0] = 320, 400, 600, 900},
  [192] = {[0] = 90, 135, 220, 360},
  [195] = {[0] = 45, 55, 90, 150},
  [196] = {[0] = 105, 130, 190, 280},
  [198] = {[0] = 40, 55, 90, 150},
  [199] = {[0] = 97, 130, 190, 280},
}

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
local GREY, WHITE, GOLD, CREAM, DARK = 83, 255, nearest({255, 200, 40}), nearest({232, 226, 176}), nearest({20, 22, 14})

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

local function chevrons(x, y, rank, color)
  for r = 0, rank - 1 do
    local top = y - r * 4
    for i = 0, 4 do
      for _, at in ipairs({x - 1 - i, x + i}) do Draw.rect(at, top + i - 1, at + 1, top + i + 3, DARK) end
    end
    for i = 0, 3 do
      for _, at in ipairs({x - 1 - i, x + i}) do Draw.rect(at, top + i, at + 1, top + i + 2, color or CREAM) end
    end
  end
end

-- ---- a new rank: rings run out from under the unit, its rank rises over it, its chevrons blink, and one of the player's own makes a dink

local RINGS_MS, WORD_MS, BLINK_MS = 900, 2000, 120
local ranks, risen = {}, {}  -- by unit in sight: its rank in the last frame, and when it got a new one

-- Only a unit that was in sight before: one that comes into sight with a rank has had it for a while.
local function watch_ranks(u)
  local now, time, best, at = {}, Client.time(), 0, nil
  for i = 1, u.n do
    local id = u.id[i]
    now[id] = u.building[i] and 0 or rankOf(id, u.kills[i])
    if ranks[id] and now[id] > ranks[id] then
      risen[id] = time
      if u.own[i] and now[id] > best then best, at = now[id], i end
    end
  end
  if at then Client.sound(("veterans/dink%d.wav"):format(best), 0.7, u.x[at], u.z[at]) end  -- one, however many rise at once
  for id, at in pairs(risen) do
    if not now[id] or now[id] == 0 or time - at >= WORD_MS then risen[id] = nil end
  end
  ranks = now
end

Client.on("drawground", function()
  if not next(risen) then return end
  local u, time = View.units({"id", "type", "x", "y", "z"}), Client.time()
  for i = 1, u.n do
    local since = risen[u.id[i]] and time - risen[u.id[i]]
    local x, y = UI.toScreen(u.x[i], u.y[i], u.z[i])
    if since and since < RINGS_MS and x then
      local d = UnitDefs[u.type[i]]
      local from = 8 * math.max(d.footprintX, d.footprintZ)
      for ring = 0, 2 do
        local part = (since - ring * 150) / (RINGS_MS - 300)
        if part >= 0 and part <= 1 then
          local r = math.floor(from + 44 * part)
          Draw.circle(math.floor(x), math.floor(y), r, ring == 0 and WHITE or GOLD)
          Draw.circle(math.floor(x), math.floor(y), r + 1, GOLD)
        end
      end
    end
  end
end)

local function drawRisen(x, y, rank, since)
  local text = RANKS[rank]
  local left, top = x - consoleWidth(text) // 2, y - 18 - 22 * math.min(since, 1200) // 1200
  for _, by in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do Draw.text(left + by[1], top + by[2], text, DARK) end
  Draw.text(left, top, text, since < 1200 and since // BLINK_MS % 2 == 0 and WHITE or GOLD)
end

-- Over the units, at the corner of the ground each stands on.
Client.on("draw", function()
  local u = View.units({"id", "type", "own", "x", "y", "z", "kills", "building"})
  watch_builders(u)
  watch_ranks(u)
  local time = Client.time()
  for i = 1, u.n do
    local rank = u.building[i] and 0 or rankOf(u.id[i], u.kills[i])
    if rank > 0 then
      local x, y = UI.toScreen(u.x[i], u.y[i], u.z[i])
      local d, since = UnitDefs[u.type[i]], risen[u.id[i]] and time - risen[u.id[i]]
      if x then chevrons(math.floor(x) + 8 * d.footprintX, math.floor(y) - 8 * d.footprintZ, rank, since and since // BLINK_MS % 2 == 0 and WHITE) end
      if x and since then drawRisen(math.floor(x), math.floor(y) - 8 * d.footprintZ, rank, since) end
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
