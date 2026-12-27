-- Says the health of the player's units just before each kill that brings a rank, and five ticks after.
local before, kills, due = {}, {}, {}
Client.on("frame", function()
  local u, t = View.units({"id", "own", "type", "health", "kills"}), Client.tick()
  for i = 1, u.n do if u.own[i] then
    local id, k = u.id[i], u.kills[i]
    if kills[id] and k > kills[id] and (k == 3 or k == 8 or k == 15) then due[id] = {t = t + 5, was = before[id]} end
    if due[id] and t >= due[id].t then Client.log(("%s at %d kills: health %d, then %d of %d"):format(UnitDefs[u.type[i]].name, k, due[id].was, u.health[i], UnitDefs[u.type[i]].health)) due[id] = nil end
    before[id], kills[id] = u.health[i], k
  end end
end)
