-- Cheat menu, part 13: what only Angry Birds Seasons has.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
if Cheat.starWars then return end
local num, on, rect = CBM.num, CBM.enabled, CBM.rect
local p = Cheat.world

p:head("Only in Seasons")
p:slider("sea_fastest", "Speed limit", "The game lets nothing move faster than this. 6 is normal", 1, 40, 1, 6, function(v) CBM_GAME.speedLimit(v * U) end)
p:toggle("sea_water", "Flood the level", "Light things float, heavy ones sink", { off = function() Cheat.flood(nil) end })
p:slider("sea_deep", "Height of the water", "For the row above", 0.2, 6, 0.1, 1.2)
p:toggle("sea_tide", "High and low tide", "The water goes up and down")
-- The game looks at this number all the time. Levels that have water of their own get it back afterwards.
function Cheat.flood(deep)
  if Cheat.ownWater == nil then Cheat.ownWater = { objects.waterLevel } end
  if deep then objects.waterLevel = deep * U else objects.waterLevel = Cheat.ownWater[1]; Cheat.ownWater = nil end
end
CBM.on("levelStart", function() Cheat.ownWater = nil end)
CBM.on("update", function()
  if not on("sea_water") or not CBM.inLevel() then return end
  local deep = num("sea_deep", 1.2)
  if on("sea_tide") then deep = deep * (1 + 0.6 * math.sin(CBM.state.t * 0.7)) end
  Cheat.flood(deep)
end)
CBM.on("draw", function()
  if not on("sea_water") or not CBM.inLevel() or not objects.waterLevel then return end
  local _, y = physicsToScreenTransform(0, -objects.waterLevel)
  y = math.max(0, y)
  if y < screenHeight then rect(0.1, 0.45, 0.85, 0.35, 0, y, screenWidth, screenHeight - y); rect(1, 1, 1, 0.5, 0, y, screenWidth, 3) end
end)
