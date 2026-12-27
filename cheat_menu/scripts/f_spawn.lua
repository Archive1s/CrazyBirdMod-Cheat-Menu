-- Cheat menu, part 6: putting things into the level.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, spawn, random, num, on = CBM.alive, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi = math.cos, math.sin, math.pi
local p = Cheat.spawn
p:head("How things appear")
p:slider("sp_count", "How many", "", 1, 60, 1, 1)
p:choice("sp_shape", "Arranged as", "When there are several", { { "pile", "Pile" }, { "row", "Row" }, { "tower", "Tower" }, { "circle", "Circle" }, { "grid", "Square" }, { "pyramid", "Pyramid" }, { "wide", "All over the level" }, { "enemies", "One on each enemy" } })
p:choice("sp_move", "Movement", "What they do at first", { { "none", "None" }, { "throw", "Thrown at an enemy" }, { "up", "Thrown up" }, { "down", "Shot down" }, { "burst", "In all directions" }, { "roll", "To the right" } })
p:slider("sp_gap", "Distance", "Between them", 0.2, 2, 0.05, 0.45)
p:slider("sp_size", "Size", "", 0.3, 5, 0.1, 1)
p:slider("sp_life", "Seconds they stay", "0 is forever", 0, 60, 1, 0)
p:toggle("sp_held", "Hang in the air", "They don't fall")
p:toggle("sp_stay", "Menu stays open", "To put down several things")
-- Where piece number i of n goes.
local function place(shape, i, n, x, y, gap)
  if shape == "row" then return x + (i - (n + 1) / 2) * gap * U, y elseif shape == "tower" then return x, y - (i - 1) * gap * U
  elseif shape == "circle" then local a = i / n * 2 * pi; local r = math.max(gap, n * gap / (2 * pi)); return x + cos(a) * r * U, y + sin(a) * r * U
  elseif shape == "grid" then local w = math.ceil(math.sqrt(n)); return x + ((i - 1) % w - (w - 1) / 2) * gap * U, y - math.floor((i - 1) / w) * gap * U
  elseif shape == "pyramid" then
    local rows = 1; while rows * (rows + 1) / 2 < n do rows = rows + 1 end
    local k, w = i, rows
    while k > w do k, w = k - w, w - 1 end
    return x + (k - (w + 1) / 2) * gap * U, y - (rows - w) * gap * U
  elseif shape == "wide" then local x1, y1, x2 = CBM.screenBox(); return random(levelStartPosition.x + 1.5 * U, x2 - 0.5 * U), random(y1, y) end
  return x + random(-0.12, 0.12) * math.min(6, i - 1) * U, y - math.floor((i - 1) / 3) * gap * 0.6 * U
end
local function finish(o)
  if not o then return end
  if num("sp_size", 1) ~= 1 then o = CBM.resize(o, num("sp_size", 1)) or o end
  if on("sp_held") then CBM.hold(o, true) end
  local life = num("sp_life", 0)
  if life > 0 then CBM.after(life, function() if alive(o) then Cheat.vanish(o) end end) end
end
function Cheat.put(def, x, y)
  if not CBM.inLevel() then CBM.toast("Start a level first"); return end
  if not x then x, y = Cheat.spot() end
  local n, shape, move, gap = num("sp_count", 1), F.sp_shape or "pile", F.sp_move, num("sp_gap", 0.45)
  local spots = {}
  if shape == "enemies" then CBM.eachEnemy(function(e) for i = 1, n do spots[#spots + 1] = { e.x, e.y - 0.45 * i * U } end end) else for i = 1, n do spots[i] = { place(shape, i, n, x, y, gap) } end end
  for i = 1, math.min(150, #spots) do
    local q, vx, vy = spots[i], nil, nil
    if move == "throw" then local e = Cheat.anyEnemy(); if e then local dx, dy = Cheat.dir(q[1], q[2], e.x, e.y); vx, vy = dx * 4.5, dy * 4.5 end
    elseif move == "up" then vx, vy = random(-0.4, 0.4), -4.3 elseif move == "down" then vx, vy = 0, 4.6 elseif move == "roll" then vx, vy = 4, 0
    elseif move == "burst" then local a = random(0, 2 * pi); vx, vy = cos(a) * 3.5, sin(a) * 3.5 end
    CBM.later(function() finish(spawn(def, q[1], q[2], { vx = vx, vy = vy })) end)
  end
end
local function row(page, def, name) page:put({ kind = "spawn", name = name, run = function() if not on("sp_stay") then CBM.menu.close() end Cheat.put(def) end }) end
p:head("Everything there is")
for _, g in ipairs(CBM.pieces) do local q = p:sub(g.name, #g.list .. " different ones"); for _, x in ipairs(g.list) do row(q, x[1], x[2]) end end
local q = p:sub("Birds and pigs", "All " .. #CBM.birdList .. " of them")
for _, b in ipairs(CBM.birdList) do row(q, b.def, b.name) end
q = p:sub("Buildings", "They stand on the ground below the mouse or in front of the menu")
for _, b in ipairs(CBM.config.buildings) do q:action("build_" .. b.id, b.name, "Stands on the ground", function() local x = Cheat.spot(); for i = 1, math.min(8, num("sp_count", 1)) do CBM.build(b.id, x + (i - 1) * 2.6 * U, 0) end end) end
q = p:sub("Effects", "Sparks, smoke and stars. Nothing gets hurt")
q:slider("fx_amount", "How much", "", 1, 40, 1, 8)
q:live(function(page)
  if page.made then return page.made end
  local l = {}
  for n in pairs(particleTable and particleTable.particles or {}) do l[#l + 1] = n end
  if #l == 0 then return {} end
  table.sort(l)
  page.made = {}
  for i, n in ipairs(l) do page.made[i] = { kind = "spawn", name = (string.gsub(string.gsub(n, "_", " "), "(%l)(%u)", "%1 %2")), run = function() local x, y = Cheat.spot(); CBM.loadParticlePictures(n); CBM.particles(n, x, y, num("fx_amount", 8)) end } end
  return page.made
end)
