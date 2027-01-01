<div align="center">

**English** · [Español](README.es.md) · [Русский](README.ru.md)

`Project Zomboid B42.23+` · `v0.1.0` · [Changes](CHANGELOG.md) · `CC0`

</div>

# LX Stay With Me: split-screen and gamepads

Split-screen (splitscreen, local co-op) and gamepad patch for [Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007), on Project Zomboid Build 42: 1 to 4 players, one PC, a controller each.

Stay With Me is made for one player with a mouse. In split-screen the second player could not talk to the companion, she shot them if they crossed her line of fire, she scared them like a zombie, and she left if the first player died. With a controller, her windows did not respond.

> [!NOTE]
> **Early version.** So far tested outside the game, with 1, 2, 3 and 4 players and simulated controllers. If something fails, tell me which window and which player.

## What it does

- **One companion for everybody.** She follows whoever tells her "come with me" and obeys whoever gave the last order until it is done.
- **If one of you dies, she stays with the others.** Mourning starts when nobody is left.
- **Each player has their own wheel, menu and window**, on their own part of the screen.
- **Everything works with a controller.** Clothes, looks, skills, home, chores, looting, settings, marking areas and typing her name.
- **She never shoots a player** or scares them, and she keeps everybody company.
- **Speech bubble, subtitles, progress bar and markers** are drawn for each player and stay on their half.
- **Her inventory** shows in the loot window of whoever stands next to her.
- **She does not vanish while somebody is near**, and does not wake whoever is sleeping.
- **Lighter.** With 300 zombies loaded, the mod's work per frame drops by 29% in our measurements.
- **Nothing of Stay With Me is redistributed.** Its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped and you are told on screen when the game starts.

## Gamepad

Her wheel opens with <kbd>D-pad up</kbd>. You can change it in the game's sandbox options, under Stay With Me. If the game already uses that direction (a vehicle, an animal), the game's wheel opens with her as one more option.

| Button | On the wheel | In a window |
|---|---|---|
| <kbd>Right stick</kbd> or <kbd>D-pad</kbd> | Point at an option | <kbd>D-pad</kbd>: move between controls |
| <kbd>A</kbd> | Choose | Choose, tick, open a list |
| <kbd>B</kbd> | Back or close | Back or close |
| <kbd>LB</kbd> <kbd>RB</kbd> | Choose | Previous and next tab |

On the wheel, **Full menu** opens the same list as the mouse right-click, and **Window** opens her sheet. When marking an area, the left stick moves, <kbd>A</kbd> marks the corners and <kbd>B</kbd> cancels.

Player 1 can use keyboard and mouse or a controller; the others need a controller.

## Installing

**Needs:** [Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007).

1. Copy the folder to `C:\Users\<you>\Zomboid\mods\` (Linux: `~/Zomboid/mods/`, macOS: `~/Library/Application Support/Zomboid/mods/`).
2. Under **Mods** in the main menu, enable both and keep this one after Stay With Me. Each save keeps its own list: change it there too.

Made for Stay With Me 0.7.8.1. It has no Java part.

## Known limits

- There is one companion. Friendship, romance and skills are shared too.
- On an online server she is still player 1's companion, as in the original. Not tested there.
- Creating her character before the game starts stays as in the original, with the mouse.
- With four players at 1280x720 the windows barely fit.

## License

CC0 1.0, public domain, for this mod's own code. Stay With Me belongs to Albrecht and ComeAndSee, all rights reserved: ask them before using their files.
