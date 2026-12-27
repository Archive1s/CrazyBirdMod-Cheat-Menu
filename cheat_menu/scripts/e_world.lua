-- Cheat menu, part 5: gravity, walls, weather, disasters, chaos mode and ready-made worlds.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, push, spawn, random, num, on = CBM.alive, CBM.push, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local cos, sin, pi, sqrt = math.cos, math.sin, math.pi, math.sqrt
local p = Cheat.world
local worlds = p:sub("Ready-made worlds", "Moon, underwater, pinball, zombies and many more")
local chaos = p:sub("Chaos mode", "A surprise every few seconds")
local grav = p:sub("Gravity tricks", "Towards the mouse, spinning, sideways and more")
local dis = p:sub("Disasters", "Meteors, lightning, lasers from the sky, volcanoes")
local rain = p:sub("Weather and rain", "Let anything fall from the sky")
p:head("The whole level")
local skip = {}
for _, r in ipairs(CBM.config.catalog) do if r.group == "World" and not Cheat.blockTools[r.id] then skip[r.id] = 1 end end
p:tools("World", skip)
p:head("Explosions")
p:tools("Explosions")
p:head("Chaos")
p:tools("Chaos")
p:head("Walls around the picture")
local function wall(id, name, about, fn) p:toggle("wall_" .. id, name, about, { frame = function() local x1, y1, x2, y2 = CBM.screenBox(); CBM.loose(function(o) fn(o, x1, y1, x2, y2) end); if alive(flyingBird) and flyingBird.x then fn(flyingBird, x1, y1, x2, y2) end end }) end
wall("right", "Right wall", "Things bounce back at the right edge", function(o, x1, y1, x2) if o.x > x2 - 0.2 * U and (o.xVel or 0) > 0 then CBM.setVelocity(o, -Cheat.vx(o), Cheat.vy(o)) end end)
wall("left", "Left wall", "Things bounce back at the left edge", function(o, x1) if o.x < x1 + 0.2 * U and (o.xVel or 0) < 0 then CBM.setVelocity(o, -Cheat.vx(o), Cheat.vy(o)) end end)
wall("top", "Ceiling", "Things bounce back at the top", function(o, x1, y1) if o.y < y1 + 0.2 * U and (o.yVel or 0) < 0 then CBM.setVelocity(o, Cheat.vx(o), -Cheat.vy(o)) end end)
wall("floor", "Bouncy floor", "The ground is a trampoline", function(o) if o.y > -0.3 * U and Cheat.vy(o) > 0.4 then CBM.setVelocity(o, Cheat.vx(o), -Cheat.vy(o) * 0.95) end end)

---------------------------------------------------------------- gravity
local G = CBM.normalGravity or 1.7
local function bend(id, name, about, fn)
  grav:toggle("grav_" .. id, name, about, function(v) CBM.bendGravity("grav_" .. id, v and fn or nil) end)
end
grav:info("Several of these add up", function() return "" end)
bend("left", "To the left", "", function() return -G, 0 end)
bend("right", "To the right", "", function() return G, 0 end)
bend("up", "Up", "", function() return 0, -G end)
bend("down", "Three times as strong", "", function() return 0, 3 * G end)
bend("zero", "None at all", "Weightless", function() return 0, 0 end)
bend("mouse", "Towards the mouse", "Everything falls where you point", function() local x, y = CBM.cursorWorld(); local mx, my = Cheat.middle(); local dx, dy = Cheat.dir(mx, my, x, y); return dx * G, dy * G end)
bend("spin", "Spinning", "The direction turns all the time", function() local t = CBM.state.t * 0.9; return cos(t) * G, sin(t) * G end)
bend("swing", "Ship at sea", "Left and right, left and right", function() return sin(CBM.state.t * 1.3) * 0.76 * G, G end)
bend("pulse", "Heartbeat", "Strong, weak, strong, weak", function() return 0, G * (0.1 + 1.8 * math.abs(sin(CBM.state.t * 1.7))) end)
bend("flips", "Up and down", "Changes every three seconds", function() return 0, math.floor(CBM.state.t / 3) % 2 == 0 and G or -G end)
bend("dice", "Any direction", "A new one every two seconds", function(dt) if not Cheat.dice or CBM.every("dice", 2, dt) then local a = random(0, 2 * pi); Cheat.dice = { cos(a) * G, sin(a) * G } end return Cheat.dice[1], Cheat.dice[2] end)
bend("bird", "Towards your bird", "The bird is a planet", function() local b = flyingBird; if not alive(b) or not b.x then return 0, G end local mx, my = Cheat.middle(); local dx, dy = Cheat.dir(mx, my, b.x, b.y); return dx * G, dy * G end)
bend("keys", "With the arrow keys", "Hold an arrow key to change where down is", function()
  if keyHold.LEFT then return -G, 0 elseif keyHold.RIGHT then return G, 0 elseif keyHold.UP then return 0, -G end return 0, G
end)

