-- based on a first version by @jron on usagi discord
local Menu = { Items = {} }

local MenuItem = {}
MenuItem.__index = MenuItem

function MenuItem:new(name, get, callback)
  return setmetatable({ name = name, get = get, callback = callback }, self)
end

local function toggle_format(name, value)
  local formatted = value and "on" or "off"
  return string.format("%s: %s", name, formatted)
end

function MenuItem:label()
  if not self.get then return self.name end
  return toggle_format(self.name, self.get())
end

function Menu:add_toggle(name, get, toggle)
  local item = MenuItem:new(name, get, function()
    toggle()
    return true
  end)
  table.insert(self.Items, item)
end

-- Plain action: label only, closes the menu unless fn returns true.
function Menu:add_action(name, fn)
  table.insert(self.Items, MenuItem:new(name, nil, function()
    return fn() == true
  end))
end

function Menu:draw()
  -- Every frame we clear and rebuild the menu
  neko.clear_menu_items()
  for _, menu_item in ipairs(self.Items) do
    neko.menu_item(
      menu_item:label(),
      menu_item.callback)
  end
end

function Menu:clear()
  self.Items = {}
end

return Menu
