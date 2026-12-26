-- Cheat menu, part 7: what the mouse can do.
local Cheat, F = Cheat, CBM.features
local alive, push, spawn, random, num, on = CBM.alive, CBM.push, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi = math.cos, math.sin, math.pi
local p = Cheat.mouse
local tools, byId = {}, {}
local function R() return num("mouse_size", 1) end
local function K() return num("mouse_power", 1) end
-- fn(x, y, o, dt): o is the object under the mouse. hold: works as long as the button is down.
local function tool(id, name, about, fn, hold) local t = { id = id, name = name, about = about, fn = fn, hold = hold }; tools[#tools + 1] = t; byId[id] = t end
local function on_(fn) return function(x, y, o, dt) if alive(o) then fn(o, x, y, dt) end end end
local function block(fn) return function(x, y, o, dt) if alive(o) and not o.levelGoal and not o.controllable then fn(o, x, y, dt) end end end
-- blasts
tool("explode", "Explosion", "Blows up what you click", function(x, y) CBM.explode(x, y, 1.2 * K(), 1.2 * R()) end)
tool("nuke", "Huge explosion", "Clears half the level", function(x, y) CBM.explode(x, y, 5 * K(), 4 * R()) end)
tool("wave", "Shock wave", "Throws things away without breaking them", function(x, y) CBM.shockwave(x, y, K(), 1.8 * R()) end)
tool("zap", "Lightning bolt", "Strikes this spot", function(x, y) local _, y1 = CBM.screenBox(); CBM.zap(x, y1, x, y); CBM.near(x, y, 0.5 * R(), function(o) CBM.hurt(o, 80 * K()); push(o, 0, -1) end) end)
tool("chain", "Lightning chain", "Jumps from enemy to enemy", function(x, y) CBM.lightning(x, y, 6, 45 * K(), 8) end)
tool("skybeam", "Laser from the sky", "Through everything", function(x, y) local _, y1 = CBM.screenBox(); CBM.beam(x, y1, 0, 1, y - y1 + 0.3, 90 * K(), 0.1 * R()) end)
tool("slingbeam", "Laser from the slingshot", "In a straight line to the mouse", function(x, y) local dx, dy, d = Cheat.dir(levelStartPosition.x, levelStartPosition.y, x, y); CBM.beam(levelStartPosition.x, levelStartPosition.y, dx, dy, d + 0.3, 90 * K(), 0.08 * R()) end)
tool("meteors", "Meteors", "Six rocks from the sky", function(x, y) local _, y1 = CBM.screenBox(); for i = 1, 6 do CBM.after(i * 0.09, function() spawn("BLOCK_ROCK_ROUND_4X4_1", x + random(-0.5, 0.5) * R(), y1, { vy = 4.5, life = 10 }) end) end end)
tool("shotgun", "Shotgun", "Eight pebbles from the slingshot", function(x, y) local dx, dy = Cheat.dir(levelStartPosition.x, levelStartPosition.y, x, y); local a = math.atan2(dy, dx); for i = -3.5, 3.5 do local b = a + i * 0.04; spawn("BLOCK_ROCK_ROUND_2X2_1", levelStartPosition.x + cos(b) * 0.5, levelStartPosition.y + sin(b) * 0.5, { vx = cos(b) * 4.7, vy = sin(b) * 4.7, life = 6 }) end end)
-- moving things
tool("drag", "Drag things", "Hold and move", function(x, y, o) if not alive(Cheat.drag) then Cheat.drag = o end local d = Cheat.drag; if alive(d) then CBM.hold(d, false); CBM.setVelocity(d, (x - d.x) * 12, (y - d.y) * 12) end end, true)
tool("throw", "Throw up", "Straight into the sky", on_(function(o) CBM.setVelocity(o, 0, -4.6) end))
tool("kick", "Kick to the right", "", on_(function(o) CBM.setVelocity(o, 4.6, -0.8) end))
tool("pull", "Black hole", "Pulls everything in while you hold", function(x, y, o, dt) CBM.near(x, y, 3 * R(), function(q, d, dx, dy) push(q, -dx * 11 * K() * dt, (-dy * 11 * K() - CBM.gravity()) * dt) end); CBM.particles("gravityBuff", x + random(-0.3, 0.3), y + random(-0.3, 0.3), 1) end, true)
tool("blow", "Fan", "Blows things away while you hold", function(x, y, o, dt) CBM.near(x, y, 2.5 * R(), function(q, d, dx, dy) push(q, dx * 13 * K() * dt, dy * 13 * K() * dt) end) end, true)
tool("lift", "Lift", "Things rise while you hold", function(x, y, o, dt) CBM.near(x, y, 1 * R(), function(q) push(q, 0, -(CBM.gravity() + 3 * K()) * dt) end) end, true)
tool("stir", "Stir", "A whirl around the mouse", function(x, y, o, dt) CBM.near(x, y, 1.8 * R(), function(q, d, dx, dy) push(q, (-dy * 14 - dx * 6) * K() * dt, (dx * 14 - dy * 6) * K() * dt) end) end, true)
tool("bird", "Bring the bird here", "The flying bird", function(x, y) if alive(flyingBird) then setPosition(flyingBird.name, x, y); CBM.particles("telepodEffect1", x, y, 8) end end)
tool("steer", "Steer the bird", "It flies to the mouse while you hold", function(x, y) local b = flyingBird; if alive(b) and b.x then local dx, dy = Cheat.dir(b.x, b.y, x, y); CBM.setVelocity(b, dx * 4.4, dy * 4.4) end end, true)
tool("turn", "Turn a quarter", "", on_(function(o) setRotation(o.name, (o.angle or 0) + pi / 2); pcall(setSleeping, o.name, false) end))
tool("spin", "Spin", "Faster while you hold", on_(function(o) pcall(setSleeping, o.name, false); pcall(setAngularVelocity, o.name, 25 * K()) end), true)
tool("hold", "Hang up, let go", "Click again to let it fall", on_(function(o) CBM.hold(o, not o.cbmHeld) end))
-- making things
tool("place", "Put something down", "The thing chosen on this page", function(x, y) Cheat.put(F.mouse_thing or "BLOCK_TNT_3X3", x, y) end)
tool("spray", "Spray things", "Many of them while you hold", function(x, y, o, dt) if CBM.every("spray", 0.07, dt) then spawn(F.mouse_thing or "BLOCK_TNT_3X3", x + random(-0.15, 0.15), y + random(-0.15, 0.15), { life = 20 }) end end, true)
tool("build", "Put up a building", "The one chosen on this page", function(x) CBM.build(F.mouse_building or "hut", x, 0) end)
tool("clone", "Copy", "One more of the same", on_(function(o, x, y) spawn(o.definition, x, y - 0.5, { angle = o.angle }) end))
tool("copy", "Copy to the clipboard", "Then use Paste", on_(function(o) Cheat.clip = { o.definition, o.angle, o.cbmSize }; CBM.toast("Copied " .. CBM.nameOf(o.definition)) end))
tool("paste", "Paste", "What you copied", function(x, y) if Cheat.clip then local o = spawn(Cheat.clip[1], x, y, { angle = Cheat.clip[2] }); if o and Cheat.clip[3] and Cheat.clip[3] ~= 1 then CBM.resize(o, Cheat.clip[3]) end end end)
tool("shot", "Shoot a bird here", "Straight from the slingshot", function(x, y) local own = currentBirdName and objects.world[currentBirdName] or flyingBird; local dx, dy = Cheat.dir(levelStartPosition.x, levelStartPosition.y, x, y); if own then spawn(own.definition, levelStartPosition.x + dx * 0.4, levelStartPosition.y + dy * 0.4, { vx = dx * 4.7, vy = dy * 4.7, life = 8 }) end end)
tool("aimed", "Aimed shot", "The bird on the slingshot flies exactly here", function(x, y) local b = currentBirdName and objects.world[currentBirdName]; if b and CBM.canShoot() then CBM.shoot((CBM.aimAt(b.definition, x, y))) end end)
-- changing things
tool("bigger", "Larger", "", on_(function(o) CBM.resize(o, 1.35) end))
tool("smaller", "Smaller", "", on_(function(o) CBM.resize(o, 0.74) end))
tool("tnt", "Turn it into TNT", "", block(function(o) CBM.remake(o, "BLOCK_TNT_3X3") end))
tool("glass", "Turn it into glass", "", block(function(o) local d = string.gsub(o.definition, "_%u+_", "_LIGHT_", 1); if blockTable.blocks[d] then CBM.remake(o, d) end end))
tool("stone", "Turn it into stone", "", block(function(o) local d = string.gsub(o.definition, "_%u+_", "_ROCK_", 1); if blockTable.blocks[d] then CBM.remake(o, d) end end))
tool("change", "Turn it into the chosen thing", "The thing chosen on this page", on_(function(o) CBM.remake(o, F.mouse_thing or "BLOCK_TNT_3X3") end))
tool("ice", "Freeze", "", function(x, y) CBM.freezeArea(x, y, 0.8 * R()) end)
tool("light", "Take its weight away", "It floats", on_(function(o) CBM.give(o, "floating") end))
tool("strong", "Make it unbreakable", "", on_(function(o) o.defence = 1e9; CBM.particles("energySparkBuff", o.x, o.y, 6) end))
tool("heal", "Repair", "Full health", on_(function(o) o.strength = Cheat.full(o); CBM.particles("claimStars", o.x, o.y, 4) end))
tool("mind", "Give it a behaviour", "The one chosen on this page", on_(function(o)
  local id = o.levelGoal and (F.mouse_mind_enemy or "shield") or F.mouse_mind_block or "trampoline"
  CBM.give(o, id); CBM.particles("energySparkBuff", o.x, o.y, 6)
end))
tool("plain", "Take behaviours away", "The ones you gave it", on_(function(o) CBM.give(o) end))
local function tying(kind) return function(x, y, o)
  if not alive(o) then return end
  if alive(Cheat.first) and Cheat.first ~= o then CBM.tie(Cheat.first, o, kind); CBM.toast("Tied together"); Cheat.first = nil else Cheat.first = o; CBM.toast("Now the second one") end
end end
tool("glue", "Glue two things together", "Click one, then the other", tying("glue"))
tool("spring", "Tie two things with a spring", "Click one, then the other", tying("spring"))
tool("hinge", "Join two things with a hinge", "Click one, then the other", tying("hinge"))
tool("cut", "Cut it loose", "Ropes, hinges and glue are gone", on_(function(o) pcall(removeJointsFromObject, o.name) end))
tool("swap", "Swap two things", "Click one, then the other", function(x, y, o) if not alive(o) then return end if alive(Cheat.first) and Cheat.first ~= o then local a = Cheat.first; local ax, ay = a.x, a.y; setPosition(a.name, o.x, o.y); setPosition(o.name, ax, ay); Cheat.first = nil else Cheat.first = o; CBM.toast("Now the second one") end end)
-- taking away
tool("break", "Break", "With points and noise", on_(function(o) o.cbmShield = nil; destroyObject(o.name) end))
tool("erase", "Rub out", "Everything you touch while you hold", on_(function(o) if not o.controllable then Cheat.vanish(o) end end), true)
tool("allkind", "Break all of this kind", "", on_(function(o) local d = o.definition; CBM.loose(function(q) if q.definition == d then destroyObject(q.name) end end) end))
tool("heat", "Heat ray", "Burns while you hold", function(x, y, o, dt) CBM.near(x, y, 0.45 * R(), function(q) CBM.hurt(q, 120 * K() * dt) end); CBM.particles("tatooineFire", x, y, 1) end, true)
tool("clean", "Vacuum cleaner", "Sucks things in and they are gone", function(x, y, o, dt) CBM.near(x, y, 2 * R(), function(q, d, dx, dy) if d < 0.25 then if q.levelGoal then destroyObject(q.name) else CBM.vanish(q) end else push(q, -dx * 16 * dt, -dy * 16 * dt) end end) end, true)
-- looking
tool("pick", "Pick it for the object editor", "Then look at the page Debug", function(x, y, o) if alive(o) then Cheat.picked = o; CBM.toast("Picked " .. CBM.nameOf(o.definition)) end end)
tool("score", "1,000 points", "", function(x, y) addScore(1000, x, y) end)
tool("sparkle", "Sparkle", "Draw with stars while you hold", function(x, y, o, dt) if CBM.every("sparkle", 0.03, dt) then CBM.particles("claimStars", x, y, 1) end end, true)
Cheat.tools = tools

local choices = { { "none", "Nothing" } }
for _, t in ipairs(tools) do choices[#choices + 1] = { t.id, t.name } end
p:head("What your buttons do")
p:choice("mouse_right", "Right mouse button", "", choices)
p:choice("mouse_middle", "Middle mouse button", "", choices)
p:choice("mouse_q", "Key Q", "Works at the mouse", choices)
p:choice("mouse_e", "Key E", "Works at the mouse", choices)
p:head("Settings for them")
p:slider("mouse_power", "Strength", "", 0.25, 5, 0.25, 1)
p:slider("mouse_size", "Reach", "", 0.25, 5, 0.25, 1)
p:choice("mouse_thing", "Thing to put down", "Also for spraying and turning things into it", Cheat.withThings())
local b = {}
for _, x in ipairs(CBM.config.buildings) do b[#b + 1] = { x.id, x.name } end
p:choice("mouse_building", "Building to put up", "", b)
local function minds(lib, first) local l = {}; for id, x in pairs(lib) do l[#l + 1] = { id, x.name } end table.sort(l, function(m, n) if (m[1] == first) ~= (n[1] == first) then return m[1] == first end return m[2] < n[2] end) return l end
p:choice("mouse_mind_enemy", "Behaviour for enemies", "", minds(CBM.enemyBehaviours, "shield"))
p:choice("mouse_mind_block", "Behaviour for blocks", "", minds(CBM.blockBehaviours, "trampoline"))
local all = p:sub("Every tool as a cheat of its own", "Middle click one to put it on any key")
for _, t in ipairs(tools) do
  all:action("at_" .. t.id, t.name, (t.about ~= "" and t.about .. ". " or "") .. "At the mouse when you use a key", function()
    local x, y = Cheat.spot()
    local o = CBM.objectAt(x, y)
    if not o then local best; CBM.near(x, y, 9, function(q, d) if not best or d < best[2] then best = { q, d } end end); if CBM.menu.open and best then o = best[1]; x, y = o.x, o.y end end
    if t.hold then Cheat.drag = nil; CBM.task(1.2, function(dt) if not CBM.menu.open then x, y = CBM.cursorWorld() end t.fn(x, y, alive(o) and o or CBM.objectAt(x, y), dt) end) else t.fn(x, y, o, 0) end
  end)
end
p:head("More mouse and key tools")
p:tools("Mouse and keys")
local KEY = { mouse_right = "RBUTTON", mouse_middle = "MBUTTON", mouse_q = "Q", mouse_e = "E" }
CBM.on("update", function(dt)
  if CBM.menu.open or not CBM.inLevel() then return end
  local any
  for id, key in pairs(KEY) do
    local t = byId[F[id]]
    if t and (t.hold and keyHold[key] or not t.hold and keyPressed[key]) then
      any = true
      local x, y = CBM.cursorWorld()
      CBM.guard("mouse tool " .. t.id, t.fn, x, y, CBM.objectAt(x, y), dt)
    end
  end
  if not any then Cheat.drag = nil end
end)
