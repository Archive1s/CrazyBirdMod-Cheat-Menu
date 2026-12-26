-- Cheat menu, part 3: enemies.
local Cheat, F = Cheat, CBM.features
local alive, push, spawn, random, num, on = CBM.alive, CBM.push, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi, sqrt = math.cos, math.sin, math.pi, math.sqrt
local p = Cheat.enemies
local each = p:sub("Every enemy one by one", "Size, health, weight and more for each kind of enemy")
local moods = p:sub("What enemies do", "God mode, panic, dancing, zombies and more")
local gone = p:sub("When an enemy is defeated", "Explode, drop TNT, come back and more")
local minds = p:sub("Behaviours", "23 abilities for all enemies, with their settings")
local now = p:sub("Do it now", "Kill, heal, throw, stack or swap all enemies")
p:head("All enemies")
p:tools("Enemies")

---------------------------------------------------------------- one kind at a time
local enemyNames = {}
for _, g in ipairs(CBM.pieces) do if g.name == "Enemies" then enemyNames = g.list end end
Cheat.enemyNames = enemyNames
local small = {}
for _, e in ipairs(enemyNames) do
  local def, name = e[1], e[2]
  local q = each:sub(name)
  q.named = true
  q:action("e_" .. def .. "_add", "Add one", "Drops in, at the mouse when you use a key", function() local x, y = Cheat.spot(); spawn(def, x, y) end)
  q:action("e_" .. def .. "_all", "Turn every enemy into it", "All others are gone", function() CBM.eachEnemy(function(o) if o.definition ~= def then CBM.remake(o, def) end end) end)
  q:action("e_" .. def .. "_none", "Defeat all of this kind", "The others stay", function() CBM.eachEnemy(function(o) if o.definition == def then o.cbmShield = nil; destroyObject(o.name) end end) end)
  Cheat.tune(q, "blocks", def, "size", "Size", "How large it is", 0.3, 5, 0.1)
  Cheat.tune(q, "blocks", def, "strength", "Health", "How much it can take", 0.05, 50, 0.05)
  Cheat.tune(q, "blocks", def, "defence", "Armour", "Hits weaker than this do nothing", 0, 20, 0.1)
  Cheat.tune(q, "blocks", def, "density", "Weight", "Heavy ones are hard to push", 0.1, 20, 0.1)
  Cheat.tune(q, "blocks", def, "restitution", "Bounce", "How well it bounces", 0, 8, 0.25)
  Cheat.tune(q, "blocks", def, "friction", "Grip", "Low values make it slide", 0, 5, 0.1)
  Cheat.tune(q, "blocks", def, "destroyedScoreInc", "Points", "What you get for it", 0, 50, 0.5)
end

