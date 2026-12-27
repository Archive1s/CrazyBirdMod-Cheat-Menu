-- Cheat menu, part 10: camera, colours, what is drawn, music and sounds.
local Cheat, CBM, U, F = Cheat, Cheat.CBM, Cheat.U, CBM.features
local alive, spawn, random, num, on, rect = CBM.alive, CBM.spawn, CBM.random, CBM.num, CBM.enabled, CBM.rect
local cos, sin, pi = math.cos, math.sin, math.pi
local p = Cheat.look
local cam = p:sub("Camera", "Free camera, zoom, follow a bird or an enemy")
local hide = p:sub("Hide things", "Scenery, buttons, birds, for photos and videos")
local film = p:sub("Filters", "Night, old film, horror, spotlight and more")
local over = p:sub("Drawn on top", "Trails, crosshair, comic words, arrows")
local sound = p:sub("Music and sounds", "Any music, and sounds for your shots")
p:head("On the screen")
p:tools("Display")

---------------------------------------------------------------- camera
cam:toggle("cam_free", "Free camera", "Arrow keys move it, Page up and Page down zoom", { on = function() Cheat.eye = nil end })
cam:slider("cam_speed", "Speed of the free camera", "", 0.2, 5, 0.2, 1)
cam:choice("cam_follow", "Follow", "", { { "off", "The game decides" }, { "bird", "The flying bird" }, { "enemy", "The nearest enemy" }, { "mouse", "The mouse" }, { "thing", "The picked object" }, { "fall", "Whatever moves fastest" } })
cam:slider("cam_zoom", "Zoom", "", 0.25, 5, 0.05, 1)
cam:slider("cam_right", "Moved sideways", "", -6, 6, 0.1, 0)
cam:slider("cam_down", "Moved up or down", "", -4, 4, 0.1, 0)
cam:slider("cam_soft", "Softness", "How gently it follows", 0, 1, 0.05, 0.6)
cam:toggle("cam_still", "Camera stands still", "It stays where it is now", { on = function() Cheat.still = nil end })
cam:toggle("cam_breathe", "Breathes", "In and out, slowly")
cam:toggle("cam_sway", "Ship at sea", "Sways left and right")
cam:toggle("cam_shaky", "Hand-held camera", "Like in a news report")
cam:toggle("cam_hit", "Zooms in on hits", "For a moment")
cam:action("cam_reset", "Camera back to normal", "", function() for _, id in ipairs({ "cam_free", "cam_follow", "cam_zoom", "cam_right", "cam_down", "cam_still", "cam_breathe", "cam_sway", "cam_shaky", "cam_hit" }) do local r = CBM.rows[id]; CBM.setRow(r, r.default) end end)
CBM.on("birdHit", function(b) if on("cam_hit") and b == flyingBird and not b.cheatZoomed then b.cheatZoomed = true; Cheat.punch = 1 end end)
-- Puts the camera somewhere. x and y are the middle of the picture, in the game's own unit.
local function look(x, y, scale)
  local w, h = screenWidth * 0.5 / scale, screenHeight * 0.5 / scale
  worldScale, oldScale = scale, scale
  setWorldScale(scale)
  screen.x, screen.y, screen.left, screen.right, screen.top, screen.bottom = x, y, x - w, x + w, y - h, y + h
  setTopLeft(x - w, y - h)
