# Tsuki Defender

A rat defends its cheese Moon. Pull and push invaders with a gravity staff, away from the soft side.

One side of the Moon is hard and safe, the other is soft and edible. Pull invaders in, push them
away, and throw them at the hard side or at each other. Slow ones latch on and eat: pluck them off
before they run with a piece. Bring loose pieces home gently and press them back in beside a hole.
Five waves, one life.

## Play

With [nekomata](https://github.com/nekomata-engine/nekomata) 4.3 on your `PATH`:

```sh
nekomata run .
```

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Fly | <kbd>W</kbd><kbd>A</kbd><kbd>S</kbd><kbd>D</kbd> | left stick or d-pad |
| Aim | mouse | right stick |
| Pull | left button | left trigger |
| Push | right button | right trigger |

<kbd>Space</kbd> pauses, and <kbd>Esc</kbd> opens the menu where keys
can be changed.

The game has an online leaderboard. It asks after your first run, and sends nothing before you say yes:
then your three letters, a random id, and each best run's score, wave and time.

## License

The code is [MIT](LICENSE). The sounds and sprites are CC BY 4.0, and the rat is CC BY-SA 4.0: see
[LICENSE-ASSETS.md](LICENSE-ASSETS.md).

## Credits

- Game by kc00l
- The rat, from the Liberated Pixel Cup collection: bluecarrot16, JaidynReiman, Benjamin K. Smith
  (BenCreating), Evert, Eliza Wyatt (ElizaWy), TheraHedwig, MuffinElZangano, Durrani, Johannes
  Sjölund (wulax), Stephen Challener (Redshrike), Napsio (Vitruvian Studio), Michael Whitlock
  (bigbeargames), Matthew Krohn (makrohn), Nila122 and macmanmatty. Who made what is in
  [images/rat_credits.txt](images/rat_credits.txt)
- Colours: Sweetie 16 by GrafxKid
- Leaderboard library (`lib/leaderboard.lua`, MIT) and server by Nekomata
- Made with [nekomata](https://github.com/nekomata-engine/nekomata)

This repository gets a copy of the game at each release. Development happens elsewhere.
