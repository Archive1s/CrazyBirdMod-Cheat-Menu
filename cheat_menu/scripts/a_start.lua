-- Cheat menu, part 1: the pages, and the helpers that all other parts use.
-- The same mod works in Angry Birds Star Wars II and in Angry Birds Seasons. All cheats are written in the metres of Star
-- Wars II. In Seasons everything is ten times as large, so lengths and speeds go through Cheat.CBM, which translates
-- them, and U is how long a metre is where something is added to a place.
Cheat = { air = 0, last = { 0, 0 }, starWars = (CBM.game or "sw2") == "sw2", U = CBM.U or 1, CBM = CBM }
if Cheat.U ~= 1 then
  local C, U = CBM, Cheat.U
  local t = {}
  function t.velocity(o) local x, y = C.velocity(o); return x / U, y / U end
  function t.setVelocity(o, x, y) return C.setVelocity(o, x * U, y * U) end
  function t.push(o, x, y) return C.push(o, x * U, y * U) end
  function t.gravity() return C.gravity() / U end
  function t.fall() return C.fall() / U end
  function t.spawn(id, x, y, o)
    if o and (o.vx or o.vy) then o.vx, o.vy = o.vx and o.vx * U, o.vy and o.vy * U end
    return C.spawn(id, x, y, o)
  end
  function t.near(x, y, r, fn) return C.near(x, y, r * U, function(o, d, dx, dy) return fn(o, d / U, dx, dy) end) end
  function t.nearestEnemy(x, y, skip) local o, d = C.nearestEnemy(x, y, skip); return o, d and d / U end
  function t.explode(x, y, power, r, quiet) return C.explode(x, y, power, r and r * U, quiet) end
  function t.shockwave(x, y, power, r, damage) return C.shockwave(x, y, power, r and r * U, damage) end
  function t.lightning(x, y, n, damage, r) return C.lightning(x, y, n, damage, r and r * U) end
  function t.freezeArea(x, y, r) return C.freezeArea(x, y, r and r * U) end
  function t.blackHole(x, y, power, r, seconds, blast) return C.blackHole(x, y, power, r and r * U, seconds, blast) end
  function t.beam(x, y, dx, dy, long, damage, wide) return C.beam(x, y, dx, dy, long * U, damage, wide and wide * U) end
  function t.ring(x, y, r, ...) return C.ring(x, y, r * U, ...) end
  Cheat.CBM = _G.setmetatable(t, { __index = C, __newindex = C })
end
local Cheat, CBM, U, alive = Cheat, Cheat.CBM, Cheat.U, CBM.alive
-- How fast something is, in metres per second.
function Cheat.vx(o) return (o.xVel or 0) / U end
function Cheat.vy(o) return (o.yVel or 0) / U end
CBM.openMenuWith("DELETE")
CBM.hideTab("Tools")
CBM.hideTab("Actions")
for _, n in ipairs({ "Birds", "Enemies", "Blocks", "World", "Spawn", "Mouse", "Time", "Level", "Look", "Debug", "Switched on" }) do Cheat[string.lower(string.match(n, "%a+"))] = CBM.page(n) end
CBM.orderTabs({ "Birds", "Enemies", "Blocks", "World", "Spawn", "Mouse", "Time", "Level", "Look", "Debug", "Switched on", "Mod levels" })

-- What the flying bird did: how long it is in the air and how fast it was one frame ago.
CBM.on("launch", function(b) Cheat.air = 0; Cheat.line = nil; Cheat.last = { CBM.velocity(b) } end)
CBM.on("update", function(dt)
  Cheat.air = Cheat.air + dt
  if alive(flyingBird) then local vx, vy = CBM.velocity(flyingBird); if vx * vx + vy * vy > 0.04 then Cheat.last = { vx, vy } end end
end)
-- Something that happens every frame while a bird is in the air and has not hit anything.
function Cheat.flying(fn)
  return function(dt)
    local b = flyingBird
    if alive(b) and b.x and b.xVel and not b.hasCollided and not b.collision then fn(b, dt, Cheat.air) end
  end
