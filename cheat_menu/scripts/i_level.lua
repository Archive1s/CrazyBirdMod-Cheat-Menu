-- Cheat menu, part 9: winning, losing, score, birds, and a player that never gets tired.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, spawn, random, num, on = CBM.alive, CBM.spawn, CBM.random, CBM.num, CBM.enabled
local p = Cheat.level
p:head("This level")
p:tools("actions", { boom_all = 1, clear_blocks = 1, tnt_drop = 1, clone_enemies = 1, freeze_all = 1, launch_all = 1, ice_all = 1, coins = 1 })
local function lose() levelCompleted = false; gotoLevelEnding() end
p:action("lv_lose", "Lose the level", "", lose)
p:action("lv_next", "Next level", "The same as the arrow after a win", function() gotoNextLevel() end)
p:action("lv_menu", "Main menu", "", function() CBM.menu.close(); gotoMenuLevel("MainMenu") end)
p:toggle("lv_never_win", "Never win", "The level goes on without enemies")
p:toggle("lv_endless", "Endless waves", "New enemies land when all are defeated, one more each time", { on = function() Cheat.wave = 0 end, start = function() Cheat.wave = 0 end, frame = function(dt)
  if #CBM.enemiesAlive() > 0 or not CBM.every("endless", 1.5, dt) then return end
  Cheat.wave = (Cheat.wave or 0) + 1
  CBM.toast("Wave " .. Cheat.wave, 2)
  local x1, y1, x2 = CBM.screenBox()
  for i = 1, math.min(20, 2 + Cheat.wave) do spawn(CBM.pick(Cheat.PIGS), random(levelStartPosition.x + 3 * U, math.max(levelStartPosition.x + 4 * U, x2 - 0.5 * U)), y1 + 0.3 * U) end
end })
CBM.hook("checkLevelComplete", function(orig, ...) if on("lv_never_win") or on("lv_endless") then return false end return orig(...) end)
p:slider("lv_limit", "Time limit", "Seconds until you lose, 0 is off", 0, 180, 5, 0)
CBM.on("update", function()
  local l = num("lv_limit", 0)
  if l == 0 or not CBM.inLevel() or isLevelEnded() then return end
  local left = l - CBM.state.t
  if left < 0 and not CBM.state.timeUp then CBM.state.timeUp = true; CBM.toast("Time is up", 3); lose() end
end)
CBM.on("draw", function() local l = num("lv_limit", 0); if l > 0 and CBM.inLevel() then CBM.text(string.format("%.0f", math.max(0, l - CBM.state.t)), screenWidth * 0.5, screenHeight * 0.03, 0.9, "HCENTER") end end)
p:tools("Cheats")

p:head("Score and stars")
p:slider("lv_points", "Points to add", "For the row below", 1000, 500000, 1000, 10000)
p:action("lv_add", "Add these points", "", function() addScore(num("lv_points", 10000), levelStartPosition.x + 1 * U, levelStartPosition.y - 1 * U) end)
p:action("lv_zero", "Score back to zero", "", function() if CBM_GAME and CBM_GAME.setScore then CBM_GAME.setScore(0); return end for _, t in pairs(scoreTable or {}) do if type(t) == "table" and t.score then t.score = 0 end end end)
p:action("lv_double", "Double your score", "", function() addScore(score or 0, levelStartPosition.x + 1 * U, levelStartPosition.y - 1 * U) end)
p:tools("World", { gravity = 1, wind = 1, game_speed = 1, force_theme = 1, world_friction = 1, world_bounce = 1, block_weight = 1, block_toughness = 1, block_armor = 1, block_effect = 1 })
p:action("lv_win3", "Win with three stars", "As many points as you need, then you win", function()
  local s = starTable and starTable[levelName]
  local need = (s and s.goldScore or 100000) - (score or 0)
  if need > 0 then addScore(math.ceil(need / 1000) * 1000 + 1000, levelStartPosition.x + 1 * U, levelStartPosition.y - 1 * U) end
  CBM.after(0.2, CBM.actions.win)
end)
if Cheat.starWars then
p:action("lv_stars", "Three stars in this level", "In the list of levels, without playing", function() if highscores then highscores[levelName] = highscores[levelName] or {}; cheatThreeStarsCurrentLevel() end end)
p:action("lv_stars_all", "Three stars in this chapter", "For all levels of the chapter you are in", function() if currentFolder ~= "cbm" and actions.myLevels[currentFolder] then for _, n in ipairs(actions.myLevels[currentFolder]) do highscores[n] = highscores[n] or {} end cheatAllThreeStars(currentFolder, false); CBM.toast("Done") end end)
p:head("Coins")
for _, c in ipairs({ 100, 1000, 10000, 100000, 1000000 }) do
  local s = string.reverse(string.gsub(string.reverse(string.format("%d", c)), "(%d%d%d)", "%1,")); s = string.gsub(s, "^,", "")
  p:action("coins_" .. c, "Add " .. s .. " coins", "For the shop in the game", function() SettingsWrapper:addAmount("credits", c) end, true)
