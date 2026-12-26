-- Cheat menu, part 4: blocks.
local Cheat, F = Cheat, CBM.features
local alive, push, spawn, random, num, on = CBM.alive, CBM.push, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi = math.cos, math.sin, math.pi
local p = Cheat.blocks
local stuff = p:sub("Every material one by one", "Weight, grip, bounce, toughness and armour")
local moods = p:sub("What blocks do", "Unbreakable, floating, dancing, invisible and more")
local broken = p:sub("When a block breaks", "Come back, explode, drop coins and more")
local minds = p:sub("Behaviours", "19 abilities for all blocks, with their settings")
local turn = p:sub("Turn every block into...", "Glass, TNT, boulders, birds, enemies")
local now = p:sub("Do it now", "Break, throw, freeze, repair or remove blocks")
p:head("All blocks")
Cheat.blockTools = { gravity = 1, wind = 1, game_speed = 1, force_theme = 1, score_multiplier = 1 }
p:tools("World", Cheat.blockTools)

---------------------------------------------------------------- materials
local function madeOf(m, fn) Cheat.eachBlock(function(o) if blockTable.blocks[o.definition].material == m then fn(o) end end) end
for _, m in ipairs(CBM.materialNames) do
  local id, name = m[1], m[2]
  local q = stuff:sub(name)
  q.named = true
  Cheat.tune(q, "materials", id, "density", "Weight", "How heavy it is", 0.1, 10, 0.1)
  Cheat.tune(q, "materials", id, "friction", "Grip", "Low values make it slide", 0, 5, 0.1)
  Cheat.tune(q, "materials", id, "restitution", "Bounce", "How well it bounces", 0, 8, 0.25)
  Cheat.tune(q, "materials", id, "strength", "Toughness", "How much it can take", 0.05, 20, 0.05)
  Cheat.tune(q, "materials", id, "defence", "Armour", "Hits weaker than this do nothing", 0, 20, 0.1)
  q:action("m_" .. id .. "_break", "Break all of it", "Everything made of it falls apart", function() madeOf(id, function(o) destroyObject(o.name) end) end)
  q:action("m_" .. id .. "_vanish", "Make it vanish", "Without points and noise", function() madeOf(id, Cheat.vanish) end)
end

---------------------------------------------------------------- what they do
local function mood(id, name, about, fn, off, any)
  local all = any and Cheat.eachBlock or Cheat.eachBasic
  return moods:toggle("blk_" .. id, name, about, { frame = function(dt) all(function(o) if o.x then fn(o, dt) end end) end, off = off and function() all(off) end })