end
local function camera(dt)
  local follow, zoom = F.cam_follow, num("cam_zoom", 1)
  local free, still = on("cam_free"), on("cam_still")
  Cheat.punch = math.max(0, (Cheat.punch or 0) - dt * 1.2)
  local special = free or still or zoom ~= 1 or (follow and follow ~= "off") or num("cam_right", 0) ~= 0 or num("cam_down", 0) ~= 0 or on("cam_breathe") or on("cam_sway") or on("cam_shaky") or Cheat.punch > 0
  if not special then Cheat.eye = nil; return end
  local t = CBM.state.t
  local x, y = worldToPhysicsTransform(screen.x, screen.y)
  local z = worldScale
  if free then
    local e = Cheat.eye or { x, y, z }
    Cheat.eye = e
    local v = num("cam_speed", 1) * 6 * U * (CBM.realDt or 0.016) * ((Cheat.starWars and 0.25 or 0.6) / math.max(0.05, e[3])) ^ 0.5
    if not CBM.menu.open then
      if keyHold.LEFT then e[1] = e[1] - v end if keyHold.RIGHT then e[1] = e[1] + v end if keyHold.UP then e[2] = e[2] - v end if keyHold.DOWN then e[2] = e[2] + v end
      if keyHold.PAGEUP then e[3] = e[3] * 1.02 end if keyHold.PAGEDOWN then e[3] = e[3] / 1.02 end
    end
    x, y, z = e[1], e[2], e[3]
  elseif still then Cheat.still = Cheat.still or { x, y, z }; x, y, z = Cheat.still[1], Cheat.still[2], Cheat.still[3]
  elseif follow and follow ~= "off" then
    local o
    if follow == "bird" then o = alive(flyingBird) and flyingBird elseif follow == "enemy" then o = CBM.nearestEnemy(levelStartPosition.x, levelStartPosition.y) elseif follow == "thing" then o = alive(Cheat.picked) and Cheat.picked
    elseif follow == "fall" then local v = 0.6; CBM.loose(function(q) local s = Cheat.speed(q); if s > v then o, v = q, s end end) end
    local tx, ty = o and o.x, o and o.y
    if follow == "mouse" then tx, ty = CBM.cursorWorld() end
    local e = Cheat.eye or { x, y }
    Cheat.eye = e
    if tx then local k = 1 - num("cam_soft", 0.6) ^ (dt * 12 + 0.05); e[1], e[2] = e[1] + (tx - e[1]) * k, e[2] + (ty - e[2]) * k end
    x, y = e[1], e[2]
  end
  z = z * zoom * (1 + (on("cam_breathe") and 0.12 * sin(t * 1.4) or 0)) * (1 + 0.5 * math.sin(math.min(1, Cheat.punch) * pi))
  x = x + (num("cam_right", 0) + (on("cam_sway") and 0.7 * sin(t * 1.1) or 0) + (on("cam_shaky") and 0.05 * (sin(t * 13) + sin(t * 7.3)) or 0)) * U
  y = y + (num("cam_down", 0) + (on("cam_sway") and 0.2 * sin(t * 2.2) or 0) + (on("cam_shaky") and 0.05 * (sin(t * 11) + sin(t * 5.9)) or 0)) * U
  x, y = physicsToWorldTransform(x, y)
  look(x, y, math.max(0.02, z))
end
-- The game's own camera goes on from where it was, so the changes are taken back before it moves again.
CBM.hook("update", function(orig, dt, ...)
  local s = Cheat.cam
  Cheat.cam = nil
  if s and CBM.inLevel() and screen then Cheat.shown = { screen.left, screen.top, worldScale }; look(s[1], s[2], s[3]) end
  local r = orig(dt, ...)
  Cheat.shown = nil
  if CBM.inLevel() and screen and screen.x then
    local x, y, z = screen.x, screen.y, worldScale
    CBM.guard("camera", camera, dt)
    if screen.x ~= x or screen.y ~= y or worldScale ~= z then Cheat.cam = { x, y, z } end
  end
  return r
end)
-- While the game thinks, the mouse is still where the player sees it.
CBM.hook("screenToWorldTransform", function(orig, x, y)
  local s = Cheat.shown
  if s then return x / s[3] + s[1], y / s[3] + s[2] end
  return orig(x, y)
end)
CBM.hook("worldToScreenTransform", function(orig, x, y)
  local s = Cheat.shown
  if s then return (x - s[1]) * s[3], (y - s[2]) * s[3] end
  return orig(x, y)
end)