---------------------------------------------------------------- disasters
local function where() local e = Cheat.anyEnemy(); if e then return e.x + random(-1.6, 1.6) * U, e.y end local x1, _, x2 = CBM.screenBox(); return random(x1 + 2 * U, x2), -U end
local function sky() local _, y1 = CBM.screenBox(); return y1 - 0.4 * U end
local function disaster(id, name, about, seconds, fn) dis:toggle("dis_" .. id, name, about, { frame = function(dt) if CBM.every("dis_" .. id, seconds / num("dis_speed", 1), dt) then local x, y = where(); fn(x, y, dt) end end }) end
local function one(o) local l = {}; CBM.loose(function(q) l[#l + 1] = q end); return #l > 0 and CBM.pick(l) or nil end
dis:slider("dis_speed", "How often", "For all of these", 0.25, 8, 0.25, 1)
dis:slider("dis_power", "How strong", "For all of these", 0.25, 4, 0.25, 1)
local function K() return num("dis_power", 1) end
dis:head("From the sky")
disaster("meteor", "Meteor shower", "Burning rocks that explode", 0.7, function(x) local o = spawn(Cheat.ROCK, x - 1.5 * U, sky(), { vx = 1.8, vy = 4.3, life = 8 }); if o then CBM.task(4, function(dt, t) if not alive(o) then return false end if CBM.every("m" .. o.name, 0.05, dt) then CBM.particles("tatooineFire", o.x, o.y, 1) end if t > 0.3 and Cheat.speed(o) < 2 then return false end end, function() if alive(o) then CBM.explode(o.x, o.y, 0.9 * K(), 1.1); destroyObject(o.name, true, true) end end) end end)
disaster("lightning", "Thunderstorm", "Lightning strikes again and again", 1.2, function(x, y) CBM.zap(x, sky(), x, y); CBM.zap(x + 0.1 * U, sky(), x, y); CBM.near(x, y, 0.8, function(o) CBM.hurt(o, 45 * K()); push(o, 0, -1) end); CBM.paint(0.15, function(q) CBM.rect(1, 1, 1, 0.35 * (1 - q), 0, 0, screenWidth, screenHeight) end) end)
disaster("laser", "Laser from the sky", "Somebody up there is aiming", 1.5, function(x) local top = sky(); CBM.beam(x, top, 0, 1, -top / U, 60 * K(), 0.12) end)
disaster("bombs", "Air raid", "A row of bombs from left to right", 5, function() local x1, _, x2 = CBM.screenBox(); local from = levelStartPosition.x + 2.5 * U; for i = 0, 11 do CBM.after(i * 0.12, function() spawn(Cheat.TNT, from + (x2 - from) * i / 11, sky(), { vy = 2.5, vx = 0.8 }) end) end end)
disaster("saucers", "Falling furniture", "Whatever is lying around up there", 0.8, function(x) spawn(CBM.pick(Cheat.things)[1], x, sky(), { angle = random(0, 6), life = 25 }) end)
disaster("drop", "Invasion", "Three enemies land", 6, function(x) for i = -1, 1 do spawn(Cheat.PIG, x + i * 0.5 * U, sky()) end end)
dis:head("On the ground")
disaster("blasts", "Mine field", "Explosions out of nowhere", 0.9, function(x, y) CBM.explode(x, y, 0.8 * K(), 1.1) end)
disaster("volcano", "Volcano", "Rocks shoot up between the enemies", 0.25, function() local x = Cheat.middle(); local o = spawn(Cheat.PEBBLE, x + random(-0.2, 0.2) * U, -0.3 * U, { vx = random(-1.6, 1.6), vy = -random(3.4, 4.7), life = 6 }); CBM.particles("tatooineFire", x, -0.2 * U, 2) end)
disaster("holes", "Black holes", "They open for a moment", 3, function(x, y) CBM.blackHole(x, y - 0.5 * U, 0.8 * K(), 1.8, 1.4) end)
disaster("wave", "Tidal wave", "A wall of force rolls through the level", 6, function()
  local x1, _, x2 = CBM.screenBox(); local x = x1
  CBM.task(2.2, function(dt) x = x + (x2 - x1) / 2.2 * dt; CBM.loose(function(o) if math.abs(o.x - x) < 0.5 * U then push(o, 14 * K() * dt, -9 * K() * dt) end end) end)
  CBM.paint(2.2, function(q) local sx = q * screenWidth; for i = 0, 5 do CBM.rect(0.35, 0.65, 1, 0.12, sx - i * 14, screenHeight * (0.35 + i * 0.03), 60, screenHeight) end end)
end)
disaster("gusts", "Gusts of wind", "Everything is blown aside", 2.5, function() local way = math.random() < 0.7 and 1 or -1; CBM.task(0.7, function(dt) CBM.loose(function(o) push(o, way * 5 * K() * dt, -1.2 * dt) end) end); for i = 1, 8 do local x1, y1, x2, y2 = CBM.screenBox(); CBM.particles("leafExplosion_1", random(x1, x2), random(y1, 0), 2) end end)
dis:head("Strange things")
disaster("ice", "Ice age", "Something freezes every moment", 1, function(x, y) CBM.freezeArea(x, y, 0.8) end)
disaster("shrink", "Shrink ray", "Something shrinks every moment", 0.7, function() local o = one(); if o then CBM.particles("energySparkBuff", o.x, o.y, 5); CBM.resize(o, 0.6) end end)
disaster("grow", "Growth ray", "Something grows every moment", 0.9, function() local o = one(); if o and (o.cbmSize or 1) < 3 then CBM.particles("energySparkBuff", o.x, o.y, 5); CBM.resize(o, 1.5) end end)
disaster("swap", "Teleport accident", "Two things change places", 1.2, function() local a, b = one(), one(); if a and b and a ~= b then local x, y = a.x, a.y; setPosition(a.name, b.x, b.y); setPosition(b.name, x, y); CBM.particles("telepodEffect1", a.x, a.y, 5); CBM.particles("telepodEffect1", x, y, 5) end end)
disaster("change", "Bad magic", "Something turns into something else", 1, function() local o = one(); if o and not o.levelGoal then CBM.particles("crystalBlueBuff", o.x, o.y, 8); CBM.remake(o, CBM.pick(Cheat.things)[1]) end end)
disaster("time", "Time quake", "Time runs fast, slow, fast", 1.5, function() CBM.setTimeScale("quake", CBM.pick({ 0.25, 0.5, 1, 1.8, 2.6 })); CBM.after(1.4, function() CBM.setTimeScale("quake", nil) end) end)

---------------------------------------------------------------- rain
rain:toggle("rain", "Let it rain", "The things chosen below fall from the sky")
rain:choice("rain_what", "What falls", "", Cheat.withThings({ Cheat.BALL, "Hail" }))
rain:slider("rain_rate", "Per second", "", 0.5, 20, 0.5, 4)
rain:slider("rain_life", "Seconds they stay", "", 2, 60, 1, 8)
rain:slider("rain_size", "Size", "", 0.4, 3, 0.1, 1)
rain:slider("rain_speed", "Speed", "How fast they come down", 0, 4.5, 0.25, 1)
rain:choice("rain_where", "Where", "", { { "all", "Everywhere" }, { "enemies", "On the enemies" }, { "mouse", "At the mouse" }, { "sling", "On you" } })
CBM.on("update", function(dt)
  if not on("rain") or not CBM.inLevel() or not CBM.every("rain", 1 / num("rain_rate", 4), dt) then return end
  local x1, y1, x2 = CBM.screenBox()
  local x, w = random(x1 + 1 * U, x2), F.rain_where
  if w == "enemies" then local e = Cheat.anyEnemy(); if e then x = e.x + random(-0.3, 0.3) * U end
  elseif w == "mouse" then x = CBM.cursorWorld() + random(-0.3, 0.3) * U elseif w == "sling" then x = levelStartPosition.x + random(-0.8, 0.8) * U end
  local o = spawn(F.rain_what or Cheat.BALL, x, y1 - 0.3 * U, { vy = num("rain_speed", 1), life = num("rain_life", 8) })
  if o and num("rain_size", 1) ~= 1 then CBM.resize(o, num("rain_size", 1)) end
end)
rain:head("Only for the eyes")
local AIR = { snow = "snowBuff", rain = "waterSplash", leaves = "leafExplosion_1", fire = "tatooineFire", bubbles = "bubblePopBuff", stars = "levelCompleteStars1", crystals = "crystalBlueBuff", sparks = "energySparkBuff", coins = "coinBuff", smoke = "smokeBuff", ice = "iceExplosion" }
rain:choice("air", "In the air", "Nothing gets hurt", { { "none", "Nothing" }, { "snow", "Snow" }, { "rain", "Water drops" }, { "leaves", "Leaves" }, { "fire", "Fire" }, { "bubbles", "Bubbles" }, { "stars", "Stars" }, { "crystals", "Crystals" }, { "sparks", "Sparks" }, { "coins", "Coins" }, { "smoke", "Fog" }, { "ice", "Ice splinters" } })
rain:slider("air_amount", "How much", "", 1, 20, 1, 6)
CBM.on("update", function(dt)
  local a = AIR[F.air]
  if a and CBM.inLevel() and CBM.every("air", 0.5 / num("air_amount", 6), dt) then local x1, y1, x2 = CBM.screenBox(); CBM.particles(a, random(x1, x2), random(y1, y1 * 0.2), 1) end
end)

---------------------------------------------------------------- worlds: several switches at once
local function apply(set, yes)
  for id, v in pairs(set) do
    local r = CBM.rows[id]
    if r then CBM.setRow(r, yes and v or r.default) elseif Cheat.starWars then CBM.error("cheat menu", "there is no cheat called " .. id) end
  end
end
Cheat.apply = apply
local function world(id, name, about, set) worlds:toggle("world_" .. id, name, about, function(v) apply(set, v) end) end
worlds:head("Places")
world("moon", "Moon", "Everything falls slowly", { gravity = 0.2 })
world("jupiter", "Jupiter", "Everything is heavy", { gravity = 3 })
world("space", "Space", "No gravity, and things bounce", { gravity = 0, world_bounce = 0.4, enemy_bounce = 0.4, bird_bounce = 0.4 })
world("water", "Under water", "Slow, blue and full of bubbles", { gravity = 0.3, fly_feather = true, air = "bubbles", tint_blue = 0.8, tint_green = 0.4, tint_strength = 0.3 })
world("ice", "North pole", "Slippery and snowy", { world_friction = 0, air = "snow", tint_blue = 1, tint_green = 0.9, tint_red = 0.8, tint_strength = 0.15 })
world("hell", "Volcano island", "Fire and flying rocks", { dis_volcano = true, air = "fire", tint_red = 1, tint_strength = 0.2 })
world("rubber", "Rubber world", "Everything bounces", { world_bounce = 0.9, bird_bounce = 0.8, enemy_bounce = 0.8 })
world("upside", "Upside down", "Up is down", { gravity = -1, wall_top = true })
world("storm", "Heavy storm", "Lightning, wind and rain", { dis_lightning = true, dis_gusts = true, air = "rain", tint_strength = 0.3 })
world("haunted", "Haunted house", "Invisible enemies, shivering walls", { mood_invisible = true, blk_shiver = true, tint_strength = 0.45 })
worlds:head("Sizes")
world("giants", "Giants", "Large birds, large enemies", { enemy_size = 2, bird_size = 2.2 })
world("tiny", "Tiny people", "Everybody is half as large", { enemy_size = 0.5, bird_size = 0.5 })
world("david", "David and Goliath", "You are small, they are huge", { enemy_size = 2.6, bird_size = 0.5, enemy_toughness = 3 })
world("bowling", "Bowling", "One heavy ball", { bird_size = 2.6, bird_weight = 10, block_weight = 0.3 })
world("swarm", "Swarm", "Nine little birds with every shot", { multishot = 9, bird_size = 0.6 })
worlds:head("Hard ones")
world("fortress", "Fortress", "Walls like steel", { block_toughness = 10, block_armor = 4 })
world("zombies", "Zombie attack", "They come for you", { mood_zombie = true, enemy_toughness = 3, tint_green = 0.6, tint_strength = 0.2 })
world("bosses", "Boss fight", "Large, tough and shielded", { enemy_size = 1.8, enemy_toughness = 8, eb_shield = true, mood_heal = true })
world("nightmare", "Nightmare", "They shoot, heal and come back", { enemy_toughness = 4, mood_heal = true, eb_shooter = true, gone_back = true, tint_strength = 0.35 })
world("hydra", "Hydra", "Two for every one you beat", { gone_two = true })
world("shy", "Catch me", "Enemies jump away from birds", { eb_dodge = true, mood_panic = true })
worlds:head("Easy ones")
world("glass", "Glass house", "Everything breaks at once", { block_toughness = 0.05, block_armor = 0, one_hit = true })
world("onepunch", "One punch", "Every hit counts", { hit_punch = true, hit_when = "every", one_hit = true })
world("sniper", "Sniper", "Straight, fast and exact", { fly_straight = true, launch_power = 1.2, aim_length = 5 })
world("missiles", "Homing missiles", "They always find somebody", { homing = 1, fly_rocket = true, explosive_birds = true, infinite_birds = true })
world("god", "All powerful", "Endless birds, endless powers", { infinite_birds = true, endless_ability = true, never_fail = true, next_quick = true, all_characters = true })
worlds:head("Films and games")
world("boom", "Action film", "Everything explodes", { explosive_birds = true, explosive_enemies = true, popping_blocks = true, explosion_power = 2, shake_amount = 2 })
world("movie", "Slow motion film", "Black bars and slow time", { game_speed = 0.35, cinema_bars = true })
world("fast", "Fast forward", "Everything in a hurry", { game_speed = 2.2 })
world("pinball", "Pinball", "Birds bounce between four walls", { bird_bounce = 1, wall_left = true, wall_right = true, wall_top = true, wall_floor = true, hit_bounce = true, hit_when = "every" })
world("billiards", "Billiards", "No gravity, four walls", { gravity = 0, wall_left = true, wall_right = true, wall_top = true, wall_floor = true, world_bounce = 0.9, bird_bounce = 0.9, enemy_bounce = 0.9 })
world("matrix", "Digital world", "Green, and slow when it matters", { impact_slowmo = true, tint_green = 1, tint_strength = 0.18, hitboxes = true })
world("bombers", "Bomber squadron", "Birds drop TNT on their way", { fly_drop = Cheat.TNT, infinite_birds = true })
world("mech", "Laser war", "Everybody shoots lasers", { fly_eyes = true, eb_shooter = true })
worlds:head("Silly ones")
world("disco", "Disco", "Everybody dances", { disco = true, mood_dance = true, blk_dance = true })
world("jelly", "Jelly", "Everything wobbles", { mood_breathe = true, blk_breathe = true, world_bounce = 0.6 })
world("paper", "Paper world", "Flat as paper", { mood_flat = true, blk_thin = true })
world("heads", "Big heads", "They only look larger", { mood_big = true })
world("balloons", "Balloon party", "Enemies float away", { mood_balloon = true, air = "stars" })
world("party", "New year's eve", "Fireworks for every hit", { hit_party = true, gone_party = true, tint_strength = 0.4 })
world("earthquake", "Earthquake zone", "Hold on tight", { earthquake = true, shake_amount = 3, dis_wave = true })
world("drunk", "Drunk", "Nothing goes where it should", { fly_wobble = true, aim_shaky = 12, blk_shiver = true, grav_swing = true })
world("magnet", "Magnet storm", "Everything sticks to your bird", { bird_magnet = true, blk_hunt = true })
world("sky", "It rains pigs", "", { rain = true, rain_what = Cheat.PIG, rain_rate = 1 })

---------------------------------------------------------------- chaos: something new every few seconds
local pool = { "fly_zigzag", "fly_cork", "fly_loop", "fly_mouse", "fly_growing", "fly_copies", "fly_eyes", "fly_frost", "fly_saw", "fly_straight", "fly_rocket", "hit_nuke", "hit_chain", "hit_meteor", "hit_hole", "hit_pierce", "hit_split", "hit_jump", "hit_totnt", "hit_toenemy", "hit_grow",
  "mood_panic", "mood_zombie", "mood_dance", "mood_balloon", "mood_huddle", "mood_ring", "mood_swap", "mood_grow", "mood_shrink", "mood_flat", "mood_invisible", "mood_bombs", "mood_rocks", "mood_big", "mood_spin", "blk_float", "blk_shiver", "blk_dance", "blk_jenga", "blk_hunt", "blk_dodge", "blk_breathe", "blk_invisible", "blk_spin", "blk_crumble", "blk_weak",
  "grav_left", "grav_up", "grav_zero", "grav_mouse", "grav_spin", "grav_swing", "grav_pulse", "grav_flips", "dis_meteor", "dis_lightning", "dis_laser", "dis_bombs", "dis_volcano", "dis_holes", "dis_wave", "dis_gusts", "dis_ice", "dis_swap", "dis_change", "dis_time", "dis_drop", "world_moon", "world_rubber", "world_disco", "world_giants", "world_tiny", "world_fast", "world_movie",
  "explosive_birds", "infinite_birds", "tnt_rain", "rock_rain", "tornado", "gone_two", "gone_back", "gone_boom" }
local running = {}
local function surprise()
  local list = {}
  for _, id in ipairs(pool) do if CBM.rows[id] and F[id] ~= true and not running[id] then list[#list + 1] = id end end
  if #list == 0 then return end
  local id = CBM.pick(list)
  local r = CBM.rows[id]
  running[id] = true
  CBM.setRow(r, true)
  CBM.toast(r.name, 3)
  CBM.after(num("chaos_long", 12), function() running[id] = nil; if F[id] == true then CBM.setRow(r, false) end end)
end
CBM.on("levelEnd", function() for id in pairs(running) do running[id] = nil; if F[id] == true then CBM.setRow(CBM.rows[id], false) end end end)
chaos:toggle("chaos", "Chaos mode", "Something new happens again and again", { frame = function(dt) if CBM.every("chaos", num("chaos_every", 8), dt) then for _ = 1, num("chaos_count", 1) do surprise() end end end, on = function() CBM.state.timers.chaos = 1e9 end })
chaos:slider("chaos_every", "Seconds between surprises", "", 2, 60, 1, 8)
chaos:slider("chaos_long", "Seconds each one lasts", "", 2, 60, 1, 12)
chaos:slider("chaos_count", "Surprises at once", "", 1, 5, 1, 1)
chaos:action("chaos_now", "A surprise right now", "Lasts as long as set above", surprise)
chaos:action("chaos_five", "Five surprises right now", "Good luck", function() for _ = 1, 5 do surprise() end end)
chaos:info("Possible surprises", function() return #pool end)
