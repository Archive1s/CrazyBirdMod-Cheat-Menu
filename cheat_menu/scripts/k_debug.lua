-- Cheat menu, part 11: seeing how the game works, the object editor and the game's own numbers.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, push, spawn, random, num, on = CBM.alive, CBM.push, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi, format = math.cos, math.sin, math.pi, string.format
local p = Cheat.debug
local shows = p:sub("Show on every object", "Names, health, speed, weight, joints and more")
local screen_ = p:sub("Show on the screen", "Coordinates, ruler, grid, frame times, event list")
local editor = p:sub("Object editor", "Pick one thing and change everything about it")
local values = p:sub("Numbers of the game", "Springs, friction, camera, damage")
p:head("Quick look")
p:tools("Display", { cinema_bars = 1, tint_strength = 1, tint_red = 1, tint_green = 1, tint_blue = 1, shake_amount = 1, particle_amount = 1 })

---------------------------------------------------------------- on every object
local function everything(fn) for _, o in pairs(objects.world) do if o.x and o.definition then fn(o) end end end
local function moving(o) return (o.density or 0) > 0 end
shows:choice("dbg_of", "Text for", "", { { "mouse", "What is near the mouse" }, { "goals", "Enemies only" }, { "loose", "Everything that can move" }, { "all", "Everything" } })
shows:choice("dbg_lines_of", "Lines for", "", { { "loose", "Everything that can move" }, { "goals", "Enemies only" }, { "mouse", "What is near the mouse" }, { "all", "Everything" } })
shows:slider("dbg_text", "Size of the text", "", 0.2, 0.8, 0.05, 0.32)
local function sensor(o) local d = blockTable.blocks[o.definition]; return d and (d.material == "sensor" or d.sensor or d.isSensor) or o.isSensor end
local function chosen(fn, w)
  local mx, my = CBM.cursorWorld()
  everything(function(o) if w == "all" or w == "loose" and moving(o) or w == "goals" and o.levelGoal or w == "mouse" and (o.x - mx) ^ 2 + (o.y - my) ^ 2 < 1.2 * U * U then fn(o) end end)
