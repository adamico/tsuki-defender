-- Finds the horizontal runs of one look in a row of pixels. The Moon is drawn as such runs, because
-- a call per pixel ate the frame.
local Runs = {}

-- Adds to `runs` those in row y from left to right. `look_at(x)` is what a pixel looks like, false
-- or nil where nothing is drawn.
function Runs.add_row(runs, y, left, right, look_at)
  local run
  for x = left, right do
    local look = look_at(x)
    if run and run.look == look then
      run.length = run.length + 1
    elseif look then
      run = { x = x, y = y, length = 1, look = look }
      runs[#runs + 1] = run
    else
      run = nil
    end
  end
end

return Runs
