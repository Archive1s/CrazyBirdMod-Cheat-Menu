-- Cheat menu, part 1: the pages, and the helpers that all other parts use.
Cheat = { air = 0, last = { 0, 0 } }
local Cheat, alive = Cheat, CBM.alive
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
function Cheat.eachBlock(fn) CBM.loose(function(o) if not o.levelGoal and not o.cbmCopy and blockTable.blocks[o.definition].group ~= "birds" then fn(o) end end) end
function Cheat.eachBasic(fn) Cheat.eachBlock(function(o) if CBM.isBasicBlock(blockTable.blocks[o.definition]) then fn(o) end end) end
function Cheat.full(o) return CBM.guard("health", function() return blockTable.blocks[o.definition].strength end) or 20 end
function Cheat.dir(ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay
  local d = math.sqrt(dx * dx + dy * dy)
  if d < 0.001 then return 1, 0, 0 end
  return dx / d, dy / d, d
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
Cheat.things = {
  { "BLOCK_TNT_3X3", "TNT" }, { "BLOCK_TNT_4X4", "Big TNT" }, { "BLOCK_ROCK_ROUND_2X2_1", "Small rock" }, { "BLOCK_ROCK_ROUND_4X4_1", "Boulder" }, { "BLOCK_WOOD_ROUND_4X4_1", "Wooden ball" }, { "BLOCK_LIGHT_ROUND_4X4_1", "Glass ball" },
  { "BLOCK_WOOD_4X4_1", "Wood block" }, { "BLOCK_LIGHT_4X4_1", "Glass block" }, { "BLOCK_ROCK_4X4_1", "Stone block" }, { "BLOCK_WOOD_1X10_1", "Plank" }, { "BLOCK_ROCK_1X10_1", "Stone beam" },
  { "LEVELGOAL_PIG_BATTLEDROID", "Battle droid" }, { "LEVELGOAL_PIG_TUSKENRAIDER", "Tusken raider" }, { "LEVELGOAL_PIG_ZAMWESELL", "Zam Wesell" }, { "LEVELGOAL_PIG_GUNRAY", "Gunray" },
}
function Cheat.withThings(...) local l = { ... }; for _, t in ipairs(Cheat.things) do l[#l + 1] = t end for _, b in ipairs(CBM.birdList) do l[#l + 1] = { b.def, b.name } end return l end
