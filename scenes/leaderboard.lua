-- The online top 10, and the player's choices about it.
local Leaderboard = require("lib.leaderboard")
local MovingSky = require("vfx.moving_sky")
local OptionList = require("ui.option_list")

local TOP_Y, ROW = 112, 27
local RANK_X, LETTERS_X, SCORE_X = 200, 260, 450 -- the score's is its right side
local OWN_Y, STATUS_Y, OPTIONS_X, OPTIONS_Y = 392, 432, 230, 478

local BACK, POST, LETTERS, REMOVE = "Back", "Post my scores", "Change my letters", "Remove my score"
local KEEP, CONFIRM_REMOVE = "Keep it", "Remove it"

local Screen = {}

local function options(state)
  if state.removing then return { KEEP, CONFIRM_REMOVE } end
  if state.board.player.posting then return { BACK, LETTERS, REMOVE } end
  return { BACK, POST }
end

local function ask_removal(state, removing)
  state.removing, state.current_option = removing, 1
end

local ACTIONS = {
  [BACK] = function(state) Scene.switch_to(state, Scene.MAIN_MENU) end,
  [POST] = function(state) Scene.switch_to(state, Scene.SIGN) end,
  [LETTERS] = function(state) Scene.switch_to(state, Scene.SIGN) end,
  [REMOVE] = function(state) ask_removal(state, true) end,
  [KEEP] = function(state) ask_removal(state, false) end,
  [CONFIRM_REMOVE] = function(state)
    Leaderboard.leave(state.board)
    ask_removal(state, false)
  end,
}

function Screen.init(state)
  ask_removal(state, false)
  Music.play(Music.MAIN_MENU)
end

function Screen.close(state)
  state.current_option, state.removing = nil, nil
end

function Screen.update(dt, state)
  MovingSky.update(dt)
  Leaderboard.want_list(state.board)

  if input.pressed(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    ACTIONS[state.removing and KEEP or BACK](state)
    return
  end
  local labels, confirmed = options(state), nil
  state.current_option, confirmed = OptionList.update(labels, state.current_option)
  if confirmed then ACTIONS[labels[state.current_option]](state) end
end

local function draw_place(y, rank, letters, score, color)
  gfx.text_ex(rank .. ".", RANK_X, y, 2, 0, color, 1, 0)
  gfx.text_ex(letters, LETTERS_X, y, 2, 0, color, 1, 0)
  gfx.text_ex(score, SCORE_X - neko.measure_text(tostring(score), 2), y, 2, 0, color, 1, 0)
end

local function draw_list(list)
  local own = list.own
  for i, entry in ipairs(list.entries) do
    local is_own = own and own.rank == entry.rank
    draw_place(TOP_Y + (i - 1) * ROW, entry.rank, entry.letters, entry.score, is_own and Colors.YELLOW or Colors.WHITE)
  end
  if own and own.rank > #list.entries then draw_place(OWN_Y, own.rank, "you", own.score, Colors.YELLOW) end
  if #list.entries == 0 then Scene.center_text("No scores yet: be the first", 2, 220, 0, 0, Colors.SILVER, 1) end
end

local function status(state)
  if state.removing then return "Remove your score from the leaderboard?" end
  return Online.status(state.board)
    or state.board.player.posting and "You sign as " .. state.board.player.letters
    or "Your scores stay on this device"
end

function Screen.draw(state)
  local board = state.board
  MovingSky.draw()
  Scene.center_text("Leaderboard", 4, 40, 4, 4, Colors.NIGHT, 1)
  Scene.center_text("Leaderboard", 4, 40, 0, 0, Colors.YELLOW, 1)
  if board.list then
    draw_list(board.list)
  else
    local text = board.failed and "The leaderboard can't be reached" or "Loading..."
    Scene.center_text(text, 2, 220, 0, 0, Colors.SILVER, 1)
  end
  if board.list and board.failed then
    Scene.center_text("This list may be old", 1, 92, 0, 0, Colors.SILVER, 1)
  end
  Scene.center_text(status(state), 2, STATUS_Y, 0, 0, Colors.WHITE, 1)
  OptionList.draw(options(state), state.current_option, OPTIONS_X, OPTIONS_Y)
end

return Screen
