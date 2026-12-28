local MovingSky = require("vfx.moving_sky")

local TEXT_COLOR = Colors.WHITE
local HEADING_COLOR = Colors.YELLOW

-- Everyone in images/rat_credits.txt, which says who made what.
local RAT_ARTISTS = {
  "bluecarrot16", "JaidynReiman", "Benjamin K. Smith (BenCreating)", "Evert",
  "Eliza Wyatt (ElizaWy)", "TheraHedwig", "MuffinElZangano", "Durrani",
  "Johannes Sjölund (wulax)", "Stephen Challener (Redshrike)", "Napsio (Vitruvian Studio)",
  "Michael Whitlock (bigbeargames)", "Matthew Krohn (makrohn)", "Nila122", "macmanmatty",
}

local ARTISTS_Y, ROW = 292, 18
local COLUMNS = { 40, 340 }

local Credits = {}

function Credits.init(_state)
end

function Credits.close(_state)
end

function Credits.update(dt, state)
  MovingSky.update(dt)
  if input.pressed(input.BTN1) or input.pressed(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    Scene.switch_to(state, Scene.MAIN_MENU)
  end
end

local function draw_rat_artists()
  Scene.center_text("The rat", 2, 212, 0, 0, HEADING_COLOR, 1)
  Scene.center_text("from the Liberated Pixel Cup collection, under CC BY-SA 4.0", 1, 240, 0, 0, TEXT_COLOR, 1)
  Scene.center_text("Its eyebrows, by ElizaWy: OGA-BY 3.0", 1, 258, 0, 0, TEXT_COLOR, 1)

  local rows = math.ceil(#RAT_ARTISTS / #COLUMNS)
  for i, artist in ipairs(RAT_ARTISTS) do
    local x = COLUMNS[(i - 1) // rows + 1]
    gfx.text(artist, x, ARTISTS_Y + (i - 1) % rows * ROW, TEXT_COLOR)
  end

  Scene.center_text("Who made what: images/rat_credits.txt", 1, ARTISTS_Y + rows * ROW + 12, 0, 0, TEXT_COLOR, 1)
end

function Credits.draw(_state)
  MovingSky.draw()
  Scene.center_text("CREDITS", 4, 40, 0, 0, TEXT_COLOR, 1)
  Scene.center_text("Game by kc00l", 2, 112, 0, 0, TEXT_COLOR, 1)
  Scene.center_text("Made with NEKOMATA", 2, 140, 0, 0, TEXT_COLOR, 1)
  Scene.center_text("Colours: Sweetie 16 by GrafxKid", 2, 168, 0, 0, TEXT_COLOR, 1)
  draw_rat_artists()

  if math.floor(neko.elapsed * 2) % 2 == 0 then
    Scene.center_text("Press [" .. input.mapping_for(input.BTN1) .. "] to return to Main Menu",
      2, neko.GAME_H - 80, 0, 0, TEXT_COLOR, 1)
  end
end

return Credits