end
function Cheat.isFlying() local b = flyingBird; return alive(b) and b.x and not b.hasCollided and not b.collision and b or nil end
function Cheat.eachBlock(fn) CBM.loose(function(o) if not o.levelGoal and not o.cbmCopy and not o.controllable and (blockTable.blocks[o.definition] or {}).group ~= "birds" then fn(o) end end) end
function Cheat.eachBasic(fn) Cheat.eachBlock(function(o) if CBM.isBasicBlock(blockTable.blocks[o.definition]) then fn(o) end end) end
local function substance(b) return b and blockTable.materials and blockTable.materials[b.material or b.materialName] or {} end
function Cheat.material(o) local b = blockTable.blocks[o.definition]; return b and (b.material or b.materialName) end
function Cheat.full(o) local b = blockTable.blocks[o.definition] or {}; return b.strength or substance(b).strength or 20 end
function Cheat.isPlatform(o)
  if not o.definition then return false end
  if Cheat.starWars then return string.find(o.definition, "STATIC") ~= nil end
  local b = blockTable.blocks[o.definition]
  return b and (b.density or substance(b).density) == 0 and not b.isSensor and not b.sensor or false
end
-- The picture without cracks.
function Cheat.asNew(o)
  pcall(function()
    if not Cheat.starWars then return CBM_GAME.asNew(o, blockTable.blocks[o.definition]) end
    local d = getDamageSprite(o, blockTable.blocks)
    if d and d.sprite then o.damageSprite, o.sprite = d.sprite, d.sprite; setSprite(o.name, d.sprite) end
  end)
end
-- The same shape in WOOD, LIGHT (glass) or ROCK, or nil when there is none.
local STUFF = { WOOD = "Wood", LIGHT = "Light", ROCK = "Stone" }
function Cheat.other(def, stuff)
  local n
  if Cheat.starWars then n = string.gsub(def, "_%u+_", "_" .. stuff .. "_", 1)
  else
    local was, number = string.match(def, "^(%a-)Block(%d+)$")
    if was ~= "Wood" and was ~= "Light" and was ~= "Stone" then return end
    n = STUFF[stuff] .. "Block" .. number
  end
  if n ~= def and blockTable.blocks[n] then return n end
end
-- A small ball of the same stuff.
function Cheat.bit(def)
  if Cheat.starWars then return "BLOCK_" .. (string.match(def, "_(WOOD)_") or string.match(def, "_(LIGHT)_") or "ROCK") .. "_ROUND_2X2_1" end
  return (string.match(def, "^(Wood)") or string.match(def, "^(Light)") or "Stone") .. "Block8"