---------------------------------------------------------------- what they do
local function each_(fn) return function(dt) CBM.eachEnemy(function(o) if o.x then fn(o, dt) end end) end end
local function mood(id, name, about, fn, off) return moods:toggle("mood_" .. id, name, about, { frame = each_(fn), off = off and function() CBM.eachEnemy(off) end }) end
moods:head("Can't be beaten")
mood("god", "God mode", "Nothing can hurt them", function(o) if not o.cheatDefence then o.cheatDefence = { o.defence }; o.defence = 1e9 end end, function(o) if o.cheatDefence then o.defence = o.cheatDefence[1] or 0; o.cheatDefence = nil end end)
mood("heal", "Heal quickly", "Ten seconds and they are as good as new", function(o, dt) if type(o.strength) == "number" then o.strength = math.min(Cheat.full(o), o.strength + Cheat.full(o) * 0.1 * dt) end end)
mood("poison", "Poisoned", "They lose health all the time", function(o, dt) if CBM.every("poison" .. o.name, 0.5, dt) then CBM.particles("bubblePopBuff", o.x, o.y - 0.2, 1); CBM.hurt(o, Cheat.full(o) * 0.05) end end)
moods:head("How they move")
mood("frozen", "Nailed in place", "They can't move at all", function(o) if not o.cbmHeld then CBM.hold(o, true) end end, function(o) CBM.hold(o, false) end)
mood("panic", "Panic", "They run away from your bird", function(o, dt)
  local b = alive(flyingBird) and flyingBird; local way = b and b.x and b.x > o.x and -1 or 1
  if math.abs(o.xVel or 0) < 2 then push(o, way * 9 * dt, 0) end
  if CBM.every("panic" .. o.name, 0.7, dt) then push(o, 0, -1) end
end)
mood("zombie", "Zombies", "They walk towards the slingshot", function(o, dt) if (o.xVel or 0) > -0.7 then push(o, -7 * dt, 0) end if CBM.every("zombie" .. o.name, 1.1, dt) then push(o, -0.2, -0.9) end end)
mood("dance", "Dance", "All of them, to the same beat", function(o) local t = CBM.state.t * 4.4; local beat = math.floor(t); if o.cheatBeat ~= beat then o.cheatBeat = beat; push(o, beat % 2 == 0 and 0.45 or -0.45, -0.95); pcall(setAngularVelocity, o.name, beat % 2 == 0 and 7 or -7) end end)
mood("balloon", "Float away", "Like balloons", function(o, dt) push(o, sin(CBM.state.t * 2 + o.x * 5) * 0.8 * dt, -(CBM.gravity() + 0.25) * dt) end)
mood("spin", "Spin", "Round and round", function(o) pcall(setSleeping, o.name, false); pcall(setAngularVelocity, o.name, 14) end)
mood("shiver", "Shiver", "They are cold", function(o, dt) push(o, random(-22, 22) * dt, random(-10, 6) * dt) end)
mood("mouse", "Come to the mouse", "They fly to where you point", function(o, dt) local x, y = CBM.cursorWorld(); local dx, dy, d = Cheat.dir(o.x, o.y, x, y); if d > 0.3 then push(o, dx * 9 * dt, (dy * 9 - CBM.gravity()) * dt) end end)
mood("shy", "Afraid of the mouse", "They jump away from your pointer", function(o, dt) local x, y = CBM.cursorWorld(); local dx, dy, d = Cheat.dir(x, y, o.x, o.y); if d < 1.1 then push(o, dx * 20 * dt, (dy * 20 - 8) * dt) end end)
mood("huddle", "Huddle together", "They pull each other in", function(o, dt) local x, y = Cheat.middle(); local dx, dy, d = Cheat.dir(o.x, o.y, x, y); if d > 0.3 then push(o, dx * 7 * dt, dy * 7 * dt) end end)
mood("apart", "Can't stand each other", "They push each other away", function(o, dt) for _, q in ipairs(CBM.enemiesAlive()) do if q ~= o then local dx, dy, d = Cheat.dir(q.x, q.y, o.x, o.y); if d < 0.9 and d > 0 then push(o, dx * 14 * dt, dy * 14 * dt) end end end end)
mood("ring", "Fly in a circle", "Around the place where they were", function(o, dt)
  o.cheatRing = o.cheatRing or { o.x, o.y, random(0, 6) }; local r = o.cheatRing; r[3] = r[3] + 2.4 * dt
  CBM.setVelocity(o, (r[1] + cos(r[3]) * 0.7 - o.x) * 6, (r[2] - 0.7 + sin(r[3]) * 0.7 - o.y) * 6)
end, function(o) o.cheatRing = nil end)
mood("jumpy", "Jump when you shoot", "Every shot scares them", function(o) if o.cheatShots ~= CBM.state.launches then if o.cheatShots then push(o, random(-0.8, 0.8), -2.8) end o.cheatShots = CBM.state.launches end end)
moods:toggle("mood_swap", "Change places", "Every four seconds", { frame = function(dt)
  if not CBM.every("mood_swap", 4, dt) then return end
  local l = CBM.enemiesAlive(); if #l < 2 then return end
  local fx, fy = l[1].x, l[1].y
  for i = 1, #l do local a, b = l[i], l[i + 1]; CBM.particles("telepodEffect1", a.x, a.y, 4); setPosition(a.name, b and b.x or fx, b and b.y or fy) end
end })
moods:head("How they look")
mood("grow", "Grow all the time", "Up to four times the size", function(o, dt) if CBM.every("egrow" .. o.name, 0.5, dt) and (o.cbmSize or 1) < 4 then CBM.resize(o, 1.06) end end)
mood("shrink", "Shrink all the time", "Down to a third", function(o, dt) if CBM.every("eshrink" .. o.name, 0.5, dt) and (o.cbmSize or 1) > 0.33 then CBM.resize(o, 0.95) end end)
mood("big", "Big heads", "They only look larger", function(o) CBM.scalePicture(o, 2) end, function(o) CBM.scalePicture(o, 1) end)
mood("flat", "Pancakes", "Flat as paper", function(o) CBM.scalePicture(o, 1.5, 0.45) end, function(o) CBM.scalePicture(o, 1) end)
mood("breathe", "Jelly", "They wobble", function(o) local k = sin(CBM.state.t * 9 + o.x * 4) * 0.25; CBM.scalePicture(o, 1 + k, 1 - k) end, function(o) CBM.scalePicture(o, 1) end)
mood("invisible", "Invisible", "You have to guess", function(o) pcall(setVisible, o.name, false) end, function(o) pcall(setVisible, o.name, true) end)
mood("burn", "On fire", "Fire all around them", function(o, dt) if CBM.every("burn" .. o.name, 0.12, dt) then CBM.particles("tatooineFire", o.x, o.y, 1) end end)
moods:head("What they do to you")
mood("bombs", "Drop bombs", "TNT falls out every few seconds", function(o, dt) if CBM.every("bombs" .. o.name, 5, dt) then spawn("BLOCK_TNT_3X3", o.x + random(-0.3, 0.3), o.y - 0.5) end end)
mood("rocks", "Throw rocks at the slingshot", "Watch out", function(o, dt) if CBM.every("rocks" .. o.name, 3.5, dt) then local dx, dy = Cheat.dir(o.x, o.y, levelStartPosition.x, levelStartPosition.y); spawn("BLOCK_ROCK_ROUND_2X2_1", o.x - 0.3, o.y - 0.3, { vx = dx * 4, vy = dy * 4 - 1.5, life = 6 }) end end)