end
moods:head("Health")
mood("strong", "Unbreakable", "Nothing can break them", function(o) if not o.cheatDefence then o.cheatDefence = { o.defence }; o.defence = 1e9 end end, function(o) if o.cheatDefence then o.defence = o.cheatDefence[1] or 0; o.cheatDefence = nil end end, true)
mood("weak", "Break at a touch", "Like dry leaves", function(o) if not o.cheatHealth then o.cheatHealth = { o.strength, o.defence }; o.strength = 0.1; o.defence = 0 end end, function(o) if o.cheatHealth then o.strength, o.defence = o.cheatHealth[1], o.cheatHealth[2]; o.cheatHealth = nil end end)
mood("crumble", "Crumble", "They get weaker all the time", function(o, dt) if CBM.every("crumble" .. o.name, 1, dt) then CBM.hurt(o, Cheat.full(o) * 0.04) end end)
moods:toggle("blk_jenga", "Jenga", "One block vanishes every two seconds", { frame = function(dt) if CBM.every("jenga", 2, dt) then local l = {}; Cheat.eachBasic(function(o) l[#l + 1] = o end); if #l > 0 then Cheat.vanish(CBM.pick(l)) end end end })
moods:head("How they move")
mood("held", "Nailed in place", "They can't fall", function(o) if not o.cbmHeld then CBM.hold(o, true) end end, function(o) CBM.hold(o, false) end)
mood("float", "Weightless", "They stay where you push them", function(o, dt) push(o, 0, -CBM.gravity() * dt) end)
mood("shiver", "Shiver", "Nothing stands still", function(o, dt) push(o, random(-12, 12) * dt, random(-6, 5) * dt) end)
mood("dance", "Dance", "To the same beat as the enemies", function(o) local beat = math.floor(CBM.state.t * 4.4); if o.cheatBeat ~= beat then o.cheatBeat = beat; push(o, beat % 2 == 0 and 0.2 or -0.2, -0.6) end end)
mood("spin", "Spin", "All of them", function(o) pcall(setSleeping, o.name, false); pcall(setAngularVelocity, o.name, 6) end)
mood("mouse", "Come to the mouse", "They fly to where you point", function(o, dt) local x, y = CBM.cursorWorld(); local dx, dy, d = Cheat.dir(o.x, o.y, x, y); if d > 0.4 then push(o, dx * 8 * dt, (dy * 8 - CBM.gravity()) * dt) end end)
mood("shy", "Afraid of the mouse", "They get out of your way", function(o, dt) local x, y = CBM.cursorWorld(); local dx, dy, d = Cheat.dir(x, y, o.x, o.y); if d < 1.1 then push(o, dx * 22 * dt, (dy * 22 - 6) * dt) end end)
mood("dodge", "Get out of the way of birds", "The path is free", function(o, dt) local b = flyingBird; if alive(b) and b.x then local dx, dy, d = Cheat.dir(b.x, b.y, o.x, o.y); if d < 1.2 then push(o, dx * 26 * dt, dy * 26 * dt) end end end)
mood("hunt", "Hunt your bird", "They throw themselves at it", function(o, dt) local b = flyingBird; if alive(b) and b.x and not b.hasCollided then local dx, dy = Cheat.dir(o.x, o.y, b.x, b.y); push(o, dx * 9 * dt, (dy * 9 - 2) * dt) end end)
mood("jump", "Jump when you shoot", "Every shot scares them", function(o) if o.cheatShots ~= CBM.state.launches then if o.cheatShots then push(o, random(-0.4, 0.4), -1.8) end o.cheatShots = CBM.state.launches end end)
moods:head("How they look")
mood("breathe", "Jelly", "They wobble", function(o) local k = sin(CBM.state.t * 7 + o.x * 3) * 0.2; CBM.scalePicture(o, 1 + k, 1 - k) end, function(o) CBM.scalePicture(o, 1) end, true)
mood("thin", "Thin as paper", "They only look thinner", function(o) CBM.scalePicture(o, 1, 0.3) end, function(o) CBM.scalePicture(o, 1) end, true)
mood("tiny", "Tiny pictures", "They are still as large as before", function(o) CBM.scalePicture(o, 0.45) end, function(o) CBM.scalePicture(o, 1) end, true)
mood("invisible", "Invisible", "You have to guess", function(o) pcall(setVisible, o.name, false) end, function(o) pcall(setVisible, o.name, true) end, true)

---------------------------------------------------------------- when one breaks
local budget = 0
CBM.on("update", function(dt) budget = math.min(10, budget + dt * 12) end)
local function gone(id, name, about, fn, light) broken:toggle("brk_" .. id, name, about, { broken = function(b) if not light then if budget < 1 then return end budget = budget - 1 end fn(b, b.x, b.y) end }) end
broken:head("Blasts and magic")
gone("boom", "Explodes", "Careful, this never ends", function(b, x, y) CBM.explode(x, y, 0.8, 0.9, true) end)
gone("wave", "Pushes everything away", "", function(b, x, y) CBM.shockwave(x, y, 0.5, 1.2) end)
gone("ice", "Freezes what is near", "", function(b, x, y) CBM.freezeArea(x, y, 0.7) end)
gone("zap", "Zaps an enemy", "", function(b, x, y) CBM.lightning(x, y, 1, 18, 5) end)
gone("hurt", "Hurts all enemies", "A little", function() CBM.eachEnemy(function(e) CBM.hurt(e, 1) end) end)
gone("heal", "Heals all enemies", "Mean", function() CBM.eachEnemy(function(e) if type(e.strength) == "number" then e.strength = math.min(Cheat.full(e), e.strength + 3) end end) end)
gone("slow", "Slow motion", "For a blink", function() CBM.slowTime(0.3, 0.5) end)
broken:head("Leaves something behind")
gone("back", "Comes back", "After four seconds, at the same place", function(b, x, y) CBM.after(4, function() CBM.particles("telepodEffect2", x, y, 4); spawn(b.definition, x, y, { angle = b.angle }) end) end)
gone("bits", "Falls into pieces", "Three small balls of the same stuff", function(b, x, y)
  local m = string.match(b.definition, "_(WOOD)_") or string.match(b.definition, "_(LIGHT)_") or "ROCK"
  if string.find(b.definition, "ROUND_2X2") then return end
  for i = -1, 1 do spawn("BLOCK_" .. m .. "_ROUND_2X2_1", x + i * 0.12, y, { vx = i * 0.8, vy = -0.8, life = 15 }) end
end)
gone("glass", "Turns to glass", "The second time it is really gone", function(b, x, y) if not string.find(b.definition, "_LIGHT_") then local d = string.gsub(string.gsub(b.definition, "_WOOD_", "_LIGHT_"), "_ROCK_", "_LIGHT_"); if d ~= b.definition and blockTable.blocks[d] then spawn(d, x, y, { angle = b.angle }) end end end)
gone("tnt", "TNT", "One in four", function(b, x, y) if math.random() < 0.25 then spawn("BLOCK_TNT_3X3", x, y) end end)
gone("enemy", "An enemy", "One in five", function(b, x, y) if math.random() < 0.2 then spawn("LEVELGOAL_PIG_TUSKENRAIDER", x, y) end end)
gone("bird", "A bird", "One in five, for your next shots", function(b, x, y) if math.random() < 0.2 then local o = currentBirdName and objects.world[currentBirdName] or flyingBird; if o then CBM.addBird(o.definition) end CBM.particles("claimStars", x, y, 8) end end)
gone("points", "1,000 extra points", "", function(b, x, y) addScore(1000, x, y) end, true)
gone("coins", "One coin", "Real coins for the shop", function(b, x, y) SettingsWrapper:addAmount("credits", 1); CBM.particles("coinBuff", x, y, 3) end, true)
gone("smoke", "A cloud of smoke", "", function(b, x, y) CBM.particles("smokeBuff", x, y, 10) end)

---------------------------------------------------------------- behaviours
Cheat.behaviourPage(minds, "bb", { portal = true })

---------------------------------------------------------------- turn them into something
local function same(id, mat, name, about) turn:action("turn_" .. id, name, about, function()
  Cheat.eachBasic(function(o) local d = string.gsub(o.definition, "_%u+_", "_" .. mat .. "_", 1); if d ~= o.definition and blockTable.blocks[d] then CBM.remake(o, d) end end)
end) end
turn:head("Same shape, other material")
same("wood", "WOOD", "Wood", "Every wood, glass and stone block")
same("glass", "LIGHT", "Glass", "Very easy to break")
same("stone", "ROCK", "Stone", "Hard and heavy")
turn:head("Something else")
for _, t in ipairs(Cheat.things) do turn:action("turn_" .. t[1], t[2], "Every wood, glass and stone block", function() Cheat.eachBasic(function(o) CBM.remake(o, t[1]) end) end) end
turn:action("turn_birds", "Birds", "A different one each time", function() Cheat.eachBasic(function(o) CBM.remake(o, CBM.pick(CBM.birdList).def) end) end)
turn:action("turn_mix", "Anything", "Pure chaos", function() Cheat.eachBasic(function(o) CBM.remake(o, CBM.pick(Cheat.things)[1]) end) end)

---------------------------------------------------------------- do it now
local function act(id, name, about, fn) now:action("now_b_" .. id, name, about, fn) end
local function all(id, name, about, fn) act(id, name, about, function() Cheat.eachBlock(function(o) if o.x then fn(o) end end) end) end
local function statics(fn) local l = {}; for _, o in pairs(objects.world) do if o.name and o.definition and string.find(o.definition, "STATIC") and (o.density or 0) == 0 then l[#l + 1] = o end end for _, o in ipairs(l) do fn(o) end end
now:head("Health")
all("break", "Break everything", "", function(o) destroyObject(o.name) end)
all("half", "Damage everything", "Half of their health is gone", function(o) CBM.hurt(o, (o.strength or 0) * 0.5) end)
all("repair", "Repair everything", "As good as new", function(o) o.strength = Cheat.full(o); pcall(function() local d = getDamageSprite(o, blockTable.blocks); if d and d.sprite then o.damageSprite, o.sprite = d.sprite, d.sprite; setSprite(o.name, d.sprite) end end) end)
act("clear", "Remove wood, glass and stone", "", CBM.actions.clear_blocks)
all("vanish", "Remove everything loose", "Only enemies and platforms stay", Cheat.vanish)
act("tnt", "Set off all TNT", "Boom", function() Cheat.eachBlock(function(o) if blockTable.blocks[o.definition].explosionForce then destroyObject(o.name) end end) end)
act("notnt", "Remove all TNT", "Safe again", function() Cheat.eachBlock(function(o) if blockTable.blocks[o.definition].explosionForce then Cheat.vanish(o) end end) end)
all("freeze", "Freeze everything", "The next touch breaks it", function(o) pcall(actions.freezeObject, o.name) end)
now:head("Throw them")
all("up", "Into the sky", "", function(o) CBM.setVelocity(o, 0, -4) end)
all("right", "To the right", "", function(o) CBM.setVelocity(o, 4, -0.8) end)
all("left", "To the slingshot", "", function(o) CBM.setVelocity(o, -4, -1.2) end)
all("scatter", "In all directions", "", function(o) local a = random(0, 2 * pi); CBM.setVelocity(o, cos(a) * 3.5, sin(a) * 3.5 - 1) end)
all("nudge", "A little push", "Dominoes", function(o) push(o, 0.7, -0.1) end)
all("spin", "Spin them", "", function(o) pcall(setSleeping, o.name, false); pcall(setAngularVelocity, o.name, 20) end)
all("stop", "Stop them", "", function(o) CBM.setVelocity(o, 0, 0); pcall(setAngularVelocity, o.name, 0) end)
now:head("Move them")
all("lift", "Lift everything", "One metre up", function(o) setPosition(o.name, o.x, o.y - 1) end)
all("quarter", "Turn each one a quarter", "", function(o) setRotation(o.name, (o.angle or 0) + pi / 2); pcall(setSleeping, o.name, false) end)
act("flip", "Turn the building over", "The top comes down", function() local lo, hi = 1e9, -1e9; CBM.loose(function(o) lo, hi = math.min(lo, o.y), math.max(hi, o.y) end); CBM.loose(function(o) setPosition(o.name, o.x, lo + hi - o.y); setRotation(o.name, -(o.angle or 0)); pcall(setSleeping, o.name, false) end) end)
act("mirror", "Mirror the building", "Left becomes right", function() local x = Cheat.middle(); CBM.loose(function(o) setPosition(o.name, 2 * x - o.x, o.y); setRotation(o.name, -(o.angle or 0)); pcall(setSleeping, o.name, false) end) end)
act("mouse", "Bring them here", "To the mouse when you use a key", function() local x, y = Cheat.spot(); local i = 0; Cheat.eachBasic(function(o) setPosition(o.name, x + (i % 6 - 2.5) * 0.45, y - math.floor(i / 6) * 0.45); CBM.setVelocity(o, 0, 0); i = i + 1 end) end)
all("hold", "Hang everything up", "It stays where it is", function(o) CBM.hold(o, true) end)
all("letgo", "Let everything go", "", function(o) CBM.hold(o, false); pcall(setSleeping, o.name, false) end)
now:head("Change them")
act("grow", "Larger", "Wood, glass and stone, half as large again", function() Cheat.eachBasic(function(o) CBM.resize(o, 1.5) end) end)
act("shrink", "Smaller", "Wood, glass and stone, two thirds", function() Cheat.eachBasic(function(o) CBM.resize(o, 0.66) end) end)
act("double", "Double them", "A second one above each", function() Cheat.eachBasic(function(o) spawn(o.definition, o.x, o.y - 0.5, { angle = o.angle }) end) end)
act("glue", "Glue the building together", "Neighbours hold on to each other", function()
  local l = {}; Cheat.eachBlock(function(o) l[#l + 1] = o end)
  local n = 0
  for i = 1, #l do for k = i + 1, #l do local a, b = l[i], l[k]; if n < 150 and (a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 < 0.4 then CBM.tie(a, b, "glue"); n = n + 1 end end end
end)
act("springs", "Tie the building with springs", "Wobbly", function() local l = {}; Cheat.eachBasic(function(o) l[#l + 1] = o end); for i = 2, math.min(60, #l) do CBM.tie(l[i - 1], l[i], "spring") end end)
all("cut", "Cut everything loose", "Ropes, hinges and glue are gone", function(o) pcall(removeJointsFromObject, o.name) end)
now:head("Platforms")
act("noplatforms", "Take the platforms away", "Everything on them falls", function() statics(function(o) CBM.particles("smokeBuff", o.x, o.y, 4); destroyObject(o.name, true, true) end); CBM.loose(function(o) pcall(setSleeping, o.name, false) end) end)
act("platup", "Platforms up", "Half a metre", function() statics(function(o) setPosition(o.name, o.x, o.y - 0.5) end); CBM.loose(function(o) setPosition(o.name, o.x, o.y - 0.52); pcall(setSleeping, o.name, false) end) end)
act("platjump", "Platforms jump", "Everything on them flies up", function() statics(function(o) local y = o.y; CBM.task(0.4, function(dt, t) if objects.world[o.name] then setPosition(o.name, o.x, y - 0.3 * sin(t / 0.4 * pi)) end end, function() if objects.world[o.name] then setPosition(o.name, o.x, y) end end) end); CBM.loose(function(o) push(o, 0, -2) end) end)