end
function Cheat.dir(ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay
  local d = math.sqrt(dx * dx + dy * dy)
  if d < 0.001 then return 1, 0, 0 end
  return dx / d, dy / d, d / U
end
function Cheat.speed(o) local x, y = CBM.velocity(o); return math.sqrt(x * x + y * y) end
-- Where something should happen: at the mouse when a key was pressed, in the free part of the screen when it was
-- chosen in the menu.
function Cheat.spot()
  if CBM.menu.open or not cursor then return screenToPhysicsTransform(screenWidth * 0.72, screenHeight * 0.35) end
  return CBM.cursorWorld()
end
-- The middle of all enemies, or of the screen.
function Cheat.middle()
  local l, x, y = CBM.enemiesAlive(), 0, 0
  if #l == 0 then return screenToPhysicsTransform(screenWidth * 0.6, screenHeight * 0.5) end
  for _, o in ipairs(l) do x, y = x + o.x, y + o.y end
  return x / #l, y / #l
end
function Cheat.anyEnemy() local l = CBM.enemiesAlive(); if #l > 0 then return CBM.pick(l) end end
function Cheat.vanish(o) CBM.particles("smokeBuff", o.x, o.y, 4); CBM.vanish(o) end
-- A slider that changes one thing about one kind of object or one material. It works on the level right away.
function Cheat.tune(page, set, def, key, name, about, min, max, step)
  local all = CBM.config.tuning[set]
  local r = page:slider("t_" .. def .. "_" .. key, name, about, min, max, step, 1)
  r.read = function() return all[def] and all[def][key] or 1 end
  r.write = function(v) all[def] = all[def] or {}; all[def][key] = v ~= 1 and v or nil; CBM.retune() end
  return r
end
-- Things that can be chosen in many places: { { id, name }, ... }
Cheat.TNT, Cheat.ROCK, Cheat.PEBBLE, Cheat.BALL, Cheat.PIG = "BLOCK_TNT_3X3", "BLOCK_ROCK_ROUND_4X4_1", "BLOCK_ROCK_ROUND_2X2_1", "BLOCK_LIGHT_ROUND_4X4_1", "LEVELGOAL_PIG_BATTLEDROID"
Cheat.PIGS = { "LEVELGOAL_PIG_BATTLEDROID", "LEVELGOAL_PIG_TUSKENRAIDER", "LEVELGOAL_PIG_ZAMWESELL", "LEVELGOAL_PIG_GUNRAY" }
Cheat.things = {
  { "BLOCK_TNT_3X3", "TNT" }, { "BLOCK_TNT_4X4", "Big TNT" }, { "BLOCK_ROCK_ROUND_2X2_1", "Small rock" }, { "BLOCK_ROCK_ROUND_4X4_1", "Boulder" }, { "BLOCK_WOOD_ROUND_4X4_1", "Wooden ball" }, { "BLOCK_LIGHT_ROUND_4X4_1", "Glass ball" },
  { "BLOCK_WOOD_4X4_1", "Wood block" }, { "BLOCK_LIGHT_4X4_1", "Glass block" }, { "BLOCK_ROCK_4X4_1", "Stone block" }, { "BLOCK_WOOD_1X10_1", "Plank" }, { "BLOCK_ROCK_1X10_1", "Stone beam" },
  { "LEVELGOAL_PIG_BATTLEDROID", "Battle droid" }, { "LEVELGOAL_PIG_TUSKENRAIDER", "Tusken raider" }, { "LEVELGOAL_PIG_ZAMWESELL", "Zam Wesell" }, { "LEVELGOAL_PIG_GUNRAY", "Gunray" },
}
if not Cheat.starWars then
  Cheat.TNT, Cheat.ROCK, Cheat.PEBBLE, Cheat.BALL, Cheat.PIG = "ExtraBlockTNT", "StoneBlock7", "StoneBlock8", "LightBlock7", "MediumPiglette"
  Cheat.PIGS = { "MediumPiglette", "LargePiglette", "HelmetPiglette", "SmallPiglette", "GrandpaPiglette" }
  Cheat.things = {
    { "ExtraBlockTNT", "TNT" }, { "HalloweenTNT", "Halloween TNT" }, { "EggGranade", "Egg bomb" }, { "ChineseRocket", "Rocket" }, { "MagicBox", "Magic box" }, { "StoneBlock8", "Small rock" }, { "StoneBlock7", "Boulder" }, { "WoodBlock7", "Wooden ball" }, { "LightBlock7", "Glass ball" },
    { "WoodBlock9", "Wood block" }, { "LightBlock9", "Glass block" }, { "StoneBlock9", "Stone block" }, { "WoodBlock10", "Plank" }, { "StoneBlock10", "Stone beam" },
    { "ExtraGift1", "Gift" }, { "EasterEgg1", "Easter egg" }, { "ExtraBeachBall", "Beach ball" }, { "ExtraRubberDuck", "Rubber duck" }, { "ExtraMelon", "Melon" }, { "ExtraDonut01", "Donut" }, { "XMAS_CandyCane_1", "Candy cane" },
    { "SmallPiglette", "Small pig" }, { "MediumPiglette", "Pig" }, { "LargePiglette", "Big pig" }, { "HelmetPiglette", "Helmet pig" }, { "GrandpaPiglette", "Moustache pig" }, { "KingPiglette", "King pig" },
  }
  Cheat.noises = { "tnt_explodes", "special_explosion", "Fireworks_Blast01", "Rocket_Launch01", "trampoline", "balloon_pop", "pontoon_pop", "star_1", "star_2", "star_collect", "goldenegg", "new_highscore", "snowball_breaks_a1", "vase_break", "xmas_bell_large", "water_splash", "boomerang_swish", "special_boost",
    "red_special_1", "big_brother_special_1", "pink_special_01", "Globe_Bird_Special_Activation_1", "mighty_eagle_yell", "mighty_eagle_thump", "magic_box_reveal_01", "magic_portal_enter_01", "pumpkin_bats_laughter_2_a1", "piglette_oink_story", "piglette_destroyed", "level failed piglets a1" }
end
function Cheat.withThings(...) local l = { ... }; for _, t in ipairs(Cheat.things) do l[#l + 1] = t end for _, b in ipairs(CBM.birdList) do l[#l + 1] = { b.def, b.name } end return l end