---------------------------------------------------------------- when one is defeated
local function last(id, name, about, fn) gone:toggle("gone_" .. id, name, about, { gone = function(o) if o.x then fn(o, o.x, o.y) end end }) end
gone:head("Blasts and magic")
last("boom", "Explodes", "Takes the others along", function(o, x, y) CBM.explode(x, y, 1.6, 1.6) end)
last("wave", "Shock wave", "Pushes everything away", function(o, x, y) CBM.shockwave(x, y, 1, 2) end)
last("ice", "Freezes everything around", "Turns it to ice", function(o, x, y) CBM.freezeArea(x, y, 1.4) end)
last("zap", "Lightning strikes the next one", "One after the other", function(o, x, y) CBM.lightning(x, y, 1, 60, 9) end)
last("hole", "Black hole", "Swallows what is near", function(o, x, y) CBM.blackHole(x, y, 1, 2.2, 1.6, 1) end)
last("flip", "Turns gravity around", "For a second", function() CBM.gravityFlip(1) end)
last("slow", "Slow motion", "Enjoy the moment", function() CBM.slowTime(0.2, 1.4) end)
last("quake", "Earthquake", "Everything jumps", function() CBM.actions.shake() end)
last("weak", "The others get weaker", "They lose half their health", function() CBM.eachEnemy(function(e) if type(e.strength) == "number" then e.strength = e.strength / 2 end end) end)
last("all", "All others fall as well", "One is enough", function() CBM.after(0.2, CBM.actions.win) end)
gone:head("Leaves something behind")
last("tnt", "TNT", "One crate", function(o, x, y) spawn("BLOCK_TNT_3X3", x, y - 0.1) end)
last("rock", "A boulder", "It turns to stone", function(o, x, y) spawn("BLOCK_ROCK_ROUND_4X4_1", x, y) end)
last("bird", "A bird", "One of yours, ready to shoot", function(o, x, y) local b = currentBirdName and objects.world[currentBirdName] or flyingBird; if b then CBM.addBird(b.definition) end CBM.particles("claimStars", x, y, 8) end)
last("two", "Two small ones", "Until they are too small", function(o, x, y)
  local s = (o.cbmSize or 1) * 0.62; if s < 0.35 then return end
  for i = -1, 1, 2 do local n = spawn(o.definition, x + i * 0.15, y - 0.1, { vx = i * 1.2, vy = -1.6 }); if n then CBM.resize(n, s) end end
end)
last("back", "Comes back", "After three seconds, at the same place", function(o, x, y) local d = o.definition; CBM.after(3, function() CBM.particles("telepodEffect2", x, y, 8); spawn(d, x, y - 0.1) end) end)
last("other", "Somebody else", "A different enemy takes over", function(o, x, y) spawn(CBM.pick({ "LEVELGOAL_PIG_BATTLEDROID", "LEVELGOAL_PIG_TUSKENRAIDER", "LEVELGOAL_PIG_ZAMWESELL", "LEVELGOAL_PIG_GUNRAY" }), x, y - 0.1) end)
last("points", "10,000 extra points", "", function(o, x, y) addScore(10000, x, y); CBM.particles("coinBuff", x, y, 14) end)
last("coins", "50 coins", "Real coins for the shop", function(o, x, y) SettingsWrapper:addAmount("credits", 50); CBM.particles("coinBuff", x, y, 14) end)
last("party", "Fireworks", "", function(o, x, y) for i = 1, 6 do CBM.after(i * 0.12, function() CBM.particles(CBM.pick({ "claimStars", "coinBuff", "energySparkBuff", "crystalBlueBuff" }), x + random(-0.8, 0.8), y - random(0.2, 1.4), 12) end) end end)

