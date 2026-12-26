-- The game's two loops. A song written in nekomata's song editor (songs/<name>.lua) plays if
-- there is one; until then the recording music/music_<name>.ogg does. A release has neither, so it
-- is silent: the recordings may not be shared.
local Music = {}

Music.GAMEPLAY = "gameplay"
Music.MAIN_MENU = "main_menu"

local playing

local function find_song(name)
  local module = "songs." .. name
  local ok, result = pcall(require, module)
  if ok then return result end
  if tostring(result):find("module '" .. module .. "' not found", 1, true) then return nil end
  error(result, 0) -- the file is there but broken: say so instead of playing the old loop
end

function Music.stop()
  music.stop()
  if playing then song.stop(playing) end
  playing = nil
end

function Music.play(name)
  Music.stop()
  local data = find_song(name)
  if data then
    playing = song.compile(data)
    song.play(playing)
  else
    music.loop("music_" .. name)
  end
end

return Music
