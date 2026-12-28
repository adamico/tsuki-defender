-- Turns what the journey reported into sound and particles. Each topic has `on`, a function
-- (event, leg) by event name, and may have `each_step`, called with the leg once a step. A leg
-- that has ended stands still, so it isn't called then.
local TOPICS = {
  require("moon.feedback.beam"),
  require("moon.feedback.contact"),
  require("moon.feedback.flight"),
  require("moon.feedback.health"),
  require("moon.feedback.impact"),
  require("moon.feedback.motes"),
  require("moon.feedback.seats"),
  require("moon.feedback.theft"),
  require("moon.feedback.waves"),
  require("moon.feedback.work"),
}

local Feedback = {}

-- Call after every step: the next one replaces the events.
function Feedback.play(journey)
  for _, topic in ipairs(TOPICS) do
    if topic.each_step and not journey.leg.ending then topic.each_step(journey.leg) end
    for _, event in ipairs(journey.events) do
      local react = topic.on[event.name]
      if react then react(event, journey.leg) end
    end
  end
end

return Feedback