---------------------------------------------------------------- behaviours, with their settings
local KEYS = { eb = CBM.enemyBehaviours, bb = CBM.blockBehaviours }
local WHAT = Cheat.withThings()
-- Fills a page with every behaviour of one kind: a switch, and below it the settings.
function Cheat.behaviourPage(page, kind, skip)
  local list = {}
  for id, b in pairs(KEYS[kind]) do if not (skip and skip[id]) then list[#list + 1] = { id, b } end end
  table.sort(list, function(a, b) return a[2].name < b[2].name end)
  local function change()
    local any = false
    for _, x in ipairs(list) do any = any or on(kind .. "_" .. x[1]) end
    CBM.someBehaviour[kind] = any or nil
    CBM.refreshBehaviours(kind == "eb")
  end
  local keys = {}
  for _, x in ipairs(list) do
    local id, b = x[1], x[2]
    page:head(b.name)
    page:toggle(kind .. "_" .. id, b.name, b.about, change)
    keys[id] = {}
    for part in string.gmatch(b.settings or "", "[^;]+") do
      local key, value, label = string.match(part, "^%s*(%w+)=(%S+)%s*(.*)$")
      local a, lo, hi = string.match(value or "", "^([-%d.]+):([-%d.]+):([-%d.]+)$")
      local rid = kind .. "_" .. id .. "_" .. (key or "")
      local function set() if on(kind .. "_" .. id) then change() end end
      if a then
        a, lo, hi = _G.tonumber(a), _G.tonumber(lo), _G.tonumber(hi)
        local whole = a == math.floor(a) and lo == math.floor(lo) and hi == math.floor(hi) and hi - lo >= 3 and not string.find(value, "%.")
        page:slider(rid, label, b.name .. ": " .. string.lower(label), lo, hi, whole and 1 or hi - lo > 10 and 0.5 or 0.1, a, set)
        keys[id][key] = rid
      elseif key == "what" then
        local l = {}
        for _, t in ipairs(WHAT) do if t[1] == value then table.insert(l, 1, t) else l[#l + 1] = t end end
        if not l[1] or l[1][1] ~= value then table.insert(l, 1, { value, value == "current" and "The same bird" or CBM.nameOf(value) }) end
        page:choice(rid, label, b.name .. ": " .. string.lower(label), l, set)
        keys[id][key] = rid
      end
    end
  end
  Cheat[kind] = { list = list, keys = keys }
end
function CBM.chosenBehaviours(kind, wanted)
  local k = Cheat[kind]
  if not k then return end
  for _, x in ipairs(k.list) do
    if on(kind .. "_" .. x[1]) then
      local w = { type = x[1] }
      for key, rid in pairs(k.keys[x[1]]) do local v = F[rid]; if v ~= nil then w[key] = v end end
      wanted[#wanted + 1] = w
    end
  end
end
Cheat.behaviourPage(minds, "eb")

---------------------------------------------------------------- do it now
local function act(id, name, about, fn) now:action("now_e_" .. id, name, about, fn) end
local function all(id, name, about, fn) act(id, name, about, function() CBM.eachEnemy(function(o) if o.x then fn(o) end end) end) end
local function sorted() local l = CBM.enemiesAlive(); table.sort(l, function(a, b) return a.x < b.x end) return l end
now:head("Health")
act("kill", "Defeat all", "You win", CBM.actions.win)
act("killone", "Defeat the nearest", "Nearest to the slingshot", function() local e = CBM.nearestEnemy(levelStartPosition.x, levelStartPosition.y); if e then e.cbmShield = nil; destroyObject(e.name) end end)
act("killhalf", "Defeat every second one", "", function() for i, e in ipairs(sorted()) do if i % 2 == 0 then destroyObject(e.name) end end end)
act("leaveone", "Leave only one", "The last one standing", function() for i, e in ipairs(sorted()) do if i > 1 then destroyObject(e.name) end end end)
all("heal", "Heal all", "Full health", function(o) o.strength = Cheat.full(o) end)
all("weak", "Almost defeated", "One touch is enough", function(o) o.strength = 0.5; o.defence = 0 end)
all("shield", "Give all a shield", "It takes three hits", function(o) CBM.give(o, "shield", { hits = 3 }) end)
all("unshield", "Take all extras away", "Behaviours you gave them", function(o) CBM.give(o) end)
now:head("Throw them")
all("up", "Into the sky", "", function(o) CBM.setVelocity(o, 0, -4.6) end)
all("right", "To the right", "", function(o) CBM.setVelocity(o, 4.5, -1) end)
all("left", "To the slingshot", "", function(o) CBM.setVelocity(o, -4.5, -1.5) end)
all("scatter", "In all directions", "", function(o) local a = random(0, 2 * pi); CBM.setVelocity(o, cos(a) * 4, sin(a) * 4 - 1) end)
all("spin", "Spin them", "", function(o) pcall(setSleeping, o.name, false); pcall(setAngularVelocity, o.name, 40) end)
all("stop", "Stop them", "", function(o) CBM.setVelocity(o, 0, 0); pcall(setAngularVelocity, o.name, 0) end)
now:head("Move them")
all("lift", "Lift them into the air", "Two metres up", function(o) setPosition(o.name, o.x, o.y - 2) end)
act("stack", "Stack them", "One tower of enemies", function() local x, y = Cheat.middle(); local h = 0; for _, o in ipairs(sorted()) do local r = o.radius or 0.2; setPosition(o.name, x, -0.05 - h - r); CBM.setVelocity(o, 0, 0); h = h + 2 * r + 0.01 end end)
act("line", "Line them up", "In front of the slingshot", function() for i, o in ipairs(sorted()) do setPosition(o.name, levelStartPosition.x + 1.6 + i * 0.5, -0.4); CBM.setVelocity(o, 0, 0) end end)
act("mouse", "Bring them here", "To the mouse when you use a key", function() local x, y = Cheat.spot(); for i, o in ipairs(sorted()) do setPosition(o.name, x + ((i - 1) % 4 - 1.5) * 0.4, y - math.floor((i - 1) / 4) * 0.4); CBM.setVelocity(o, 0, 0) end end)
act("shuffle", "Shuffle them", "Everybody gets a new place", function() local l, at = sorted(), {}; for i, o in ipairs(l) do at[i] = { o.x, o.y } end for i, o in ipairs(l) do local k = table.remove(at, math.random(1, #at)); setPosition(o.name, k[1], k[2]) end end)
now:head("Change them")
all("clone", "Double them", "", function(o) spawn(o.definition, o.x + 0.05, o.y - 0.45) end)
all("grow", "Twice the size", "", function(o) CBM.resize(o, 2) end)
all("shrink", "Half the size", "", function(o) CBM.resize(o, 0.5) end)
all("random", "Turn them into others", "Everybody becomes somebody else", function(o) CBM.remake(o, CBM.pick({ "LEVELGOAL_PIG_BATTLEDROID", "LEVELGOAL_PIG_TUSKENRAIDER", "LEVELGOAL_PIG_ZAMWESELL", "LEVELGOAL_PIG_GUNRAY", "LEVELGOAL_PIG_SEBULBA_NORMAL" })) end)
all("ghost", "Copies made of glass", "A glass ball next to each", function(o) spawn("BLOCK_LIGHT_ROUND_4X4_1", o.x + 0.35, o.y - 0.3) end)
all("hold", "Hang them up", "They stay in the air", function(o) CBM.hold(o, true) end)
all("letgo", "Let them go", "", function(o) CBM.hold(o, false) end)
all("tie", "Tie them to springs", "Each one to the next", function() end)
CBM.rows.now_e_tie.run = function() local l = sorted(); for i = 2, #l do CBM.tie(l[i - 1], l[i], "spring") end end
now:head("Attack them")
all("tnt", "TNT on every head", "", function(o) spawn("BLOCK_TNT_3X3", o.x, o.y - 0.6) end)
all("boom", "Blow them up", "", function(o) CBM.explode(o.x, o.y, 1.4, 1.4) end)
all("beam", "Laser from above", "", function(o) CBM.beam(o.x, o.y - 5, 0, 1, 5.2, 70, 0.1) end)
all("rock", "A boulder on every head", "", function(o) spawn("BLOCK_ROCK_ROUND_4X4_1", o.x, o.y - 3, { vy = 4.5, life = 12 }) end)
all("ice", "Freeze them", "", function(o) CBM.freezeArea(o.x, o.y, 0.35) end)
act("zap", "Lightning through all of them", "", function() CBM.lightning(levelStartPosition.x, levelStartPosition.y - 1, 20, 50, 30) end)
