# Platboomer
A game where you propel yourself with a rocket launcher to navigate the levels and solve the puzzles

![Platboomer gameplay demo](build-assets/demo.gif)

## About the game
Instead of a jump button, you've got the ability to shoot rocket bullets to propel yourself and interact with your environment. Mainly a platformer and action game, sometimes a puzzle or two. It's simple to start, yet you'll need to master the explosion physics to beat the Platboomer challenge. Crates, spikes, gaps, platforms, lasers, buttons, expect all this and more in your journey.

## Controls
### Gameplay
* **AD** - Move
* **Left mouse click** - Shoot
* **R/U** - **R**eset level (or sepukk**U**)
* **Space** - Toggle zooming out

### Menu
* **Esc/P** - Toggle pause
* **H** - (While paused) - Goes back to level hub
* **Wheel scroll** - (While paused) - Changes volume
* **M** - Toggles mute
* **F1** - Toggles debug menu
* **F10** - Changes CRT shader mode

**That's it.** Simple controls, hard to master

## Download
Go to [the releases page](https://github.com/Br-Zueira/Platboomer/releases) on the [Platboomer repository](https://github.com/Br-Zueira/Platboomer/) and download a release

### Platforms
Supported platforms: Windows x86-64 64-bits, Linux x86-64 64-bits and macOS 
For non supported platforms, download the `universal .love` release along with the Love runtime for your platform and open the release with Love 
Run `love /path/to/platboomer.love` on your OS terminal or double click `platboomer.love` and `Open with LÖVE` if your OS/desktop environment supports it 
I didn't test like Windows XP or Linux 1.0, so use the latest versions of your platform to ensure compatibility. Also, I don't have a mac to test the macOS release so it may fail, but if you're using the latest macOS it should work, and Windows and Linux builds were properly tested and ensured to work.
Note: I wanted to include Linux ARM64 support, as I'm coding this through a Raspberry Pi 500, but apparently Love2D doesn't have prebuilt ARM AppImage for fusing as it does with x86-64, so if you're on ARM, do the non supported platform method.

## Credits
* **Myself (Br-Zueira):** Concept, ideas, code, logo, packaging, etc
* **Love2D:** The framework that makes this game possible
* **Zip and appimagetool:** Tools used for bundling and packaging the game
* **Pixilart:** Used to draw the game logo
* **Hack Club and the Crossroads YSWS program:** The reason for this project to ever exist