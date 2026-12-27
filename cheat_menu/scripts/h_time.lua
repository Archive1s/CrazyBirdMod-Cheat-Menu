-- Cheat menu, part 8: time.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, num, on, setScale_ = CBM.alive, CBM.num, CBM.enabled, CBM.setTimeScale
local p = Cheat.time
local function scale(id, v) if CBM.timeScales[id] ~= v then setScale_(id, v) end end
p:head("Speed")
p:link("Speed of the whole game", "On the page World", Cheat.world)
p:toggle("time_pause", "Freeze time", "Look around, then use Next picture", function(v) scale("cheat_pause", v and 0.0001 or nil) end)
p:action("time_step", "Next picture", "While time is frozen", function() Cheat.steps = num("time_steps", 1); scale("cheat_pause", nil) end)
p:slider("time_steps", "Pictures per step", "", 1, 60, 1, 1)
CBM.on("update", function()
  if Cheat.steps then Cheat.steps = Cheat.steps - 1; if Cheat.steps < 0 then Cheat.steps = nil; if on("time_pause") then scale("cheat_pause", 0.0001) end end end
end)
CBM.on("levelStart", function() Cheat.steps = nil; if on("time_pause") then scale("cheat_pause", 0.0001) end end)
for _, s in ipairs({ { "tenth", 0.1, "A tenth" }, { "quarter", 0.25, "A quarter" }, { "half", 0.5, "Half speed" }, { "double", 2, "Double speed" }, { "triple", 3, "Three times as fast" } }) do
  p:toggle("time_" .. s[1], s[3], "On top of the game speed", function(v) scale("cheat_" .. s[1], v and s[2] or nil) end)
end
CBM.on("levelStart", function() for _, s in ipairs({ { "tenth", 0.1 }, { "quarter", 0.25 }, { "half", 0.5 }, { "double", 2 }, { "triple", 3 } }) do if on("time_" .. s[1]) then scale("cheat_" .. s[1], s[2]) end end end)
p:head("Slow motion when it matters")
p:slider("time_slow", "How slow", "For the switches below", 0.02, 0.9, 0.02, 0.2)
local function auto(id, name, about, fn) p:toggle("time_" .. id, name, about, { frame = function() scale("cheat_" .. id, fn() or nil) end, off = function() scale("cheat_" .. id, nil) end }) end
auto("mouse", "Time only moves when you move", "Hold the mouse still to stop the world", function()
  local x, y = cursor and cursor.x or 0, cursor and cursor.y or 0
  local d = math.abs(x - (Cheat.mx or x)) + math.abs(y - (Cheat.my or y))
  Cheat.mx, Cheat.my = x, y
  Cheat.flow = math.max(0.02, math.min(1, (Cheat.flow or 0.02) * 0.88 + d / screenHeight * 6))
  return Cheat.flow
end)
auto("aim", "While you aim", "The rest of the level nearly stops", function() return birdSelected and num("time_slow", 0.2) end)
auto("fly", "While a bird flies", "", function() return Cheat.isFlying() and num("time_slow", 0.2) end)
auto("near", "Close to an enemy", "Just before the hit", function() local b = Cheat.isFlying(); if not b then return end local _, d = CBM.nearestEnemy(b.x, b.y); return d and d < 1.1 and num("time_slow", 0.2) end)
p:toggle("time_gone", "When an enemy falls", "", { gone = function() CBM.slowTime(num("time_slow", 0.2), 1) end })
p:toggle("time_last", "When the last enemy falls", "Like in a film", { gone = function() if #CBM.enemiesAlive() == 0 then CBM.slowTime(num("time_slow", 0.2), 2) end end })
p:tools("Explosions", { explosion_power = 1, explosion_radius = 1 })
p:head("Fast when nothing happens")
auto("skip", "Skip the waiting", "Three times as fast until the next bird is ready", function() return not Cheat.isFlying() and not CBM.canShoot() and CBM.state.launches > 0 and not birdSelected and 3 end)
auto("ctrl", "Hold Ctrl to fast forward", "", function() return keyHold.CONTROL and 3.5 end)
p:head("Strange clocks")
auto("wave", "Fast, slow, fast, slow", "", function() return 1.1 + 0.9 * math.sin((os and os.clock and os.clock() or 0) * 1.6) end)
auto("ramp", "Faster every second", "Until you can't keep up", function() return math.min(4, 1 + CBM.state.t * 0.04) end)
auto("jerk", "Stop and go", "", function() return math.floor((os and os.clock and os.clock() or 0) * 2) % 2 == 0 and 0.05 end)

---------------------------------------------------------------- back in time
local film = {}
p:head("Back in time")
p:toggle("time_rewind", "Hold R to rewind", "Everything runs backwards, up to 30 seconds", { frame = function(dt)
  if keyHold.R and #film > 1 and not CBM.menu.open then
    Cheat.rewinding = true
    scale("cheat_rewind", 0.0001)
    local s
    for _ = 1, num("time_back", 1) do s = table.remove(film) or s end
    if s then CBM.restore(s) end
  else
    if Cheat.rewinding then Cheat.rewinding = nil; scale("cheat_rewind", nil) end
    if CBM.every("film", 0.06, dt) then film[#film + 1] = CBM.snapshot(); if #film > 500 then table.remove(film, 1) end end
  end
end, off = function() film = {}; scale("cheat_rewind", nil) end })
p:slider("time_back", "Speed of rewinding", "", 1, 10, 1, 1)
for _, n in ipairs({ 2, 5, 10 }) do p:action("time_back" .. n, n .. " seconds back", "Needs Hold R to rewind", function()
  if #film == 0 then CBM.toast("Switch on: hold R to rewind"); return end
  local s = film[math.max(1, #film - math.floor(n / 0.06))]
  while film[#film] and film[#film] ~= s do table.remove(film) end
  CBM.restore(s)
end) end
CBM.on("levelStart", function() film = {}; Cheat.before = nil; Cheat.rewinding = nil end)
CBM.on("launch", function() Cheat.before = CBM.snapshot() end)
p:action("time_undo", "Undo the last shot", "The level is as it was before, and you get the bird back", function()
  if not Cheat.before then CBM.toast("There was no shot yet"); return end
  local b = flyingBird and flyingBird.definition
  CBM.restore(Cheat.before)
  if b then CBM.addBird(b) end
end)
p:head("Save this moment")
Cheat.slots = {}
for i = 1, 5 do
  p:action("save_" .. i, "Save in place " .. i, "As long as you are in this level", function() Cheat.slots[i] = { level = levelName, s = CBM.snapshot() }; CBM.toast("Saved in place " .. i) end)
  p:action("load_" .. i, "Back to place " .. i, "", function() local x = Cheat.slots[i]; if not x then CBM.toast("Nothing is saved there") elseif x.level ~= levelName then CBM.toast("That was in another level") else CBM.restore(x.s) end end)
end