---------------------------------------------------------------- hiding
hide:toggle("hide_all", "Photo mode", "Only the level: no buttons, no score, no pointer", {
  on = function()
    local r = _G.res
    if Cheat.drawSprite or not r then return end
    Cheat.drawSprite = r.drawSprite
    r.drawSprite = function(name, ...) if name == g_currentCursorName and not CBM.menu.open and CBM.inLevel() then return end return Cheat.drawSprite(name, ...) end
  end,
  off = function() if Cheat.drawSprite then _G.res.drawSprite = Cheat.drawSprite; Cheat.drawSprite = nil end end })
hide:toggle("hide_hud", "Hide buttons and score", "")
hide:toggle("hide_scenery", "Hide the scenery", "One plain colour instead")
hide:toggle("hide_front", "Hide what is in front", "Plants and rocks before the level")
hide:toggle("hide_sky", "Hide everything but the scenery", "For wallpapers")
hide:toggle("hide_birds", "Hide the birds", "", { frame = function() for _, b in pairs(birds or {}) do pcall(setVisible, b.name, false) end end, off = function() for _, b in pairs(birds or {}) do pcall(setVisible, b.name, true) end end })
hide:toggle("hide_platforms", "Hide the platforms", "They are still there", { frame = function() for _, o in pairs(objects.world) do if Cheat.isPlatform(o) then pcall(setVisible, o.name, false) end end end, off = function() for _, o in pairs(objects.world) do if Cheat.isPlatform(o) then pcall(setVisible, o.name, true) end end end })
hide:slider("sky_red", "Plain colour, red", "For Hide the scenery", 0, 255, 5, 100)
hide:slider("sky_green", "Plain colour, green", "", 0, 255, 5, 85)
hide:slider("sky_blue", "Plain colour, blue", "", 0, 255, 5, 135)
hide:toggle("hide_green", "Green screen", "For cutting out the level in a video", function(v) for id, x in pairs({ hide_scenery = true, hide_front = true, hide_hud = true, sky_red = 0, sky_green = 255, sky_blue = 0 }) do local r = CBM.rows[id]; CBM.setRow(r, v and x or r.default) end end)
CBM.hook("drawForegroundNative", function(orig, ...) if (on("hide_front") or on("hide_scenery")) and CBM.inLevel() then return end return orig(...) end)
CBM.hook("drawGameNative", function(orig, ...) if on("hide_sky") and CBM.inLevel() then return end return orig(...) end)
CBM.on("update", function()
  if not CBM.inLevel() then return end
  local bg = not on("hide_scenery")
  if bg ~= (Cheat.bg == nil and true or Cheat.bg) then Cheat.bg = bg; showBG = bg end
  if not bg and Cheat.starWars then showBG = false; pcall(setBGColor, num("sky_red", 100), num("sky_green", 85), num("sky_blue", 135)) end
  local none = on("hide_hud") or on("hide_all")
  local function page(c)
    if c.name == "gameHud" or c.name == "pauseButton" then
      if none and c.draw ~= Cheat.noHud then c.draw = Cheat.noHud elseif not none and c.draw == Cheat.noHud then c.draw = nil end
    end
  end
  local root = menuManager:getRoot()
  page(root)
  for _, c in ipairs(root.children or {}) do page(c) end
end)
-- Star Wars II has a switch for the scenery. In Seasons the plain colour is painted in its place.
if not Cheat.starWars then
  CBM.hook("drawBackgroundNative", function(orig, ...)
    if on("hide_scenery") and CBM.inLevel() then return drawRect(num("sky_red", 100) / 255, num("sky_green", 85) / 255, num("sky_blue", 135) / 255, 1, 0, 0, screenWidth, screenHeight, false) end
    return orig(...)
  end)
end
function Cheat.noHud() end

