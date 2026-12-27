local EndScreen = require("scenes.end_screen")

return EndScreen.new({
  title = "Victory!",
  title_color = Colors.ORANGE,
  background = Colors.GREEN,
  time_label = "Finished in",
  sound = Sfx.VICTORY,
})