end
end

p:head("Your birds")
-- The bird on the slingshot, or the one in the air, or any that waits.
function Cheat.bird()
  local o = currentBirdName and objects.world[currentBirdName] or alive(flyingBird) and flyingBird
  if not o then for _, b in pairs(birds) do o = b; break end end
  return o
end
for _, n in ipairs({ 1, 5, 20 }) do p:action("birds_add" .. n, n == 1 and "One more bird" or n .. " more birds", "The same as the one on the slingshot", function() local o = Cheat.bird(); if o then for _ = 1, n do CBM.addBird(o.definition) end end end) end
p:action("birds_mix", "Five random birds", "", function() for _ = 1, 5 do CBM.addBird(CBM.pick(CBM.birdList).def) end end)
p:action("birds_all", "One of every bird", "All " .. #CBM.birdList .. " of them", function() for i, b in ipairs(CBM.birdList) do CBM.after(i * 0.02, function() CBM.addBird(b.def) end) end end)
p:slider("birds_start", "Extra birds in every level", "They wait when a level starts", 0, 20, 1, 0)
p:action("birds_random", "Another bird on the slingshot", "Any of the " .. #CBM.birdList, function() CBM.putOnSlingshot(CBM.pick(CBM.birdList).def) end)
p:toggle("birds_change", "A new bird for every shot", "You never know which", { frame = function(dt)
  if CBM.canShoot() and Cheat.changed ~= currentBirdName and CBM.every("birds_change", 0.4, dt) then local o = CBM.putOnSlingshot(CBM.pick(CBM.birdList).def); Cheat.changed = o and o.name or currentBirdName end
end })
CBM.on("levelStart", function()
  Cheat.changed = nil
  local n = num("birds_start", 0)
  if n > 0 then CBM.after(0.2, function() local o = Cheat.bird(); if o then for _ = 1, n do CBM.addBird(o.definition) end end end) end
end)

---------------------------------------------------------------- plays by itself
p:head("Plays by itself")
p:toggle("bot", "Auto player", "Aims at the enemies and shoots")
p:slider("bot_wait", "Seconds between shots", "", 0.2, 10, 0.2, 1.5)
p:slider("bot_miss", "Misses by", "Degrees, 0 is perfect", 0, 30, 1, 1)
p:choice("bot_goal", "Aims at", "", { { "near", "The nearest enemy" }, { "far", "The farthest enemy" }, { "any", "Any enemy" }, { "tnt", "TNT, if there is any" } })
p:toggle("bot_high", "High arcs", "Shoots over walls")
p:toggle("bot_ability", "Uses abilities", "Close to the enemy")
p:toggle("bot_again", "Starts again when it loses", "And never gives up")
local function goal()
  local how, l = F.bot_goal or "near", CBM.enemiesAlive()
  if how == "tnt" then local best; Cheat.eachBlock(function(o) if blockTable.blocks[o.definition].explosionForce and not best then best = o end end); if best then return best end end
  if #l == 0 then return end
  table.sort(l, function(a, b) return a.x < b.x end)
  return how == "far" and l[#l] or how == "any" and CBM.pick(l) or l[1]
end
CBM.on("update", function(dt)
  if not on("bot") or not CBM.inLevel() or CBM.menu.open then return end
  local b = Cheat.isFlying()
  if b and on("bot_ability") and not b.cbmUsed then local e, d = CBM.nearestEnemy(b.x, b.y); if e and d < 1.6 then b.cbmUsed = true; CBM.useAbility(e.x, e.y) end end
  if not CBM.canShoot() then Cheat.botWait = 0; return end
  Cheat.botWait = (Cheat.botWait or 0) + dt
  if Cheat.botWait < num("bot_wait", 1.5) then return end
  Cheat.botWait = 0
  local e, o = goal(), objects.world[currentBirdName]
  if not (e and o) then return end
  -- When the same enemy is still there after a shot, it tries something else: high arcs, and a little more to the side.
  Cheat.tries = Cheat.tries and Cheat.tries[1] == e.name and { e.name, Cheat.tries[2] + 1 } or { e.name, 0 }
  local n = Cheat.tries[2]
  local high = on("bot_high")
  if n % 2 == 1 then high = not high end
  local a = CBM.aimAt(o.definition, e.x + random(-1, 1) * math.min(0.5, 0.12 * n) * U, e.y - (CBM.radius(e) or 0.2 * U) * 0.4, high)
  CBM.shoot(a + random(-1, 1) * num("bot_miss", 1) / 180 * math.pi)
end)
CBM.on("levelStart", function() Cheat.tries = nil end)
local function again() CBM.after(0.1, function() setLevelLoadingAfterRestartFromGame() end) end
if Cheat.starWars then CBM.hook("gotoLevelEnding", function(orig, ...) if on("bot") and on("bot_again") and not levelCompleted then return again() end return orig(...) end)
else CBM.hook("levelEnded", function(orig, e, ...) if on("bot") and on("bot_again") and not (e and e.levelComplete) then return again() end return orig(e, ...) end) end