---------------------------------------------------------------- filters
local W, H = function() return screenWidth end, function() return screenHeight end
local FILTERS = {
  { "none", "None" }, { "night", "Night", 0.02, 0.04, 0.2, 0.62 }, { "sunset", "Sunset", 1, 0.45, 0.1, 0.28 }, { "old", "Old film", 0.55, 0.42, 0.22, 0.36 }, { "matrix", "Computer green", 0, 0.8, 0.2, 0.22 }, { "sea", "Under water", 0.05, 0.35, 0.75, 0.38 },
  { "horror", "Horror", 0.45, 0, 0, 0.45 }, { "cold", "Cold", 0.6, 0.85, 1, 0.25 }, { "gold", "Gold", 1, 0.8, 0.1, 0.25 }, { "pink", "Pink", 1, 0.35, 0.75, 0.25 }, { "toxic", "Toxic", 0.55, 0.9, 0, 0.25 }, { "fog", "Fog", 0.85, 0.87, 0.9, 0.5 }, { "dark", "Nearly black", 0, 0, 0, 0.8 }, { "bright", "Overexposed", 1, 1, 1, 0.35 }, { "violet", "Violet", 0.45, 0.1, 0.8, 0.3 },
}
local byName = {}
for _, f in ipairs(FILTERS) do byName[f[1]] = f end
film:choice("filter", "Colour", "", FILTERS)
film:slider("filter_strength", "Strength", "", 0.1, 1.5, 0.05, 1)
local function top(id, name, about, fn) film:toggle("film_" .. id, name, about, { draw = fn }) end
top("vignette", "Dark edges", "Like an old camera", function() for i = 1, 30 do local a, d = 0.032, math.floor(H() * 0.009 * i); rect(0, 0, 0, a, 0, 0, W(), d); rect(0, 0, 0, a, 0, H() - d, W(), d); rect(0, 0, 0, a, 0, 0, d, H()); rect(0, 0, 0, a, W() - d, 0, d, H()) end end)
top("lines", "Television", "Dark lines, and one that runs down", function() local s = H() / 150; for i = 0, 149 do rect(0, 0, 0, 0.22, 0, i * s, W(), s * 0.45) end local y = (os.clock() * 0.25 % 1.2) * H(); rect(1, 1, 1, 0.06, 0, y, W(), H() * 0.08) end)
top("grain", "Scratches", "Dust and scratches", function() for _ = 1, 26 do rect(1, 1, 1, random(0.05, 0.3), random(0, W()), random(0, H()), random(1, 3), random(1, 5)) end if math.random() < 0.3 then rect(1, 1, 1, 0.16, random(0, W()), 0, 1.5, H()) end end)
top("spot", "Spotlight", "You only see what is around the bird or the mouse", function()
  local x, y = cursor and cursor.x or 0, cursor and cursor.y or 0
  if alive(flyingBird) and flyingBird.x then x, y = physicsToScreenTransform(flyingBird.x, flyingBird.y) end
  local r = math.floor(H() * 0.2)
  local s = math.max(1, math.floor(r / 40))
  local n = math.floor(2 * r / s)
  x, y = math.floor(x), math.floor(y) - r
  rect(0, 0, 0, 0.9, 0, 0, W(), y)
  for i = 0, n - 1 do local oy = i * s + s / 2 - r; local half = math.floor(math.sqrt(math.max(0, r * r - oy * oy))); rect(0, 0, 0, 0.9, 0, y + i * s, x - half, s); rect(0, 0, 0, 0.9, x + half, y + i * s, W() - x - half, s) end
  rect(0, 0, 0, 0.9, 0, y + n * s, W(), H() - y - n * s)
end)
top("strobe", "Strobe light", "Flashes, not for sensitive eyes", function() if math.floor(os.clock() * 9) % 3 == 0 then rect(1, 1, 1, 0.45, 0, 0, W(), H()) end end)
top("rainbow", "Rainbow", "Colours run over the level", function() for i = 0, 23 do local t = i / 24 * 6.28 + os.clock() * 2; rect(0.5 + 0.5 * sin(t), 0.5 + 0.5 * sin(t + 2.1), 0.5 + 0.5 * sin(t + 4.2), 0.2, W() / 24 * i, 0, W() / 24 + 1, H()) end end)
top("siren", "Police lights", "Red and blue", function() local a = 0.3 * math.abs(sin(os.clock() * 6)); if math.floor(os.clock() * 6 / pi) % 2 == 0 then rect(1, 0, 0, a, 0, 0, W() / 2, H()) else rect(0, 0.2, 1, a, W() / 2, 0, W() / 2, H()) end end)
top("snow", "Snow in front", "Flakes on the screen", function() for i = 1, 70 do local s = 2 + i % 4; local t = os.clock() * (0.05 + i % 5 * 0.02) + i * 0.618; rect(1, 1, 1, 0.85, ((i * 0.381 + sin(t * 9 + i) * 0.01) % 1) * W(), (t % 1) * H(), s, s) end end)
top("rain", "Rain in front", "Drops on the screen", function() for i = 1, 90 do local t = os.clock() * (0.9 + i % 5 * 0.12) + i * 0.618; rect(0.7, 0.8, 1, 0.4, ((i * 0.381) % 1) * W(), (t % 1) * H(), 1.5, H() * 0.035) end end)
top("night", "Flickering light", "The lamp is broken", function() rect(0, 0, 0, 0.25 + 0.25 * math.abs(sin(os.clock() * 13) * sin(os.clock() * 7.7)), 0, 0, W(), H()) end)
top("frame", "Picture frame", "Hang it on the wall", function() local d = H() * 0.045; for i, c in ipairs({ { 0.45, 0.28, 0.1 }, { 0.75, 0.55, 0.2 }, { 0.35, 0.2, 0.08 } }) do local o, w = (i - 1) * d / 3, d / 3; rect(c[1], c[2], c[3], 1, o, o, W() - 2 * o, w); rect(c[1], c[2], c[3], 1, o, H() - o - w, W() - 2 * o, w); rect(c[1], c[2], c[3], 1, o, o, w, H() - 2 * o); rect(c[1], c[2], c[3], 1, W() - o - w, o, w, H() - 2 * o) end end)
CBM.on("draw", function() local f = byName[F.filter]; if f and f[3] and CBM.inLevel() then rect(f[3], f[4], f[5], math.min(0.95, f[6] * num("filter_strength", 1)), 0, 0, W(), H()) end end)

