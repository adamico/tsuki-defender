local EndScreen = require("scenes.end_screen")

return EndScreen.new({
  title = "Game Over!",
  title_color = Colors.YELLOW,
  background = Colors.PURPLE,
  time_label = "Survived for",
  sound = Sfx.GAME_OVER,
})
