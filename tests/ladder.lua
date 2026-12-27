-- Also says the unit's health every 10 seconds. Says which weapons' shots are in the air and what hits take, by the kills of the player's one armed unit.
local now, last, seen, hp, hits, shot, f = 0, -1, {}, {}, {}, nil, 0
local function tell(k)
  local a, b = {}, {}
  for w, n in pairs(seen) do a[#a + 1] = w end for l, n in pairs(hits) do b[#b + 1] = l .. "x" .. n end
  table.sort(a) table.sort(b) Client.log(("%d kills, then health %d: weapons %s; hits %s"):format(k, now or 0, table.concat(a, " "), table.concat(b, " "))) seen, hits = {}, {}
end
Client.on("frame", function()
  f = f + 1
  local u, me, best, d = View.units({"id", "own", "health", "x", "z", "kills"})
  for i = 1, u.n do if u.own[i] and (not me or u.kills[i] > u.kills[me]) then me = i end end
  if not me then return end
  UI.camera(u.x[me], u.z[me])
  local p = View.projectiles({"weapon"})
  for i = 1, p.n do seen[p.weapon[i]] = true end
  for i = 1, u.n do if not u.own[i] then
    local id = u.id[i]
    if hp[id] and u.health[i] < hp[id] then local l = hp[id] - u.health[i] hits[l] = (hits[l] or 0) + 1 end
    hp[id] = u.health[i]
    local e = (u.x[i] - u.x[me]) ^ 2 + (u.z[i] - u.z[me]) ^ 2
    if not d or e < d then d, best = e, i end
  end end
  if best and f % 30 == 10 and shot ~= u.id[best] then shot = u.id[best] Order.give({u.id[me]}, 3, u.x[best], 0, u.z[best], shot, false) end
  if Client.tick() % 300 == 0 then Client.log(("tick %d: %d kills, health %d"):format(Client.tick(), u.kills[me], u.health[me])) end
  now = u.health[me]
  if u.kills[me] ~= last then if last >= 0 then tell(last) end last = u.kills[me] end
end)
