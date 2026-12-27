-- A Bulldog kills a line of unarmed construction Kbots; says what each of its shots takes as its kills go up.
local f, last, hp, hits, shot = 0, -1, {}, {}, nil
Client.on("frame", function()
  f = f + 1
  local u = View.units({"id", "type", "own", "health", "x", "z", "kills"})
  local me, best, d
  for i = 1, u.n do if u.own[i] and UnitDefs[u.type[i]].unitname:upper() == "ARMBULL" then me = i end end
  if not me then return end
  local k = u.kills[me]
  UI.camera(u.x[me], u.z[me])
  for i = 1, u.n do if not u.own[i] and UnitDefs[u.type[i]].unitname:upper() == "CORCK" then
    local id = u.id[i]
    if hp[id] and u.health[i] < hp[id] then local q = hits[k] or {n = 0, t0 = f, by = {}} hits[k] = q local l = hp[id] - u.health[i] q.by[l] = (q.by[l] or 0) + 1 q.n = q.n + 1 q.t1 = f end
    hp[id] = u.health[i]
    local e = (u.x[i] - u.x[me]) ^ 2 + (u.z[i] - u.z[me]) ^ 2
    if not d or e < d then d, best = e, i end
  end end
  if best and (f % 60 == 10) and shot ~= u.id[best] then shot = u.id[best] Order.give({u.id[me]}, 3, u.x[best], 0, u.z[best], shot, false) end
  if k ~= last then
    local q = hits[last] if q then local s = {} for l, n in pairs(q.by) do s[#s + 1] = l .. "x" .. n end table.sort(s) Client.log(("at %d kills: hits of %s, one in %.1f ticks"):format(last, table.concat(s, " "), (q.t1 - q.t0) / math.max(q.n - 1, 1))) end
    last = k
  end
end)