end
-- Several lines of text can be on at the same time. They are written below each other.
local lines = {}
local function show(id, name, about, fn) lines[#lines + 1] = { "dbg_" .. id, fn }; shows:toggle("dbg_" .. id, name, about) end
local function draws(id, name, about, fn) shows:toggle("dbg_" .. id, name, about, { draw = function() chosen(fn, F.dbg_lines_of or "loose") end }) end
shows:head("Text")
show("name", "Name", "", function(o) return CBM.nameOf(o.definition) end)
show("def", "Name in the game files", "", function(o) return o.definition end)
show("id", "Name in this level", "", function(o) return o.name end)
show("health", "Health", "Now and at the start", function(o) return type(o.strength) == "number" and format("%.0f / %.0f", o.strength, Cheat.full(o)) end)
show("armour", "Armour", "", function(o) return type(o.defence) == "number" and format("Armour %.1f", o.defence) end)
show("mass", "Weight", "", function(o) return o.mass and format("%.2f kg", o.mass) end)
show("material", "Material", "", function(o) return Cheat.material(o) end)
show("speed", "Speed", "", function(o) return format("%.1f", Cheat.speed(o)) end)
show("angle", "Angle", "Degrees", function(o) return format("%.0f", (o.angle or 0) / pi * 180) end)
show("place", "Place", "", function(o) return format("%.2f, %.2f", o.x / U, o.y / U) end)
show("size", "Size", "", function(o) local w, h = CBM.halves(o); return CBM.radius(o) and format("Radius %.2f", w / U) or w > 0 and format("%.2f x %.2f", w * 2 / U, h * 2 / U) end)
show("grip", "Grip and bounce", "", function(o) local d = blockTable.blocks[o.definition] or {}; return format("%.2f, %.2f", o.friction or d.friction or 0, o.restitution or d.restitution or 0) end)
show("mind", "Behaviours", "Those of mods and cheats", function(o) local l, s = CBM.state.minds and CBM.state.minds[o.name], {}; for _, x in ipairs(l or {}) do s[#s + 1] = x.b.name end return #s > 0 and table.concat(s, ", ") end)
shows:toggle("dbg_lines", "All of these at once", "Name, health, weight and speed", function(v) for _, id in ipairs({ "dbg_name", "dbg_health", "dbg_mass", "dbg_speed" }) do CBM.setRow(CBM.rows[id], v) end end)
CBM.on("draw", function()
  if not CBM.inLevel() then return end
  local on_ = {}
  for _, l in ipairs(lines) do if on(l[1]) then on_[#on_ + 1] = l[2] end end
  if #on_ == 0 then return end
  local size = num("dbg_text", 0.32)
  chosen(function(o)
    local x, y = physicsToScreenTransform(o.x, o.y)
    if x < 0 or y < 0 or x > screenWidth or y > screenHeight then return end
    for _, fn in ipairs(on_) do local s = CBM.guard("text", fn, o); if s then CBM.text(s, x, y, size, "HCENTER"); y = y + size * screenHeight * 0.075 end end
  end, F.dbg_of or "mouse")
end)
shows:head("Lines")
draws("shape", "Real shape", "The outline the game calculates with", function(o) CBM.outline(o, 2, 90, 220, 255, 230) end)
draws("arrow", "Speed as an arrow", "", function(o) local vx, vy = CBM.velocity(o); if vx * vx + vy * vy > 0.01 then local x, y = o.x + vx * 0.25 * U, o.y + vy * 0.25 * U; CBM.line(o.x, o.y, x, y, 5, 255, 230, 60); CBM.ring(x, y, 0.03, 5, 255, 230, 60) end end)
draws("middle", "Middle", "A cross at the centre", function(o) CBM.line(o.x - 0.05 * U, o.y, o.x + 0.05 * U, o.y, 2, 255, 80, 80); CBM.line(o.x, o.y - 0.05 * U, o.x, o.y + 0.05 * U, 2, 255, 80, 80) end)
draws("axis", "Direction", "Red is its right, green its top", function(o) local a = o.angle or 0; CBM.line(o.x, o.y, o.x + cos(a) * 0.2 * U, o.y + sin(a) * 0.2 * U, 3, 255, 70, 70); CBM.line(o.x, o.y, o.x + sin(a) * 0.2 * U, o.y - cos(a) * 0.2 * U, 3, 80, 255, 80) end)
draws("damage", "Damage as a colour", "Green is healthy, red is nearly gone", function(o) if type(o.strength) == "number" then local f = math.max(0, math.min(1, o.strength / math.max(0.01, Cheat.full(o)))); CBM.outline(o, 5, 255 * math.min(1, 2 - 2 * f), 255 * math.min(1, 2 * f), 40, 230) end end)
draws("touch", "Neighbours", "Lines between things that are close", function(o) if (Cheat.near_ or 0) < 400 then CBM.near(o.x, o.y, 0.5, function(q) if q ~= o and q.name > o.name then CBM.line(o.x, o.y, q.x, q.y, 1, 255, 255, 255, 120) end end) end end)
draws("fall", "Where it will be", "In half a second, if nothing is in the way", function(o) local vx, vy = CBM.velocity(o); if vx * vx + vy * vy > 0.05 then CBM.ring(o.x + vx * 0.5 * U, o.y + (vy * 0.5 + CBM.gravity() * 0.125) * U, (CBM.radius(o) or 0.12 * U) / U, 2, 255, 160, 255, 170) end end)
shows:toggle("dbg_static", "Platforms", "Outlines of everything that can't move", { draw = function() everything(function(o) if not moving(o) and not sensor(o) then CBM.outline(o, 3, 120, 255, 160, 230) end end) end })
shows:toggle("dbg_sensor", "Invisible zones", "Water, wind, gravity and other regions", { draw = function() everything(function(o) if sensor(o) then CBM.outline(o, 3, 255, 140, 255, 230); if not string.find(o.definition, "SENSOR_PIG") then CBM.label(CBM.nameOf(o.definition), o.x, o.y, 0.3) end end end) end })
shows:toggle("dbg_joints", "Joints", "Ropes, hinges, springs and glue", { draw = function() for _, j in pairs(objects.joints or {}) do local a, b = objects.world[j.end1], objects.world[j.end2]; if a and b and a.x and b.x then CBM.line(a.x, a.y, b.x, b.y, 3, 255, 180, 60); CBM.ring(a.x, a.y, 0.04, 2, 255, 180, 60); CBM.ring(b.x, b.y, 0.04, 2, 255, 180, 60) end end end })
shows:toggle("dbg_asleep", "What is asleep", "The game's own view: things at rest are red", function(v) showSleepingObjects = v end)

---------------------------------------------------------------- on the screen
local T = CBM.text
screen_:toggle("scr_mouse", "Coordinates at the mouse", "", { draw = function() local x, y = CBM.cursorWorld(); T(format("%.2f, %.2f", x / U, y / U), cursor.x + 24, cursor.y - 34, 0.36) end })
screen_:toggle("scr_under", "What is under the mouse", "Everything about it", { draw = function()
  local x, y = CBM.cursorWorld(); local o = CBM.objectAt(x, y); if not o then return end
  CBM.outline(o, 4, 255, 122, 26)
  local vx, vy = CBM.velocity(o)
  local l = { CBM.nameOf(o.definition), o.definition, format("Place %.2f, %.2f   angle %.0f", o.x / U, o.y / U, (o.angle or 0) / pi * 180), format("Speed %.2f, %.2f", vx, vy), format("Health %s of %.0f   armour %s", type(o.strength) == "number" and format("%.0f", o.strength) or "-", Cheat.full(o), type(o.defence) == "number" and format("%.1f", o.defence) or "-"), format("Weight %.2f", o.mass or 0) }
  local h = screenHeight * 0.032
  CBM.rect(0.075, 0.08, 0.095, 0.9, cursor.x + 26, cursor.y + 8, screenHeight * 0.52, h * #l + 14)
  for i, s in ipairs(l) do T(s, cursor.x + 36, cursor.y + 14 + (i - 1) * h, 0.32) end
end })
screen_:toggle("scr_grid", "Grid", "One square is one metre", { draw = function()
  local x1, y1, x2, y2 = CBM.screenBox()
  if x2 - x1 > 80 * U then return end
  for x = math.ceil(x1 / U), math.floor(x2 / U) do CBM.line(x * U, y1, x * U, y2, x % 5 == 0 and 2 or 1, 255, 255, 255, x % 5 == 0 and 110 or 45); if x % 5 == 0 then CBM.label(x, x * U, y2 - 0.25 * U, 0.3) end end
  for y = math.ceil(y1 / U), math.floor(y2 / U) do CBM.line(x1, y * U, x2, y * U, y == 0 and 3 or 1, 255, 255, 255, y == 0 and 150 or 45); CBM.label(y, x1 + 0.3 * U, y * U, 0.3) end
end })
screen_:toggle("scr_ruler", "Ruler", "Hold M and move the mouse", { draw = function()
  if not keyHold.M then Cheat.rule = nil; return end
  local x, y = CBM.cursorWorld(); Cheat.rule = Cheat.rule or { x, y }; local r = Cheat.rule
  CBM.line(r[1], r[2], x, y, 3, 255, 122, 26)
  local dx, dy = x - r[1], y - r[2]
  CBM.label(format("%.2f m   %.0f degrees", math.sqrt(dx * dx + dy * dy) / U, -math.atan2(dy, dx) / pi * 180), (x + r[1]) / 2, (y + r[2]) / 2 - 0.3 * U, 0.4)
end })
screen_:toggle("scr_land", "Where the bird will land", "While it flies", { draw = function()
  local b = Cheat.isFlying(); if not b then return end
  local x, y, vx, vy, gy = b.x, b.y, b.xVel or 0, b.yVel or 0, CBM.gravity() * U
  for i = 1, 90 do local nx, ny = x + vx * 0.04, y + vy * 0.04; vy = vy + gy * 0.04; if i % 2 == 0 then CBM.line(x, y, nx, ny, 3, 255, 122, 26, 200) end x, y = nx, ny; if y > 0 then break end end
  CBM.ring(x, y, 0.12, 4, 255, 122, 26)
end })
screen_:toggle("scr_shot", "Angle and power while you aim", "", { draw = function()
  local b = birdSelected and currentBirdName and objects.world[currentBirdName]; if not b then return end
  local dx, dy = levelStartPosition.x - b.x, levelStartPosition.y - b.y
  CBM.info(format("Angle %.1f   pull %.0f %%", -math.atan2(dy, dx) / pi * 180, math.min(1, math.sqrt(dx * dx + dy * dy) / (Cheat.starWars and 0.45 or 5.4)) * 100))
end })
local hits = {}
CBM.on("birdHit", function(b, o, f) if b.x then hits[#hits + 1] = { b.x, b.y, f or 0, CBM.state.t }; if #hits > 25 then table.remove(hits, 1) end end end)
CBM.on("levelStart", function() hits = {} end)
screen_:toggle("scr_force", "How hard birds hit", "A number at every hit", { draw = function() for _, h in ipairs(hits) do local age = CBM.state.t - h[4]; if age >= 0 and age < 3 then CBM.label(format("%.0f", h[3]), h[1], h[2] - (0.2 + age * 0.15) * U, 0.45) end end end })
local wounds = {}
screen_:toggle("scr_wounds", "Damage numbers", "What everything loses", { frame = function(dt)
  local l, t = {}, CBM.state.t
  for _, w in ipairs(wounds) do if t - w[4] < 1.4 and t >= w[4] then l[#l + 1] = w end end
  CBM.loose(function(o) if type(o.strength) == "number" then local d = (o.cheatWas or o.strength) - o.strength; if d > 0.4 and #l < 60 then l[#l + 1] = { o.x, o.y, d, t } end o.cheatWas = o.strength end end)
  wounds = l
end, draw = function() for _, w in ipairs(wounds) do CBM.label("-" .. format("%.0f", w[3]), w[1], w[2] - (CBM.state.t - w[4]) * 0.4 * U, 0.42) end end })
local graph = {}
screen_:toggle("scr_graph", "Frame times", "The line is 60 pictures per second", { draw = function()
  graph[#graph + 1] = (CBM.realDt or 0.016) * 1000; if #graph > 180 then table.remove(graph, 1) end
  local w, h = screenHeight * 0.4, screenHeight * 0.12; local x, y = screenWidth - w - 20, screenHeight - h - 20
  CBM.rect(0, 0, 0, 0.6, x, y, w, h)
  local worst = 0
  for i, v in ipairs(graph) do local k = math.min(1, v / 50); worst = math.max(worst, v); CBM.rect(k > 0.5 and 1 or 0.3, k > 0.5 and 0.3 or 0.9, 0.3, 1, x + (i - 1) * w / 180, y + h * (1 - k), w / 180, h * k) end
  CBM.rect(1, 1, 1, 0.6, x, y + h * (1 - 16.7 / 50), w, 1)
  T(format("Worst %.0f ms", worst), x + 6, y + 4, 0.3)
end })
screen_:toggle("scr_counts", "How many objects there are", "", { draw = function() local n, m, j = 0, 0, 0; everything(function(o) n = n + 1; if moving(o) then m = m + 1 end end); for _ in pairs(objects.joints or {}) do j = j + 1 end CBM.info(format("%d objects   %d can move   %d joints", n, m, j)) end })
screen_:toggle("scr_time", "Clock", "Time in the level and how fast it runs", { draw = function() CBM.info(format("Time %.2f   speed %.2f", CBM.state.t, CBM.timeScale())) end })
screen_:toggle("scr_memory", "Memory used by scripts", "", { draw = function() CBM.info(format("%.1f MB", (collectgarbage and collectgarbage("count") or 0) / 1024)) end })
screen_:toggle("scr_gravity", "Gravity", "Which way things fall", { draw = function() CBM.info(format("Gravity %.2f", CBM.gravity())) end })
screen_:toggle("scr_level", "Name of the level", "", { draw = function() CBM.info(tostring(currentFolder) .. " / " .. tostring(levelName)) end })
screen_:toggle("scr_bird", "The bird on the slingshot", "", { draw = function() local b = currentBirdName and objects.world[currentBirdName]; if b then local w = 0; for _ in pairs(birds) do w = w + 1 end CBM.info(CBM.nameOf(b.definition) .. "   " .. w .. " birds left") end end })
screen_:toggle("scr_view", "Camera", "Place and zoom", { draw = function() CBM.info(format("Camera %.0f, %.0f   zoom %.3f", screen.x or 0, screen.y or 0, worldScale)) end })
screen_:toggle("scr_keys", "Keys that are pressed", "", { draw = function() local l = {}; for k, v in pairs(keyHold) do if v then l[#l + 1] = tostring(k) end end if #l > 0 then CBM.info(table.concat(l, " ")) end end })
local events = {}
local function event(s) events[#events + 1] = format("%.1f  %s", CBM.state.t, s); if #events > 14 then table.remove(events, 1) end end
CBM.on("launch", function(b) event("Shot " .. CBM.nameOf(b.definition)) end)
CBM.on("ability", function() event("Ability used") end)
CBM.on("birdHit", function(b, o, f) event(format("Hit %s with %.0f", o and CBM.nameOf(o.definition) or "the ground", f or 0)) end)
CBM.on("enemyDestroyed", function(o) event("Defeated " .. CBM.nameOf(o.definition)) end)
CBM.on("broken", function(b) event("Broken " .. CBM.nameOf(b.definition)) end)
CBM.on("levelStart", function(n) events = {}; event("Level " .. tostring(n)) end)
screen_:toggle("scr_events", "What just happened", "Shots, hits and everything that breaks", { draw = function() for i, s in ipairs(events) do T(s, screenWidth - 24, screenHeight * 0.12 + i * screenHeight * 0.03, 0.32, "RIGHT") end end })
local mistakes = {}
CBM.hook("error", function(orig, what, err) mistakes[#mistakes + 1] = tostring(what) .. ": " .. tostring(err); if #mistakes > 40 then table.remove(mistakes, 1) end return orig(what, err) end, CBM)
screen_:toggle("scr_errors", "Mistakes in mods", "The last ones, for people who write scripts", { draw = function() for i = math.max(1, #mistakes - 7), #mistakes do T(string.sub(mistakes[i], 1, 110), 24, screenHeight * (0.98 - 0.028 * (#mistakes - i + 1)), 0.28) end end })
screen_:toggle("scr_frames", "The game's own frame counter", "", function(v) showFps = v end)
screen_:toggle("scr_camera", "The game's own camera frames", "Where the camera may look", function(v) g_showCameraDebugData, showCameraDebugData = v, v end)

---------------------------------------------------------------- the object editor
local function it() return alive(Cheat.picked) and Cheat.picked or nil end
editor:info("Picked", function() local o = it(); return o and CBM.nameOf(o.definition) or "Nothing yet" end)
editor:action("ob_mouse", "Pick what is at the mouse", "Put this on a key, or use the mouse tool Pick", function() local x, y = Cheat.spot(); local best; for _, o in pairs(objects.world) do if o.x and o.definition and moving(o) then local d = (o.x - x) ^ 2 + (o.y - y) ^ 2; if not best or d < best[2] then best = { o, d } end end end if best then Cheat.picked = best[1] end end)
local function step(by) local l = {}; CBM.loose(function(o) l[#l + 1] = o end); if #l == 0 then return end table.sort(l, function(a, b) return a.x < b.x end); local at = 0; for i, o in ipairs(l) do if o == Cheat.picked then at = i end end Cheat.picked = l[(at - 1 + by) % #l + 1] end
editor:action("ob_next", "Pick the next one", "From left to right", function() step(1) end)
editor:action("ob_back", "Pick the one before", "", function() step(-1) end)
editor:action("ob_enemy", "Pick an enemy", "The nearest one", function() Cheat.picked = CBM.nearestEnemy(levelStartPosition.x, levelStartPosition.y) end)
editor:action("ob_bird", "Pick the bird", "In the air or on the slingshot", function() Cheat.picked = alive(flyingBird) and flyingBird or currentBirdName and objects.world[currentBirdName] end)
editor:toggle("ob_show", "Frame around it", "", { draw = function() local o = it(); if o then CBM.outline(o, 5, 255, 122, 26); CBM.label(CBM.nameOf(o.definition), o.x, o.y - 0.55 * U, 0.36) end end })
CBM.on("draw", function() if CBM.menu.open and it() and CBM.inLevel() and not on("ob_show") then CBM.outline(it(), 5, 255, 122, 26) end end)
local function edit(id, name, min, max, step_, get, set, about)
  local r = editor:slider("ob_" .. id, name, about or "", min, max, step_, min)
  r.stays = true
  r.read = function() local o = it(); local v = o and CBM.guard("editor", get, o); return type(v) == "number" and v or min end
  r.write = function(v) local o = it(); if o then set(o, v) end end
  return r
end
local function def(o) return blockTable.blocks[o.definition] or {} end
editor:head("Where it is")
edit("x", "Sideways", -20, 60, 0.1, function(o) return o.x / U end, function(o, v) setPosition(o.name, v * U, o.y); o.x = v * U end)
edit("y", "Up and down", -20, 5, 0.1, function(o) return o.y / U end, function(o, v) setPosition(o.name, o.x, v * U); o.y = v * U end, "Below 0 is up")
edit("angle", "Angle", -180, 180, 5, function(o) return ((o.angle or 0) / pi * 180 + 180) % 360 - 180 end, function(o, v) setRotation(o.name, v / 180 * pi); o.angle = v / 180 * pi; pcall(setSleeping, o.name, false) end)
edit("vx", "Speed sideways", -4.7, 4.7, 0.1, Cheat.vx, function(o, v) CBM.setVelocity(o, v, Cheat.vy(o)) end)
edit("vy", "Speed up and down", -4.7, 4.7, 0.1, Cheat.vy, function(o, v) CBM.setVelocity(o, Cheat.vx(o), v) end)
edit("spin", "Spin", -50, 50, 1, function(o) return o.cheatSpin or 0 end, function(o, v) o.cheatSpin = v; pcall(setSleeping, o.name, false); pcall(setAngularVelocity, o.name, v) end)
editor:head("What it is like")
edit("size", "Size", 0.2, 6, 0.1, function(o) return o.cbmSize or 1 end, function(o, v) local n = CBM.resize(o, v / (o.cbmSize or 1)); if n then Cheat.picked = n end end)
edit("health", "Health", 0, 2000, 5, function(o) return o.strength end, function(o, v) o.strength = v end)
edit("armour", "Armour", 0, 200, 1, function(o) return o.defence end, function(o, v) o.defence = v end)
edit("mass", "Weight", 0.01, 20, 0.05, function(o) return o.mass end, function(o, v) pcall(native_setMass, o.name, v); o.mass = v end)
edit("grip", "Grip", 0, 3, 0.05, function(o) return o.friction or def(o).friction end, function(o, v) pcall(setFriction, o.name, v); o.friction = v end)
edit("bounce", "Bounce", 0, 1.4, 0.05, function(o) return o.restitution or def(o).restitution end, function(o, v) pcall(setRestitution, o.name, v); o.restitution = v end)
edit("drag", "Air drag", 0, 10, 0.1, function(o) return o.cheatDrag or 0 end, function(o, v) o.cheatDrag = v; pcall(setLinearDamping, o.name, v) end)
edit("turndrag", "Turning drag", 0, 20, 0.5, function(o) return o.cheatTurn or 0 end, function(o, v) o.cheatTurn = v; pcall(setAngularDamping, o.name, v) end)
edit("wide", "Width of the picture", 0.1, 5, 0.1, function(o) return o.cheatWide or 1 end, function(o, v) o.cheatWide = v; CBM.scalePicture(o, v, o.cheatTall or 1) end)
edit("tall", "Height of the picture", 0.1, 5, 0.1, function(o) return o.cheatTall or 1 end, function(o, v) o.cheatTall = v; CBM.scalePicture(o, o.cheatWide or 1, v) end)
local function flag(id, name, about, get, set) local r = editor:toggle("ob_" .. id, name, about); r.stays = true; r.read = function() local o = it(); return o and get(o) or false end; r.write = function(v) local o = it(); if o then set(o, v) end end end
flag("held", "Hangs in the air", "", function(o) return o.cbmHeld end, function(o, v) CBM.hold(o, v) end)
flag("upright", "Can't turn", "", function(o) return o.cheatUpright end, function(o, v) o.cheatUpright = v; pcall(setFixedRotation, o.name, v) end)
flag("unseen", "Invisible", "", function(o) return o.cheatUnseen end, function(o, v) o.cheatUnseen = v; pcall(setVisible, o.name, not v) end)
flag("through", "Falls through everything", "", function(o) return o.cheatThrough end, function(o, v) o.cheatThrough = v; pcall(setCollisionEnabled, o.name, not v) end)
flag("goal", "Has to be defeated", "Counts as an enemy", function(o) return o.levelGoal end, function(o, v) o.levelGoal = v or nil; levelGoals[o.name] = v and o or nil end)
editor:head("Do something with it")
local function deed(id, name, about, fn) editor:action("ob_" .. id, name, about, function() local o = it(); if o then fn(o) else CBM.toast("Pick something first") end end) end
deed("copy", "Copy it", "", function(o) local n = spawn(o.definition, o.x, o.y - 0.6 * U, { angle = o.angle }); if n and o.cbmSize and o.cbmSize ~= 1 then n = CBM.resize(n, o.cbmSize) end Cheat.picked = n or o end)
deed("break", "Break it", "", function(o) o.cbmShield = nil; destroyObject(o.name) end)
deed("gone", "Remove it", "", Cheat.vanish)
deed("boom", "Blow it up", "", function(o) CBM.explode(o.x, o.y, 1.5, 1.3) end)
deed("ice", "Freeze it", "", function(o) pcall(actions.freezeObject, o.name) end)
deed("heal", "Repair it", "", function(o) o.strength = Cheat.full(o) end)
deed("cut", "Cut it loose", "", function(o) pcall(removeJointsFromObject, o.name) end)
deed("boss", "Make it the boss", "Twice the size, ten times the health, with a health bar", function(o) local n = CBM.resize(o, 2) or o; n.strength = (n.strength or 20) * 10; CBM.give(n, "boss", { title = string.upper(CBM.nameOf(n.definition)) }); Cheat.picked = n end)
deed("log", "Write everything about it to the log", "Read it on the page Live of CrazyBirdMod", function(o) local l = {}; for k, v in pairs(o) do if type(v) ~= "table" and type(v) ~= "function" then l[#l + 1] = tostring(k) .. "=" .. tostring(v) end end table.sort(l); CBM.log(table.concat(l, "  ")) end)
local into = {}
for _, t in ipairs(Cheat.withThings()) do into[#into + 1] = t end
for _, e in ipairs(Cheat.enemyNames) do into[#into + 1] = { e[1], e[2] } end
local turned = editor:choice("ob_into", "Turn it into", "Choose from the list", into)
turned.stays = true
turned.read = function() local o = it(); return o and o.definition or into[1][1] end
turned.write = function(v) local o = it(); if o then Cheat.picked = CBM.remake(o, v) or o end end
editor:head("Give it a behaviour")
for _, kind in ipairs({ { CBM.enemyBehaviours, true }, { CBM.blockBehaviours, false } }) do
  local l = {}
  for id, b in pairs(kind[1]) do l[#l + 1] = { id, b } end
  table.sort(l, function(a, b) return a[2].name < b[2].name end)
  for _, x in ipairs(l) do deed((kind[2] and "eb_" or "bb_") .. x[1], x[2].name, (kind[2] and "Enemies" or "Blocks") .. ": " .. x[2].about, function(o) if (o.levelGoal and true or false) == kind[2] then CBM.give(o, x[1]) else CBM.toast(kind[2] and "Only for enemies" or "Only for blocks") end end) end
end
deed("plain", "Take behaviours away", "", function(o) CBM.give(o) end)

---------------------------------------------------------------- the game's own numbers
local function env() return Cheat.env end
Cheat.env = getfenv and getfenv(CBM.log) or _G
local function value(where, key, name, about, min, max, step_, default)
  local t = where()
  local now = type(t) == "table" and t[key]
  if not Cheat.starWars and type(now) ~= "number" then return end
  local r = values:slider("val_" .. key, name, about, min, max, step_, type(now) == "number" and now or default)
  r.write = function(v) local t = where(); if type(t) == "table" and type(t[key]) == "number" then t[key] = v end end
end
local W = function() return worldAttributes end
local E = env
values:info("They count until you close the game", function() return "" end)
values:head("Damage and points")
value(E, "birdCollisionMultiplier", "Damage by birds", "", 0, 20, 0.25, 1)
value(W, "forceDamageMultiplier", "Damage by falling", "", 0, 20000, 250, 2250)
value(W, "scoreDamageMultiplier", "Points for damage", "", 0, 100, 1, 5)
value(E, "birdsLeftScoreIncrement", "Points for a bird left over", "", 0, 100000, 1000, 10000)
value(E, "blockDestroyedScoreIncrement", "Points for a block", "", 0, 10000, 100, 300)
value(E, "destroyedBonus", "Bonus for things that break", "", 0, 10000, 100, 300)
value(E, "levelFailedDelay", "Seconds until you lose", "After the last bird", 0, 20, 0.5, 2)
values:head("Movement")
value(E, "springConstant", "Strength of the slingshot band", "", 100, 6000, 100, 1500)
value(E, "springDampening", "Damping of the slingshot band", "", 0, 400, 10, 50)
value(E, "defaultBirdsDrag", "Air drag of birds", "", 0, 5, 0.05, 0.05)
value(E, "defaultPhysicsDrag", "Air drag of everything else", "", 0, 5, 0.05, 0.15)
value(E, "defaultAngularDrag", "Drag on turning", "", 0, 20, 0.5, 2)
value(W, "defaultGravityForceMultiplier", "Force of gravity zones", "", 0, 20, 0.25, 2.5)
value(W, "defaultWaterForceMultiplier", "Force of water", "", 0, 20, 0.25, 1.75)
values:head("Aiming line")
value(E, "maxDots", "Dots of the line", "", 0, 200, 5, 20)
value(W, "simulationAimSpeed", "Speed of the dots", "", 0, 40, 1, 5)
value(W, "simulationAimSpawnTime", "Time between dots", "", 0.05, 3, 0.05, 0.6)
value(W, "simulationTimeStepMultiplier", "Exactness", "Low is more exact", 1, 10, 1, 3)
values:head("Camera")
value(E, "g_cameraAnimationFriction", "How fast the camera slows down", "", 20, 2000, 20, 300)
value(E, "g_cameraChangeSpeedLimit", "Fastest camera", "", 20, 4000, 10, 450)
values:head("Particles and sounds")
value(E, "hardLimitSimultaneousParticles", "Most particles at once", "", 0, 2000, 10, 150)
value(E, "softLimitSimultaneousParticles", "Particles before it saves some", "", 0, 2000, 5, 75)
value(E, "collisionParticleForceThreshold", "Force for sparks", "How hard a hit has to be", 0, 100, 1, 10)
value(E, "collisionSoundForceThreshold", "Force for sounds", "How hard a hit has to be", 0, 100, 1, 3)
values:head("Switches of the game")
for _, x in ipairs({ { "g_allowFreeZoom", "Zoom freely", "Off keeps the zoom inside the usual limits", true }, { "g_lineGravityVisualization", "Lines for gravity", "In space levels" }, { "cameraDisabled", "Camera switched off", "It stays where it is" }, { "ignorePlayerInput", "Ignore the player", "For videos. Delete still opens the menu" } }) do
  if not Cheat.starWars and env()[x[1]] == nil then x[1] = nil end
  if x[1] then
  local r = values:toggle("val_" .. x[1], x[2], x[3])
  r.default = x[4] or env()[x[1]] == true -- the game sets the first one after the mods have started
  r.read = function() local v = env()[x[1]]; if v == nil then return r.default end return v == true end
  r.write = function(v) env()[x[1]] = v end
  end
end
for _, x in ipairs({ { "g_useLevelLimits", "Edges of the level" }, { "g_useLeftLimit", "Left edge" }, { "g_useRightLimit", "Right edge" }, { "g_useGroundLimit", "Lower edge" }, { "g_useSkyLimit", "Upper edge" }, { "useLevelLimits", "Edges of the level" } }) do if env()[x[1]] ~= nil or Cheat.starWars and x[1] ~= "useLevelLimits" then
  local r = values:toggle("val_no_" .. x[1], "No " .. string.lower(x[2]), "The camera can look beyond it")
  r.write = function(v) env()[x[1]] = not v end
end end

p:head("More")
p:action("dbg_dump", "List of all objects to the log", "Read it on the page Live of CrazyBirdMod", function() everything(function(o) if moving(o) then CBM.log(format("%s  %s  %.2f, %.2f  health %s", o.name, o.definition, o.x / U, o.y / U, tostring(o.strength))) end end) end)
p:action("dbg_clean", "Free memory", "Throws away what scripts don't need any more", function() if collectgarbage then local a = collectgarbage("count"); collectgarbage("collect"); CBM.toast(format("%.1f MB freed", (a - collectgarbage("count")) / 1024)) end end, true)
p:action("dbg_plain", "Take all behaviours away", "From everything in the level", function() everything(function(o) CBM.give(o) end) end)
p:action("dbg_wake", "Wake everything up", "Things at rest start to move if they can", function() everything(function(o) pcall(setSleeping, o.name, false) end) end)
p:action("dbg_sleep", "Put everything to sleep", "Until something touches it", function() everything(function(o) pcall(setSleeping, o.name, true) end) end)
