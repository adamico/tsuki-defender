-- The online leaderboard of this game: how the library is set up, what a run posts, when the
-- choices are saved, and what to tell the player. `state.board` is the library's.
local Leaderboard = require("lib.leaderboard")

-- Raise it when the scoring changes, here and in the server's src/games.js, the server first.
local RULES = 1
local SERVER = "wss://leaderboard.nekomata-engine.workers.dev"

local Online = {}

function Online.setup(game_id)
  Leaderboard.setup({
    server = Dev.leaderboard_server or SERVER,
    game_id = game_id,
    rules = RULES,
  })
end

function Online.load(state)
  local saved = neko.load() or {}
  state.board = Leaderboard.new(saved.leaderboard)
end

-- Call it every frame. Nothing connects while a run is played.
function Online.update(dt, state)
  if Leaderboard.update(state.board, dt, state.journey == nil) then
    neko.save({ leaderboard = Leaderboard.to_save(state.board) })
  end
end

-- `result` is a finished journey's. It waits in the save until the player has said yes.
function Online.post(state, result)
  Leaderboard.post(state.board, { score = result.total, seconds = result.seconds, wave = result.wave })
end

-- Whether to ask the player, who hasn't said yes or no yet, about the run that just ended.
function Online.should_ask(state)
  return state.board.player.posting == nil and state.board.unsent ~= nil
end

-- What happened to the last run, or nil if there is nothing to say.
function Online.status(board)
  if not board.player.posting then return nil end
  if Leaderboard.needs_letters(board) then
    return "The server refused " .. board.player.letters .. ": choose other letters"
  end
  if board.posted then
    return "Your best is " .. board.posted.score .. ", rank " .. board.posted.rank .. " online"
  end
  if board.failed then
    return board.unsent and "No connection: your score is kept for later" or "No connection"
  end
  if board.unsent then return "Sending your score..." end
end

return Online
