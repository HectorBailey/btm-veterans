-- Veterans, the player's half: chevrons over the units with a rank, and the rank of the one under the pointer in the bar at the bottom.
-- The match half (ranks.c) gives the bonuses; the two share the numbers and the list of construction units.
for i = 1, 65535 do
  local d = UnitDefs[i]
  if not d then break end
  if d.unitname:upper() == "RLROLL1" then return end  -- Factory roulette is loaded, and has these ranks itself
end

local KILLS_FOR, BUILT_FOR, RANKS = {3, 8, 15}, {5, 12, 25}, {"Veteran", "Elite", "Heroic"}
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

local function wipe(screenH)
  Draw.clip(578, screenH - 31, 640, screenH)
  Draw.image(bar, 129, screenH - 32)
  Draw.clip()
end

-- The rank of the unit under the pointer, at the right end of the bar, over the words that the game has there.
local function drawRank(state)
  local u = View.units({"id", "kills", "building"})
  for i = 1, u.n do
    if u.id[i] == state.hover and not u.building[i] then
      local rank, n, builds = rankOf(u.id[i], u.kills[i])
      if rank == 0 then return false end
      local y, words = state.screenH - 32, {RANKS[rank], ("%d %s"):format(n, builds and "built" or "kills")}
      wipe(state.screenH)
      for k, text in ipairs(words) do Draw.text(636 - consoleWidth(text), y + 4 + 13 * (k - 1), text, k == 1 and CREAM or GREY) end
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
    if not ui.hover then wipe(ui.screenH) end
    named = false
  end
end)
