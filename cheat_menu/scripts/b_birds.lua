-- Cheat menu, part 2: birds.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, push, spawn, random, num, on = CBM.alive, CBM.push, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi, sqrt = math.cos, math.sin, math.pi, math.sqrt
local p = Cheat.birds
local each = p:sub("Every bird one by one", "Size, power, weight and more for each of the " .. #CBM.birdList .. (Cheat.starWars and " birds and pigs" or " birds"))
local fly = p:sub("How birds fly", "Zigzag, loops, follow the mouse, rockets and more")
local hits = p:sub("When a bird hits something", "Freeze it, turn it into TNT, swap places and more")
local powers = p:sub("Powers", "34 powers for every bird, as often as you like")
local sling = p:sub("Slingshot", "Machine gun, perfect aim, extra shots")
p:head("All birds")
p:slider("bird_gravity", "Bird gravity", "0 flies straight on, below 0 falls up", -2, 4, 0.1, 1)
p:tools("Birds")

---------------------------------------------------------------- one bird at a time
local TRAILS, POWERS = { { "none", "Its own" } }, { { "none", "None" } }
for _, r in ipairs(CBM.config.catalog) do if r.id == "bird_trail" then for _, c in ipairs(r.choices) do if c ~= "none" then TRAILS[#TRAILS + 1] = { c, r.labels[c] } end end end end
local ids = {}
for id in pairs(CBM.powers) do ids[#ids + 1] = id end
table.sort(ids, function(a, b) return CBM.powers[a].name < CBM.powers[b].name end)
for _, id in ipairs(ids) do POWERS[#POWERS + 1] = { id, CBM.powers[id].name } end
Cheat.powerList = POWERS
local extra = {}
local function trait(page, def, key, row)
  row.read = function() local t = CBM.traits[def]; local v = t and t[key]; if v == nil then return row.default end return v end
  row.write = function(v) CBM.traits[def] = CBM.traits[def] or {}; if v == row.default then CBM.traits[def][key] = nil else CBM.traits[def][key] = v end end
end
for _, b in ipairs(CBM.birdList) do
  local q, d = each:sub(b.name), b.def
  q.named = true
  q:action("b_" .. b.id .. "_sling", "Put it on the slingshot", "Takes the place of the bird that waits there", function() CBM.putOnSlingshot(d) end)
  q:action("b_" .. b.id .. "_add", "Add it to your birds", "One more shot with this bird", function() CBM.addBird(d) end)
  q:action("b_" .. b.id .. "_drop", "Drop it in", "Falls into the level, at the mouse when you use a key", function() local x, y = Cheat.spot(); spawn(d, x, y) end)
  Cheat.tune(q, "blocks", d, "size", "Size", "How large this bird is", 0.3, 5, 0.1)
  Cheat.tune(q, "blocks", d, "power", "Launch power", "How hard the slingshot throws it", 0.2, 5, 0.1)
  Cheat.tune(q, "blocks", d, "density", "Weight", "Heavy birds push through more", 0.1, 20, 0.1)
  Cheat.tune(q, "blocks", d, "restitution", "Bounce", "How well it bounces", 0, 8, 0.25)
  Cheat.tune(q, "blocks", d, "friction", "Grip", "Low values make it slide", 0, 5, 0.1)
  local T = "b_" .. b.id .. "_"
  trait(q, d, "gravity", q:slider(T .. "gravity", "Gravity", "0 flies straight on, below 0 falls up", -2, 4, 0.1, 1))
  trait(q, d, "homing", q:slider(T .. "homing", "Homing", "Turns towards the nearest enemy", 0, 1, 0.05, 0))
  trait(q, d, "shots", q:slider(T .. "shots", "Birds per shot", "Fires copies in a fan", 1, 15, 1, 1))
  trait(q, d, "explode", q:slider(T .. "explode", "Explodes on impact", "How strong the blast is", 0, 6, 0.25, 0))
  local r = q:choice(T .. "trail", "Trail", "What it leaves behind while flying", TRAILS)
  trait(q, d, "trail", r)
  r = q:choice(T .. "power", "Extra power", "Comes on top of its own ability", POWERS)
  r.write = function(v) extra[d] = v ~= "none" and v or nil end
end

---------------------------------------------------------------- how birds fly
fly:head("Path")
local function style(id, name, about, fn, off) return fly:toggle("fly_" .. id, name, about, { frame = Cheat.flying(fn), off = off, launch = function(b) b.cbmFly = nil end }) end
style("straight", "Straight as a laser", "Nothing bends the path", function(b, dt, t) Cheat.line = Cheat.line or { CBM.velocity(b) }; CBM.setVelocity(b, Cheat.line[1], Cheat.line[2]) end)
style("zigzag", "Zigzag", "Sharp turns up and down", function(b, dt) if CBM.every("zig", 0.22, dt) then Cheat.zig = -(Cheat.zig or 1) end push(b, 0, (Cheat.zig or 1) * 16 * dt) end)
style("wave", "Waves", "Swings up and down like a wave", function(b, dt, t) push(b, 0, cos(t * 8) * 18 * dt) end)
style("cork", "Corkscrew", "Small circles all the way", function(b, dt, t) push(b, cos(t * 13) * 44 * dt, sin(t * 13) * 44 * dt) end)
style("loop", "Loop the loop", "One big loop in the middle of the flight", function(b, dt, t)
  if t > 0.45 and t < 0.45 + 2 * pi / 7 then local vx, vy = CBM.velocity(b); local a = -7 * dt; CBM.setVelocity(b, vx * cos(a) - vy * sin(a), vx * sin(a) + vy * cos(a)) end
end)
style("spiral", "Growing spiral", "Circles that get wider and wider", function(b, dt, t) push(b, cos(t * 9) * 26 * t * dt, sin(t * 9) * 26 * t * dt) end)
style("mouse", "Follow the mouse", "Birds fly to wherever you point", function(b, dt)
  local x, y = CBM.cursorWorld(); local dx, dy, d = Cheat.dir(b.x, b.y, x, y); local vx, vy = CBM.velocity(b); local k = math.min(1, 7 * dt)
  if d > 0.15 then CBM.setVelocity(b, vx + (dx * 4.4 - vx) * k, vy + (dy * 4.4 - vy) * k) end
end)
style("orbit", "Circle an enemy first", "Flies rounds around the nearest enemy, then strikes", function(b, dt, t)
  local e = CBM.nearestEnemy(b.x, b.y); if not e then return end
  local dx, dy, d = Cheat.dir(e.x, e.y, b.x, b.y)
  if d < 1.5 then b.cbmFly = (b.cbmFly or 0) + dt; if b.cbmFly < 2.2 then CBM.setVelocity(b, -dy * 4 + dx * (1 - d) * 3, dx * 4 + dy * (1 - d) * 3) else CBM.setVelocity(b, -dx * 4.6, -dy * 4.6) end end
end)
style("dive", "Dive bomber", "Drops like a stone right above an enemy", function(b, dt) for _, e in ipairs(CBM.enemiesAlive()) do if math.abs(e.x - b.x) < 0.14 * U and e.y > b.y then CBM.setVelocity(b, 0, 4.7); break end end end)
style("back", "Comes back", "Turns around and hits from behind", function(b, dt) push(b, -4.6 * dt, 0) end)
style("rubber", "On a rubber band", "The slingshot pulls it back", function(b, dt) push(b, -(b.x - levelStartPosition.x) / U * 1.3 * dt, -(b.y - levelStartPosition.y) / U * 1.3 * dt) end)
style("upside", "Falls up", "Gravity turns around after a moment", function(b, dt, t) if t > 0.6 then push(b, 0, -2.3 * CBM.gravity() * dt) end end)
style("skip", "Skips over the ground", "Bounces along like a stone on water", function(b) local vx, vy = CBM.velocity(b); if b.y > -0.32 * U and vy > 0.2 then CBM.setVelocity(b, vx, -math.max(2.2, vy * 0.9)) end end)
style("edges", "Bounces off the screen edges", "Can't leave the picture", function(b)
  local x1, y1, x2, y2 = CBM.screenBox(); local vx, vy = CBM.velocity(b)
  if (b.x > x2 - 0.2 * U and vx > 0) or (b.x < x1 + 0.2 * U and vx < 0) then vx = -vx; CBM.setVelocity(b, vx, vy) end
  if (b.y > y2 - 0.2 * U and vy > 0) or (b.y < y1 + 0.2 * U and vy < 0) then CBM.setVelocity(b, vx, -vy) end
end)
style("around", "Around the world", "Leaves on the right and comes back on the left", function(b) local x1, _, x2 = CBM.screenBox(); if b.x > x2 and (b.xVel or 0) > 0 then setPosition(b.name, x1 + 0.1 * U, b.y) end end)
fly:head("Speed")
style("faster", "Faster and faster", "Gains speed until it hits something", function(b, dt) local vx, vy = CBM.velocity(b); local k = 1 + 1.2 * dt; CBM.setVelocity(b, vx * k, vy * k) end)
style("rocket", "Rocket engine", "Pushes itself along with smoke behind it", function(b, dt) local vx, vy = CBM.velocity(b); local s = sqrt(vx * vx + vy * vy) + 0.01; push(b, vx / s * 6 * dt, vy / s * 6 * dt - CBM.gravity() * 0.7 * dt); if CBM.every("rocket", 0.04, dt) then CBM.particles("smokeBuff", b.x, b.y, 1) end end)
style("feather", "Light as a feather", "Sinks very slowly", function(b) local vx, vy = CBM.velocity(b); if vy > 0.45 then CBM.setVelocity(b, vx, 0.45) end end)
style("hover", "Stops in the air", "Hangs still for two seconds, then drops", function(b, dt, t) if t > 0.75 and t < 2.75 then CBM.setVelocity(b, 0, 0) end end)
style("stopgo", "Stop and go", "Flies in jerks", function(b, dt, t)
  if t % 0.6 < 0.28 and t > 0.2 then b.cbmFly = b.cbmFly or { CBM.velocity(b) }; CBM.setVelocity(b, 0, 0) elseif type(b.cbmFly) == "table" then CBM.setVelocity(b, b.cbmFly[1], b.cbmFly[2]); b.cbmFly = nil end
end)
style("blink", "Flies in jumps", "Vanishes and appears a bit further on", function(b, dt)
  if CBM.every("blinkfly", 0.3, dt) then local vx, vy = CBM.velocity(b); CBM.particles("telepodEffect1", b.x, b.y, 3); setPosition(b.name, b.x + vx * 0.16 * U, b.y + vy * 0.16 * U) end
end)
style("wobble", "Drunk", "Nobody knows where it goes", function(b, dt) push(b, random(-34, 34) * dt, random(-34, 34) * dt) end)
fly:head("Body")
style("growing", "Grows in the air", "The longer it flies, the larger it gets", function(b, dt) if CBM.every("growfly", 0.1, dt) and (b.cbmSize or 1) < 4 then CBM.resize(b, 1.09) end end)
style("shrinking", "Shrinks in the air", "Small enough for every gap", function(b, dt) if CBM.every("shrinkfly", 0.1, dt) and (b.cbmSize or 1) > 0.4 then CBM.resize(b, 0.93) end end)
style("pulse", "Pumps up and down", "Large, small, large, small", function(b, dt, t) if CBM.every("pulse", 0.07, dt) then CBM.resize(b, (1.3 + 0.7 * sin(t * 9)) / (b.cbmSize or 1)) end end)
style("copies", "Leaves copies behind", "A new bird every moment", function(b, dt) if CBM.every("copies", 0.3, dt) then local vx, vy = CBM.velocity(b); spawn(b.definition, b.x - 0.25 * U, b.y, { vx = vx * 0.6, vy = vy * 0.6, life = 5 }) end end)
style("rain", "Splits again and again", "Two more birds every half second", function(b, dt) if CBM.every("splitfly", 0.5, dt) then CBM.fan(b, 2, 0.3, 5) end end)
fly:toggle("fly_calm", "Everything floats while a bird flies", "Gravity is nearly gone until it hits", { frame = function() local f = Cheat.isFlying() and 0.06 or nil; if f ~= Cheat.calm then Cheat.calm = f; CBM.setGravityFactor(f or 1) end end, off = function() Cheat.calm = nil; CBM.setGravityFactor(1) end })
fly:head("On the way")
style("shield", "Wind shield", "Blows blocks out of the way", function(b, dt) CBM.near(b.x, b.y, 0.75, function(o, d, dx, dy) push(o, dx * 34 * dt, dy * 34 * dt) end) end)
style("eyes", "Laser eyes", "Shoots at enemies while flying", function(b, dt) if CBM.every("eyes", 0.4, dt) then local e, d = CBM.nearestEnemy(b.x, b.y); if e and d < 4.5 then local dx, dy = Cheat.dir(b.x, b.y, e.x, e.y); CBM.beam(b.x, b.y, dx, dy, d + 0.1, 14, 0.06) end end end)
style("sparks", "Electric", "Lightning strikes everything it passes", function(b, dt) if CBM.every("sparks", 0.16, dt) then local best; CBM.near(b.x, b.y, 1.1, function(o, d) if not best or d < best[2] then best = { o, d } end end); if best then CBM.zap(b.x, b.y, best[1].x, best[1].y); CBM.hurt(best[1], 25) end end end)
style("frost", "Ice cold", "Freezes everything it passes", function(b, dt) if CBM.every("frost", 0.3, dt) then CBM.freezeArea(b.x, b.y, 0.8) end end)
style("saw", "Buzz saw", "Spins and cuts through what it touches", function(b, dt) pcall(setAngularVelocity, b.name, 45); CBM.near(b.x, b.y, 0.42, function(o) CBM.hurt(o, 900 * dt) end) end)
style("tail", "Skywriter", "Draws its path into the sky", function(b, dt) if CBM.every("tail", 0.04, dt) then local x, y = b.x, b.y; local px, py = b.cbmTailX or x, b.cbmTailY or y; b.cbmTailX, b.cbmTailY = x, y; CBM.paint(6, function(q) CBM.line(px, py, x, y, 5, 255, 122, 26, 255 * (1 - q)) end) end end)
fly:choice("fly_drop", "Drops while flying", "Things that fall out of the bird", Cheat.withThings({ "none", "Nothing" }, { "copy", "Copies of itself" }))
fly:slider("fly_drop_every", "Seconds between drops", "For the row above", 0.05, 2, 0.05, 0.3)
CBM.on("update", function(dt)
  local what, b = F.fly_drop, Cheat.isFlying()
  if what and what ~= "none" and b and CBM.every("fly_drop", num("fly_drop_every", 0.3), dt) then spawn(what == "copy" and b.definition or what, b.x, b.y + 0.35 * U, { vx = Cheat.vx(b) * 0.5, vy = 0.5, life = 14 }) end
end)

---------------------------------------------------------------- when a bird hits something
hits:choice("hit_when", "These happen on", "Copies of birds count as well", { { "first", "The first hit" }, { "every", "Every hit" } })
hits:slider("hit_power", "How strong", "For all of these", 0.25, 5, 0.25, 1)
local function hit(id, name, about, fn)
  hits:toggle("hit_" .. id, name, about, { hit = function(b, o, force)
    if F.hit_when ~= "every" then local done = b.cbmHits or {}; b.cbmHits = done; if done[id] then return end done[id] = true end
    if b.x then fn(b, o, b.x, b.y, num("hit_power", 1)) end
  end })
end
local function movable(o) return alive(o) and (o.density or 0) > 0 and not o.controllable end
hits:head("Blasts")
hit("shock", "Shock wave", "Throws everything away", function(b, o, x, y, k) CBM.shockwave(x, y, k, 1.8) end)
hit("nuke", "Nuclear bomb", "Not much will be left", function(b, o, x, y, k) CBM.explode(x, y, 5 * k, 5); CBM.shake(4, 1); CBM.paint(0.8, function(q) CBM.rect(1, 1, 1, 0.9 * (1 - q), 0, 0, screenWidth, screenHeight) end) end)
hit("chain", "Chain of explosions", "Six blasts in a row", function(b, o, x, y, k) for i = 1, 6 do CBM.after(i * 0.13, function() CBM.explode(x + i * 0.55 * U, y + random(-0.3, 0.3) * U, 0.9 * k, 1.1) end) end end)
hit("carpet", "Bomb carpet", "Explosions all over the level", function(b, o, x, y, k) for i = 1, 14 do CBM.after(i * 0.08, function() CBM.explode(x + random(-3, 3) * U, y + random(-1.5, 0.5) * U, 0.7 * k, 1) end) end end)
hit("tnt", "TNT falls out", "Three crates appear", function(b, o, x, y) for i = -1, 1 do spawn(Cheat.TNT, x + i * 0.4 * U, y - 0.7 * U) end end)
hit("meteor", "Meteor strike", "Rocks fall on this spot", function(b, o, x, y, k) for i = 1, 6 do CBM.after(i * 0.1, function() spawn(Cheat.ROCK, x + random(-0.5, 0.5) * U, y - 4 * U, { vy = 4.5, vx = random(-0.5, 0.5), life = 9 }) end) end end)
hits:head("Magic")
hit("freeze", "Freezes everything around", "Turns it to ice", function(b, o, x, y, k) CBM.freezeArea(x, y, 1.3 * k) end)
hit("zap", "Lightning", "Jumps from enemy to enemy", function(b, o, x, y, k) CBM.lightning(x, y, 5, 45 * k, 6) end)
hit("hole", "Black hole", "Swallows what is near", function(b, o, x, y, k) CBM.blackHole(x, y, k, 2.4, 1.8, k) end)
hit("flip", "Turns gravity around", "For one and a half seconds", function(b, o, x, y, k) CBM.gravityFlip(1.5 * k) end)
hit("slow", "Slows time", "Watch it all fall down", function(b, o, x, y, k) CBM.slowTime(0.2, 2 * k) end)
hit("calm", "Weightless", "Everything floats for three seconds", function(b, o, x, y, k) CBM.setGravityFactor(0); CBM.after(3 * k, function() CBM.setGravityFactor(1) end); CBM.near(x, y, 3, function(q) push(q, random(-0.3, 0.3), -random(0.2, 0.7)) end) end)
hit("weak", "Makes blocks brittle", "They keep a tenth of their strength", function(b, o, x, y, k) CBM.near(x, y, 1.8 * k, function(q) if type(q.strength) == "number" then q.strength = q.strength * 0.1 end end); CBM.particles("smokeBuff", x, y, 8) end)
hit("magnet", "Calls all enemies", "They fly to this spot", function(b, o, x, y, k) CBM.eachEnemy(function(e) local dx, dy, d = Cheat.dir(e.x, e.y, x, y); CBM.setVelocity(e, dx * math.min(4.5, d * 1.6 * k), dy * math.min(4.5, d * 1.6 * k) - 1.4) end) end)
hits:head("To what it hits")
hit("punch", "One punch", "What it hits flies away and breaks", function(b, o, x, y, k) if movable(o) then local v = Cheat.last; local s = sqrt(v[1] ^ 2 + v[2] ^ 2) + 0.01; CBM.setVelocity(o, v[1] / s * 4.7, v[2] / s * 4.7 - 0.4); CBM.hurt(o, 300 * k) end end)
hit("pierce", "Goes through everything", "Breaks it and flies on", function(b, o) if movable(o) then destroyObject(o.name) end if alive(b) then CBM.setVelocity(b, Cheat.last[1], Cheat.last[2]); b.hasCollided, b.collision = nil, nil end end)
hit("erase", "Rubs it out", "What it hits is simply gone", function(b, o) if movable(o) then if o.levelGoal then destroyObject(o.name) else Cheat.vanish(o) end end end)
hit("up", "Sends it to the sky", "Straight up", function(b, o) if movable(o) then CBM.setVelocity(o, 0, -4.7) end end)
hit("ice", "Turns it to ice", "The next touch breaks it", function(b, o) if movable(o) then pcall(actions.freezeObject, o.name) end end)
hit("totnt", "Turns it into TNT", "Careful", function(b, o) if movable(o) and not o.levelGoal then CBM.remake(o, Cheat.TNT) end end)
hit("toenemy", "Turns it into an enemy", "One more to defeat", function(b, o) if movable(o) and not o.levelGoal then CBM.remake(o, Cheat.PIG) end end)
hit("tobird", "Turns it into a bird", "A copy of the one that hit it", function(b, o) if movable(o) then local d = b.definition; if o.levelGoal then destroyObject(o.name); spawn(d, o.x, o.y) else CBM.remake(o, d) end end end)
hit("grow", "Makes it huge", "Three times the size", function(b, o) if movable(o) then CBM.resize(o, 2.5) end end)
hit("shrink", "Makes it tiny", "A third of the size", function(b, o) if movable(o) then CBM.resize(o, 0.35) end end)
hit("clone", "Doubles it", "Now there are two", function(b, o) if movable(o) then spawn(o.definition, o.x, o.y - 0.45 * U, { angle = o.angle }) end end)
hit("float", "Takes its weight away", "It floats from now on", function(b, o) if movable(o) then CBM.give(o, "floating") end end)
hit("jumpy", "Makes it a trampoline", "Things bounce off it from now on", function(b, o) if movable(o) and not o.levelGoal then CBM.give(o, "trampoline") end end)
hit("bomb", "Makes it a time bomb", "Two seconds to go", function(b, o) if movable(o) then local q = o; CBM.after(2, function() if alive(q) then CBM.explode(q.x, q.y, 1.6, 1.6) end end); CBM.paint(2, function(k) if alive(q) and q.x then CBM.ring(q.x, q.y, 0.3 + 0.15 * sin(k * 40), 4, 255, 60, 30, 255) end end) end end)
hits:head("To the bird")
hit("stick", "Sticks to it", "Stays glued to the first thing it touches", function(b, o) if alive(b) and alive(o) and (o.density or 0) > 0 then CBM.tie(b, o, "glue") end end)
hit("split", "Splits up", "Six small copies fly out", function(b, o, x, y)
  if b.cheatPiece then return end -- otherwise the copies would split again and again
  for i = 1, 6 do
    local a = pi + i / 7 * pi
    local c = spawn(b.definition, x + cos(a) * 0.3 * U, y + sin(a) * 0.3 * U, { vx = cos(a) * 3, vy = sin(a) * 3, life = 6 })
    if c then c.cheatPiece = true end
  end
end)
hit("jump", "Jumps to the next enemy", "Straight from one to the other", function(b, o, x, y) if alive(b) then local e = CBM.nearestEnemy(x, y, alive(o) and { [o.name] = true } or nil); if e then local dx, dy = Cheat.dir(x, y, e.x, e.y); CBM.setVelocity(b, dx * 4.7, dy * 4.7 - 0.5) end end end)
hit("bounce", "Super bounce", "Leaves twice as fast as it came", function(b, o) if alive(b) then local vx, vy = CBM.velocity(b); local s = sqrt(vx * vx + vy * vy) + 0.01; CBM.setVelocity(b, vx / s * 4.7, vy / s * 4.7 - 0.6) end end)
hit("home", "Flies back to the slingshot", "Like a boomerang", function(b, o, x, y) if alive(b) then local dx, dy = Cheat.dir(x, y, levelStartPosition.x, levelStartPosition.y); CBM.setVelocity(b, dx * 4.5, dy * 4.5 - 1) end end)
hit("swap", "Swaps places with an enemy", "The enemy gets the crash", function(b, o, x, y) local e = Cheat.anyEnemy(); if e and alive(b) then local ex, ey = e.x, e.y; setPosition(b.name, ex, ey); setPosition(e.name, x, y); CBM.particles("telepodEffect1", x, y, 6); CBM.particles("telepodEffect1", ex, ey, 6) end end)
hit("again", "You get the bird back", "It goes to the end of the line", function(b) if not b.cbmCopy then CBM.addBird(b.definition) end end)
hits:head("Rewards")
hit("points", "5,000 points", "For every hit", function(b, o, x, y, k) addScore(5000 * k, x, y); CBM.particles("coinBuff", x, y, 10) end)
if Cheat.starWars then hit("coins", "10 coins", "Real coins for the shop", function(b, o, x, y, k) SettingsWrapper:addAmount("credits", math.floor(10 * k)); CBM.particles("coinBuff", x, y, 6) end) end
hit("party", "Fireworks", "Just because", function(b, o, x, y) for i = 1, 7 do CBM.after(i * 0.12, function() CBM.particles(CBM.pick({ "claimStars", "coinBuff", "energySparkBuff", "crystalBlueBuff", "levelCompleteStars1" }), x + random(-1, 1) * U, y - random(0.2, 1.6) * U, 12) end) end end)

---------------------------------------------------------------- powers
powers:info("Switch on what comes with every ability", function() return "" end)
for _, id in ipairs(ids) do
  local w = CBM.powers[id]
  powers:toggle("pow_" .. id, w.name, w.about)
end
powers:head("Use one now")
for _, id in ipairs(ids) do
  local w = CBM.powers[id]
  powers:action("now_" .. id, w.name .. " now", w.about .. ". Comes from the bird in the air, or from the nearest enemy", function()
    local x, y = Cheat.spot()
    local b = alive(flyingBird) and flyingBird or CBM.nearestEnemy(x, y)
    if b then CBM.usePower(id, b, x, y, num("power_strength", 1)) end
  end)
end
CBM.extraPowers = function(bird)
  local l = {}
  if extra[bird.definition] then l[1] = extra[bird.definition] end
  for _, id in ipairs(ids) do if on("pow_" .. id) then l[#l + 1] = id end end
  return l
end

---------------------------------------------------------------- slingshot
sling:head("Aiming")
sling:choice("aim_auto", "Aims by itself", "Every shot goes to the enemy nearest to the slingshot", { { "off", "Off" }, { "low", "Straight" }, { "high", "High arc" }, { "random", "Any enemy" } })
sling:toggle("aim_full", "Always full power", "Even a small pull is enough")
sling:toggle("aim_back", "Shoots backwards", "The other way around")
sling:slider("aim_snap", "Aim in steps", "Degrees, 0 is off", 0, 45, 1, 0)
sling:slider("aim_shaky", "Shaky hands", "Degrees it can be off", 0, 30, 1, 0)
sling:slider("aim_turn", "Turned slingshot", "Degrees added to every shot", -90, 90, 1, 0)
CBM.aimFix = function(v, x, y, bird)
  local s, a = sqrt(v.x * v.x + v.y * v.y), math.atan2(v.y, v.x)
  local pull = math.min(1, sqrt(x * x + y * y))
  if s == 0 then return end
  if on("aim_full") and pull > 0.05 then s = s / pull; pull = 1 end
  local how = F.aim_auto
  if how and how ~= "off" and levelStartPosition then
    local e = how == "random" and alive(Cheat.goal) and Cheat.goal or CBM.nearestEnemy(levelStartPosition.x, levelStartPosition.y)
    if how == "random" and not alive(Cheat.goal) then Cheat.goal = Cheat.anyEnemy() end
    if e then a = -CBM.aimAt(bird.definition, e.x, e.y, how == "high", pull) end
  end
  if num("aim_snap", 0) > 0 then local st = num("aim_snap", 0) / 180 * pi; a = math.floor(a / st + 0.5) * st end
  if num("aim_shaky", 0) > 0 then local w = num("aim_shaky", 0) / 180 * pi; a = a + random(-w, w) end
  a = a - num("aim_turn", 0) / 180 * pi
  if on("aim_back") then a = pi - a end
  v.x, v.y = cos(a) * s, sin(a) * s
  return v
end
CBM.on("launch", function() Cheat.goal = nil end)
sling:head("Shots")
sling:toggle("next_quick", "Next bird at once", "No waiting between shots", { frame = function() if type(nextBirdTimer) == "number" and nextBirdTimer > 0.05 then nextBirdTimer = 0.01 end end })
sling:slider("fan_spread", "Spread of several birds", "For birds per shot", 0, 0.6, 0.02, 0.12)
sling:slider("fan_life", "Seconds copies stay", "For birds per shot", 1, 60, 1, 7)
sling:choice("also_shoot", "Shoots along with every bird", "Something extra flies the same way", Cheat.withThings({ "none", "Nothing" }))
sling:slider("also_count", "How many of them", "For the row above", 1, 12, 1, 1)
CBM.on("launch", function(b)
  local what = F.also_shoot
  if what and what ~= "none" then
    CBM.after(0.08, function() if alive(b) then local vx, vy = CBM.velocity(b); for i = 1, num("also_count", 1) do spawn(what, b.x, b.y - 0.38 * i * U, { vx = vx, vy = vy, life = 20 }) end end end)
  end
end)
sling:head("Machine gun")
sling:toggle("gun", "Hold F to fire", "The slingshot fires at your mouse")
sling:toggle("gun_always", "Fires all the time", "No key needed")
sling:choice("gun_ammo", "Ammunition", "What it fires", Cheat.withThings({ "own", "The bird on the slingshot" }))
sling:slider("gun_rate", "Shots per second", "", 1, 30, 1, 8)
sling:slider("gun_speed", "Speed", "", 1, 4.75, 0.25, 4.5)
sling:slider("gun_spread", "Scatter", "Degrees", 0, 45, 1, 3)
sling:slider("gun_life", "Seconds a shot stays", "", 1, 30, 1, 5)
CBM.on("update", function(dt)
  if not CBM.inLevel() or CBM.menu.open or not (on("gun_always") or on("gun") and keyHold.F) then return end
  local t = math.min(0.2, (Cheat.gun or 0) + dt)
  local gap, x, y = 1 / num("gun_rate", 8), CBM.cursorWorld()
  while t >= gap do
    t = t - gap
    local own = currentBirdName and objects.world[currentBirdName] or flyingBird
    local what = F.gun_ammo and F.gun_ammo ~= "own" and F.gun_ammo or own and own.definition or Cheat.PEBBLE
    local dx, dy = Cheat.dir(levelStartPosition.x, levelStartPosition.y, x, y)
    local a = math.atan2(dy, dx) + random(-1, 1) * num("gun_spread", 3) / 180 * pi
    spawn(what, levelStartPosition.x + cos(a) * 0.5 * U, levelStartPosition.y + sin(a) * 0.5 * U, { vx = cos(a) * num("gun_speed", 4.5), vy = sin(a) * num("gun_speed", 4.5), life = num("gun_life", 5) })
  end
  Cheat.gun = t
end)
sling:head("Ability")
sling:choice("auto_ability", "Uses the ability by itself", "Aimed at the nearest enemy", { { "never", "Never" }, { "top", "At the highest point" }, { "near", "Close to an enemy" }, { "early", "Right after the start" }, { "always", "Again and again" } })
CBM.on("update", function(dt)
  local how, b = F.auto_ability, Cheat.isFlying()
  if not how or how == "never" or not b or CBM.menu.open then return end
  local e, d = CBM.nearestEnemy(b.x, b.y)
  local x, y = b.x + 2 * U, b.y
  if e then x, y = e.x, e.y end
  local go
  if how == "always" then if CBM.every("auto_ability", 0.45, dt) then birdSpecialtyAvailable = true; go = true end
  elseif not b.cbmUsed then
    if how == "top" then go = (b.yVel or 0) > 0 and Cheat.air > 0.1 elseif how == "near" then go = d and d < 1.5 elseif how == "early" then go = Cheat.air > 0.35 end
    if go then b.cbmUsed = true end
  end
  if go then CBM.useAbility(x, y) end
end)
