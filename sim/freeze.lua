local Freeze = {}

local function refuse(_, key)
  error("this table is frozen: can't set " .. tostring(key), 2)
end

-- A copy of `source` that can't be changed, at any depth. ipairs, pairs and # work on it; next
-- and table.unpack see an empty table.
function Freeze.deep(source)
  local contents = {}
  for key, value in pairs(source) do
    contents[key] = type(value) == "table" and Freeze.deep(value) or value
  end
  return setmetatable({}, {
    __index = contents,
    __newindex = refuse,
    __len = function() return #contents end,
    __pairs = function() return pairs(contents) end,
  })
end

return Freeze