---------------------------------------------------------------- drawn on top
local function draws(id, name, about, fn, more) local t = more or {}; t.draw = fn; over:toggle("draw_" .. id, name, about, t) end
draws("cross", "Crosshair", "At the mouse", function() local x, y, s = cursor.x, cursor.y, H() * 0.02; rect(1, 0.3, 0.2, 1, x - 2 * s, y - 1, s * 1.4, 2); rect(1, 0.3, 0.2, 1, x + s * 0.6, y - 1, s * 1.4, 2); rect(1, 0.3, 0.2, 1, x - 1, y - 2 * s, 2, s * 1.4); rect(1, 0.3, 0.2, 1, x - 1, y + s * 0.6, 2, s * 1.4) end)
draws("laser", "Laser pointer", "From the slingshot to the mouse", function() local x, y = CBM.cursorWorld(); CBM.line(levelStartPosition.x, levelStartPosition.y, x, y, 7, 255, 40, 40, 90); CBM.line(levelStartPosition.x, levelStartPosition.y, x, y, 3, 255, 90, 90) end)
draws("arrows", "Arrows over enemies", "So you don't miss one", function() for _, o in ipairs(CBM.enemiesAlive()) do local y = o.y - (CBM.radius(o) or 0.2 * U) - (0.25 + 0.06 * sin(CBM.state.t * 6)) * U; CBM.line(o.x - 0.12 * U, y - 0.14 * U, o.x, y, 9, 255, 122, 26); CBM.line(o.x + 0.12 * U, y - 0.14 * U, o.x, y, 9, 255, 122, 26) end end)
draws("glow", "Glowing enemies", "Rings of light", function() for _, o in ipairs(CBM.enemiesAlive()) do local r = (CBM.radius(o) or 0.2 * U) / U * (1.4 + 0.15 * sin(CBM.state.t * 5 + o.x)); CBM.ring(o.x, o.y, r, 5, 255, 220, 90, 130); CBM.ring(o.x, o.y, r * 1.15, 3, 255, 220, 90, 60) end end)
draws("trails", "Everything leaves a trail", "Each thing that moves", function() for _, s in ipairs(Cheat.trails or {}) do CBM.line(s[1], s[2], s[3], s[4], 5, 255, 255, 255, math.max(0, 200 * (1 - (CBM.state.t - s[5]) / 1.2))) end end,
  { frame = function(dt) if not CBM.every("trails", 0.05, dt) then return end local l, t = {}, CBM.state.t; for _, s in ipairs(Cheat.trails or {}) do if t - s[5] < 1.2 and t >= s[5] and #l < 500 then l[#l + 1] = s end end CBM.loose(function(o) if Cheat.speed(o) > 0.5 and #l < 600 then l[#l + 1] = { o.cheatTX or o.x, o.cheatTY or o.y, o.x, o.y, t } end o.cheatTX, o.cheatTY = o.x, o.y end); Cheat.trails = l end, off = function() Cheat.trails = nil end })
draws("paths", "Paths of all shots", "They stay until the level ends", function() for _, w in ipairs(CBM.state.paths or {}) do for i = 2, #w do CBM.line(w[i - 1][1], w[i - 1][2], w[i][1], w[i][2], 6, w.c[1], w.c[2], w.c[3], 210) end end end,
  { launch = function(b) local s = CBM.state; s.paths = s.paths or {}; s.paths[#s.paths + 1] = { { b.x, b.y }, c = CBM.pick({ { 255, 122, 26 }, { 90, 220, 255 }, { 140, 255, 120 }, { 255, 230, 90 }, { 255, 120, 220 } }) }; if #s.paths > 12 then table.remove(s.paths, 1) end end,
    frame = function(dt) local s = CBM.state.paths; local b = flyingBird; if s and #s > 0 and alive(b) and b.x and CBM.every("paths", 0.05, dt) and #s[#s] < 160 then table.insert(s[#s], { b.x, b.y }) end end })
draws("pow", "Comic words", "Pow! Bam! Boom!", function() end, { hit = function(b, o, force) if (force or 0) > 12 and CBM.state.t - (Cheat.pow or -1) > 0.15 then Cheat.pow = CBM.state.t; local w, x, y = CBM.pick({ "Pow!", "Bam!", "Boom!", "Crash!", "Zack!", "Ouch!", "Wham!" }), b.x, b.y; CBM.paint(0.9, function(q) CBM.label(w, x, y - (0.3 + q * 0.5) * U, 0.7 + 0.5 * sin(math.min(1, q * 4) * pi / 2)) end) end end })
draws("range", "Reach of the slingshot", "How far a normal shot gets", function() local v, f = Cheat.starWars and 4.06 or 4.62, CBM.fall(); if f <= 0.05 then return end local r, px, py = v * v / f; for i = 0, 40 do local d = r * i / 40; local x = levelStartPosition.x + d * U; local y = levelStartPosition.y - (v * v / (2 * f) - f * d * d / (2 * v * v)) * U; if px then CBM.line(px, py, x, y, 6, 255, 122, 26, 200) end px, py = x, y end end)
draws("sun", "Rays from your bird", "Holy light", function() local b = flyingBird; if alive(b) and b.x then for i = 0, 11 do local a = i / 12 * 2 * pi + CBM.state.t * 1.5; CBM.line(b.x + cos(a) * 0.25 * U, b.y + sin(a) * 0.25 * U, b.x + cos(a) * 0.7 * U, b.y + sin(a) * 0.7 * U, 6, 255, 240, 150, 110) end end end)

---------------------------------------------------------------- music and sounds
sound:tools("Sound")
local tunes = { { "own", "The level's own" } }
for _, t in ipairs(CBM.tunes) do tunes[#tunes + 1] = t end
sound:choice("music", "Music", "", tunes, function(v)
  if not Cheat.starWars then
    if CBM.inLevel() then local t = blockTable.themes[objects.theme]; setMusic(v ~= "own" and v or t and t.music) end
    return
  end
  if musicToPlayNow then pcall(stopAudio, musicToPlayNow) end
  if Cheat.tune_ then pcall(stopAudio, Cheat.tune_); Cheat.tune_ = nil end
  if v == "own" then if CBM.inLevel() then pcall(handleLevelMusic) end else Cheat.tune_ = v; playAudio(v) end
end)
CBM.on("levelStart", function() local v = F.music; if v and v ~= "own" then CBM.after(0.5, function() if not Cheat.starWars then setMusic(v); return end if musicToPlayNow then pcall(stopAudio, musicToPlayNow) end Cheat.tune_ = v; playAudio(v) end) end end)
sound:action("quiet", "Stop all sounds", "Until the next one", function() for _, g in ipairs(CBM.sounds) do for _, s in ipairs(g.list) do pcall(stopAudio, s[1]) end end end, true)
local list = { { "none", "None" } }
for _, s in ipairs(not Cheat.starWars and Cheat.noises or { "tnt_explodes", "medium_explosion_01", "bubble_bounce", "star_1", "star_2", "coin_collect_01", "block_freeze", "carbonite_launch_01", "weapons_battledroid_laser_01", "weapons_jangofett_rocket_01", "weapons_lightsaber_boomerang_01", "ingame_piglazer_1", "ingame_lazerdeflected_2", "mighty_falcon_fly_63",
  "birds_chewbacca_specialactivate_1", "birds_3CPO_specialactivate_2", "birds_R2D2_special_activate_1", "birds_leia_specialactivate_lvl1", "birds_luke_specialactivate_1", "birds_hansolo_specialactivate_01", "birds_obiwan_young_special_lvl1_01", "birds_padawan_special_01", "birds_anakin_special_01", "pigs_darthsidious_special_01", "pigs_droideka_special_01", "pigs_royalguard_special_01" }) do list[#list + 1] = { s, (string.gsub(string.gsub(s, "_", " "), "special ?activate ?", "power ")) } end
sound:choice("snd_launch", "When you shoot", "", list)
sound:choice("snd_hit", "When a bird hits", "", list)
sound:choice("snd_gone", "When an enemy falls", "", list)
sound:choice("snd_break", "When a block breaks", "", list)
local function noise(id) local s = F[id]; if s and s ~= "none" and (Cheat.noise or 0) < 6 then Cheat.noise = (Cheat.noise or 0) + 1; playAudio(s) end end
CBM.on("update", function(dt) Cheat.noise = math.max(0, (Cheat.noise or 0) - dt * 12) end)
CBM.on("launch", function() noise("snd_launch") end)
CBM.on("birdHit", function() noise("snd_hit") end)
CBM.on("enemyDestroyed", function() noise("snd_gone") end)
CBM.on("broken", function() noise("snd_break") end)
sound:head("Every sound of the game")
for _, g in ipairs(CBM.sounds) do
  local q = sound:sub(g.name, #g.list .. " sounds")
  for _, s in ipairs(g.list) do q:put({ kind = "spawn", name = s[2], run = function() playAudio(s[1]) end }) end
end
