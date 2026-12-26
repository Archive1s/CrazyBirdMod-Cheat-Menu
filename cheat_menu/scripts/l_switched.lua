-- Cheat menu, part 12: what is switched on, favourites, keys and how the menu behaves.
local Cheat = Cheat
local p = Cheat.switched
p:action("all_off", "Everything back to normal", "Switches off every cheat", CBM.resetAll, true)
p:toggle("menu_live", "Game goes on behind the menu", "Otherwise it waits", function() CBM.menu.pause() end)
p:toggle("remember_cheats", "Remember cheats", "They are still on when you start the game again")
CBM.rows.menu_live.stays, CBM.rows.remember_cheats.stays = true, true
p.labels = true
p:live(function()
  local rows, l = {}, {}
  local store = CBM.guard("favourites", CBM.menu.memory) or { fav = {}, keys = {} }
  if #store.fav > 0 then rows[1] = { header = "Favourites" }; for _, id in ipairs(store.fav) do if CBM.rows[id] then rows[#rows + 1] = CBM.rows[id] end end end
  if #store.keys > 0 then rows[#rows + 1] = { header = "On keys" }; for _, k in ipairs(store.keys) do if CBM.rows[k.id] then rows[#rows + 1] = CBM.rows[k.id] end end end
  for id, r in pairs(CBM.rows) do if CBM.isChanged(r) and not r.stays then l[#l + 1] = r end end
  table.sort(l, function(a, b) return (a.name or "") < (b.name or "") end)
  rows[#rows + 1] = { header = #l == 0 and "Nothing is switched on" or #l == 1 and "One cheat is on" or #l .. " cheats are on" }
  for _, r in ipairs(l) do rows[#rows + 1] = r end
  return rows
end)
CBM.log("cheat menu: " .. CBM.countCheats() .. " cheats")
