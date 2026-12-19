# CozyLofi — Dark Teal Glass & Neon HUD Rainmeter Suite

![CozyLofi Desktop Preview](assets/preview.png)

A lightweight, containerless dark-teal glassmorphism + neon HUD Rainmeter skin suite for Windows 11, inspired by the *Hello World!* pixel developer desk aesthetic (Electric Cyan `#4DE6F2`, Neon Pink `#FF3B8D`, Acid Lime `#9EF054`, Cyber Yellow `#F5DC6B`).

> The matching 1080p wallpaper is included at [`assets/wallpaper.png`](assets/wallpaper.png).

## Included Widgets

| Widget | Path | Description |
| --- | --- | --- |
| **Floating Clock** | `Clock/Clock.ini` | Clean containerless `HH:MM` + date with drop shadow |
| **Universal Now Playing** | `NowPlaying/NowPlaying.ini` | Detects live music & album/video thumbnails from **all Windows sources** (Spotify, YouTube/Opera GX, Chrome, Edge, VLC, etc.) via Windows SMTC + Prev / Play-Pause / Next controls |
| **Task Manager HUD** | `SystemCard/SystemCard.ini` | Compact neon rings for **SSD C:** & **Recycle Bin** (left-click open / middle-click empty) + 5 live Task-Manager-style scrolling graphs (**Battery**, **RAM**, **CPU**, **Intel iGPU**, **NVIDIA RTX dGPU**) with automatic DXGI LUID detection |
| **Power Mode Switcher** | `PowerModes/PowerModes.ini` | Containerless neon pills to switch **Battery** (Best Power Efficiency, 60 Hz, Boost Off), **Coding** (Balanced, 144 Hz, Efficient Boost), and **Gaming** (Best Performance, 144 Hz, Aggressive Boost) |
| **Floating Icon Dock** | `Dock/Dock.ini` | Containerless quick-launch icon dock with hover lift + neon glow bar |
| **Phone-Style Games Folder** | `GamesFolder/GamesFolder.ini` | Frosted-glass app-folder popup displaying all shortcuts from `Desktop\Games` with extracted icons (rebuild anytime via `@Resources/BuildGamesFolder.ps1`) |
| **Power & Utility Bar** | `PowerMenu/PowerMenu.ini` | Containerless top-left utility icons: Shut Down (double-click), Restart (double-click), Sleep, Lock Screen, and Task Manager |

## Installation

1. Install [Rainmeter](https://www.rainmeter.net/) (Windows 10/11) and ensure **Cascadia Mono** font is available (included in Windows 11).
2. Clone or copy this repository into your Rainmeter Skins folder:
   ```powershell
   git clone https://github.com/SpaceMan586/cozylofi-rainmeter.git "$env:USERPROFILE\Documents\Rainmeter\Skins\CozyLofi"
   ```
3. Open Rainmeter, click **Refresh All**, and load the skins you want from `CozyLofi\`.
4. *(Optional)* Customize folder/app paths in `Dock/Dock.ini`, and run `@Resources/BuildGamesFolder.ps1` to populate `GamesFolder` from your own `Desktop\Games` folder.
