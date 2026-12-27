-- A construction Kbot builds one wind generator after another; says how many ticks each takes, from when it is begun.
local wind, site, begun, n, asked = nil, 0, {}, 0, -1
for i = 1, 65535 do if not UnitDefs[i] then break end if UnitDefs[i].unitname:upper() == "ARMWIN" then wind = i end end
Client.on("frame", function()
  local u, me, busy, t = View.units({"id", "type", "own", "x", "z", "building"}), nil, false, Client.tick()
  for i = 1, u.n do
    if u.own[i] and UnitDefs[u.type[i]].unitname:upper() == "ARMCK" then me = u.id[i] UI.camera(u.x[i], u.z[i]) end
    if u.type[i] == wind then
      if u.building[i] then busy = true begun[u.id[i]] = begun[u.id[i]] or t
      elseif begun[u.id[i]] then n = n + 1 Client.log(("%d built, this one in %d ticks"):format(n, t - begun[u.id[i]])) begun[u.id[i]] = nil end
    end
  end
  if me and not busy and n ~= asked and t % 30 == 5 then
    while site < 120 do
      site = site + 1
      if Order.build({me}, wind, 14 + 4 * (site % 9), 24 + 4 * (site // 9), false) then asked = n break end
    end
  end
end)
