<p align="center"><a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me"><img src=".github/img/portada.en.jpg" alt="Stay With Me Split. She stays with both of you." width="100%"></a></p>

<p align="center">
  <a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me/archive/refs/heads/main.zip"><img src=".github/img/b-zip.en.svg" alt="Download ZIP"></a>
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007"><img src=".github/img/b-orig.en.svg" alt="Original mod"></a>
  <a href="#mods"><img src=".github/img/b-todos.en.svg" alt="All LX mods"></a>
</p>

<div align="center">

**English** · [Español](README.es.md) · [Русский](README.ru.md)

`Project Zomboid B42.23+` · `v0.1.0` · `CC0` · [What's new](CHANGELOG.md)

</div>

# LX Stay With Me Split-Screen + Gamepad

[Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007) is made for one player with a mouse. In split-screen, the second player could not talk to the companion, she shot them if they crossed her line of fire, and she left if the first player died. On a gamepad, her windows did not respond. Here 1 to 4 players share her on one PC, with a controller each.

<table>
  <tr>
    <td width="33%" valign="top">Any of you can talk to her, heal her and give her work.</td>
    <td width="33%" valign="top">Her wheel, menu and window on your half, with your gamepad.</td>
    <td width="33%" valign="top">If one of you dies, she carries on with the other.</td>
  </tr>
</table>

> [!NOTE]
> **Early version.** Tested only outside the game so far, with its Lua engine, 1 to 4 players and simulated controllers. It still needs a real game. If something fails, tell me which window and which player.

<h3><img src=".github/img/t-hace.en.svg" alt="What it does" width="100%"></h3>

### One companion for everybody

- **She follows whoever asks.** She goes with whoever tells her "come with me", and obeys whoever gave the last order until it is done.
- **If one of you dies, she stays with the others.** Mourning starts when nobody is left.
- **She never shoots a player** or scares them like a zombie, and she keeps everybody company.
- **She does not vanish while somebody is near**, and does not disturb whoever is sleeping. Before, only player 1 counted.

### Each on their own half

- **Your own wheel, menu and window.** They open on the part of the screen of whoever asked, and what one player does never closes the others' windows.
- **Everything works on a gamepad.** Clothes, looks, skills, home, chores, looting, settings, marking work areas and typing her name.
- **What she says and does.** The speech bubble, subtitles, progress bar and markers are drawn for each player and stay on their half.
- **Her inventory** shows in the loot window of whoever stands next to her.

### Under the hood

- **Lighter.** With 300 zombies loaded, the mod's work per frame drops by 29%, measured outside the game.
- **Nothing of Stay With Me is redistributed.** Its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped and you are told on screen when the game starts.

<h3><img src=".github/img/t-mando.en.svg" alt="On the gamepad" width="100%"></h3>

Her wheel opens with <kbd>D-pad up</kbd>, and you can change that in the sandbox options, under Stay With Me. If the game already uses that direction, for a vehicle or an animal, the game's wheel opens with her as one more option.

| Button | On the wheel | In a window |
|---|---|---|
| <kbd>Right stick</kbd> | Point at an option |  |
| <kbd>D-pad</kbd> | Point at an option | Move between controls |
| <kbd>A</kbd> | Choose | Choose, tick or open a list |
| <kbd>B</kbd> | Back or close | Back or close |
| <kbd>LB</kbd> <kbd>RB</kbd> | Choose | Previous and next tab |

**Full menu** opens the same list as the mouse right-click, and **Window** opens her sheet. When marking an area, the left stick moves, <kbd>A</kbd> marks the corners and <kbd>B</kbd> cancels.

Player 1 can use keyboard and mouse or a controller. The others need a controller.

<h3><img src=".github/img/t-instalar.en.svg" alt="Installing" width="100%"></h3>

**Needs:** [Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007).

1. **Get the ZIP.** It is not on Steam yet: [download it here](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me/archive/refs/heads/main.zip), unzip it and copy the folder to your mods, as explained below. On Steam, subscribe to [Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007).
2. **Put LX below.** Under **Mods** in the main menu, enable them all and keep this one after Stay With Me. `mod.info` already declares it. Enabling it once covers every player. Saves keep their own list: change it there too.

<details>
<summary><b>Installing by hand</b></summary>

1. Download [the ZIP](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me/archive/refs/heads/main.zip) and unzip it.
2. Rename the folder `LX_SPLITSCREEN_GAMEPAD_Stay-With-Me-main` to `LX_SPLITSCREEN_GAMEPAD_Stay-With-Me` and copy it into your mods folder:
   - Windows: `C:\Users\<you>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. The result must be `...\Zomboid\mods\LX_SPLITSCREEN_GAMEPAD_Stay-With-Me\42\mod.info`. Start the game, open **Mods** and enable it.

</details>

### Known limits

- There is one companion: friendship, romance and skills are shared too.
- On an online server she is still player 1's companion, as in the original. Not tested there.
- Creating her character before the game starts stays as in the original, with the mouse.
- With four players at 1280x720 the windows barely fit.
- Made for Stay With Me 0.7.8.1. It has no Java part.

<a name="mods"></a>

<h3><img src=".github/img/t-suite.en.svg" alt="More mods for two" width="100%"></h3>

**Mods ask for “the player”. Player 1 always answers.** Split-screen is the mode that carries the most bugs in stable B42, and the mods worth playing with are built for singleplayer or online. On a gamepad it is worse: the new aiming will not even let you shoot a zombie on the ground. The LX mods close that gap. Each one stands alone: install only what you need.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Hit the one crawling at your feet again." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Bandits finally know there are two of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Two go in. Two come out." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Call a cab in the middle of the apocalypse." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/m-juan-de-los-muertos.jpg" alt="Juan de los Muertos. We kill your loved ones. How may I help you?" width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. NPCs see both of you. And act on it." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_CoopFixes"><img src=".github/img/m-coop-fixes.jpg" alt="Co-op Fixes. The one to install first." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. Player 2 gets to fly too." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. One drives. The other shoots from the roof." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/m-companion-command.jpg" alt="Companion Command. A squad for each of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING"><img src=".github/img/m-quick-build.jpg" alt="Quick Build. Build without opening the giant window." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE"><img src=".github/img/m-starter-kit.jpg" alt="Starter Kit. Shotgun, machete and backpack from minute one." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE"><img src=".github/img/m-skills-boost.jpg" alt="Skills Boost. Start fighting, not grinding." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit"><img src=".github/img/m-nextgen-npc.jpg" alt="NextGen NPC Split. Amy cooks for both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC"><img src=".github/img/m-living-npc.jpg" alt="Living NPC Split. Two families. One screen." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend"><img src=".github/img/m-revive-friend.jpg" alt="Revive Friend Split. One button to get your friend back up." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo"><img src=".github/img/m-yo-te-llevo.jpg" alt="Yo Te Llevo Split. Leg wound? Get on my shoulder." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL"><img src=".github/img/m-last-hospital.jpg" alt="Last Hospital Split. One story, told to both of you." width="15%"></a>
<img src=".github/img/m-stay-with-me-aca.jpg" alt="Stay With Me Split. She stays with both of you." width="15%">
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod"><img src=".github/img/m-girlfriend.jpg" alt="Girlfriend Mod Split. One partner each. Nobody shares." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TheodoreSplit"><img src=".github/img/m-theodore.jpg" alt="Theodore Split. Your son finally sees both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NPCBasesSplit"><img src=".github/img/m-npc-bases.jpg" alt="NPC Bases Split. The map keeps filling up as you travel." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HydeCoSplit"><img src=".github/img/m-underground.jpg" alt="Knox Underground Split. Go down together. One mask each." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER"><img src=".github/img/m-texture-optimizer.jpg" alt="Texture Optimizer. A car shows up and the screen doesn’t freeze." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_GunworksSplit"><img src=".github/img/m-gunworks.jpg" alt="Gunworks Split. The grenade lands where you aim." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_LifestyleSplit"><img src=".github/img/m-lifestyle.jpg" alt="Lifestyle Split. Dance together. The world already ended." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_RasBodySplit"><img src=".github/img/m-ras-body.jpg" alt="ra’s Body Split. Player 2 comes back just as you left them." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp"><img src=".github/img/m-bandits-vehicles.jpg" alt="Bandits Vehicles Split. They come by car. And now for both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs"><img src=".github/img/m-low-pc.jpg" alt="Better Performance. Don’t let the body pile slow you down." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE"><img src=".github/img/m-split-performance.jpg" alt="Split-Screen Performance. The game paints everything twice. This mod spreads it out." width="15%"></a>
</p>

<details>
<summary><b>What each one does</b></summary>

- [LX Split Aim](https://github.com/litoxperaloca/LX_SplitAim). Hit the one crawling at your feet again.
- [LX Bandits Split-Screen Fix](https://github.com/litoxperaloca/LX_BanditsSplit). Bandits finally know there are two of you.
- [LX Extraction Mode Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad). Two go in. Two come out.
- [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver). Call a cab in the middle of the apocalypse.
- [LX Juan de los Muertos](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS). We kill your loved ones. How may I help you?
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). NPCs see both of you. And act on it.
- [LX Coop Fixes](https://github.com/litoxperaloca/LX_CoopFixes). The one to install first.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). Player 2 gets to fly too.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). One drives. The other shoots from the roof.
- [LX Companion Command Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand). A squad for each of you.
- [LX Split-Screen Quick Build](https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING). Build without opening the giant window.
- [LX Split-Screen Welcome Package](https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE). Shotgun, machete and backpack from minute one.
- [LX Split-Screen Skills Boost](https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE). Start fighting, not grinding.
- [LX NextGen NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_NextGenNPCSplit). Amy cooks for both of you.
- [LX Living NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC). Two families. One screen.
- [LX Revive Friend Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend). One button to get your friend back up.
- [LX Yo Te Llevo Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo). Leg wound? Get on my shoulder.
- [LX Last Hospital Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL). One story, told to both of you.
- [LX Girlfriend Mod Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod). One partner each. Nobody shares.
- [LX Theodore Split-Screen Fix](https://github.com/litoxperaloca/LX_TheodoreSplit). Your son finally sees both of you.
- [LX NPC Bases Split-Screen Fix](https://github.com/litoxperaloca/LX_NPCBasesSplit). The map keeps filling up as you travel.
- [LX HydeCo Underground Split-Screen Fix](https://github.com/litoxperaloca/LX_HydeCoSplit). Go down together. One mask each.
- [LX Split-Screen Texture Optimizer](https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER). A car shows up and the screen doesn’t freeze.
- [LX Gunworks Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_GunworksSplit). The grenade lands where you aim.
- [LX Lifestyle Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_LifestyleSplit). Dance together. The world already ended.
- [LX ra's Body Mod Split-Screen Fix](https://github.com/litoxperaloca/LX_RasBodySplit). Player 2 comes back just as you left them.
- [LX Bandits Vehicles Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp). They come by car. And now for both of you.
- [LX Better Performance on Low PCs](https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs). Don’t let the body pile slow you down.
- [LX Split-Screen Performance](https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE). The game paints everything twice. This mod spreads it out.

</details>

Found a bug? [Tell me here](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me/issues) and attach the end of your `console.txt` file.

If these mods made your co-op run work, you can buy me a coffee.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.en.svg" alt="Buy me a coffee"></a>

### License

**CC0 1.0 Universal**, public domain. Do whatever you want with it: copy it, change it, put it in a modpack, publish it, sell it. No permission needed, no credit required (though it is always welcome). See [`LICENSE`](LICENSE). That covers this mod's own code. Stay With Me belongs to Albrecht and ComeAndSee, all rights reserved: ask them before using their files. The patches quote short snippets of its code, only to find where to apply: those snippets belong to their authors and are not covered by CC0.

How it is built, for anyone reading the code: [in Spanish](README.es.md).

<p align="center"><sub>Mods made by <a href="https://github.com/litoxperaloca">litoxperaloca</a>, not affiliated with The Indie Stone. Project Zomboid is theirs, and each original mod belongs to its author.</sub></p>
