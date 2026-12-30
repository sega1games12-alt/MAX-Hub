# ⚡ MAX Hub (v2.1)

[![Version](https://img.shields.io/badge/version-2.1.0-brightgreen.svg?style=for-the-badge)](https://github.com/sega1games12-alt/MAX-Hub)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)
[![Roblox](https://img.shields.io/badge/Platform-Roblox-red.svg?style=for-the-badge)](https://www.roblox.com/)
[![Game](https://img.shields.io/badge/Game-Murder%20Mystery%202-orange.svg?style=for-the-badge)](https://www.roblox.com/games/142823291/Murder-Mystery-2)


🎬 **Video overview:** https://www.youtube.com/watch?v=_TYa3lmW6Tc&t=5s


**MAX Hub** is an advanced and optimized script hub for **Murder Mystery 2**. 
It features everything from a smart auto-farm with physics bypass to a trade calculator and visual effects.

---

## 📸 Screenshots

| Farm | Combat | Move |
|:---:|:---:|:---:|
| ![Farm](assets/RobloxScreenShot20261227_124447241.png) | ![Combat](assets/RobloxScreenShot20261227_124450479.png) | ![Move](assets/RobloxScreenShot20261227_124501633.png) |

| Players | Visuals | Spectating |
|:---:|:---:|:---:|
| ![Players](assets/RobloxScreenShot20261227_124511877.png) | ![Visuals](assets/RobloxScreenShot20261227_124518430.png) | ![Spectating](assets/RobloxScreenShot20261227_124714621.png) |

| Values | Trade |
|:---:|:---:|
| ![Values](assets/RobloxScreenShot20261227_124531102.png) | ![Trade](assets/RobloxScreenShot20261227_124549450.png) |

<details>
<summary>⚙️ Settings (5 screenshots)</summary>

![Settings 1](assets/RobloxScreenShot20261227_124608204.png)
![Settings 2](assets/RobloxScreenShot20261227_124613265.png)
![Settings 3](assets/RobloxScreenShot20261227_124622681.png)
![Settings 4](assets/RobloxScreenShot20261227_124627920.png)
![Settings 5](assets/RobloxScreenShot20261227_124631276.png)

</details>

---

## 🚀 Installation & Usage

Copy this line and paste it into your executor (Solara, Delta, Xeno, etc.):

**loadstring(game:HttpGet("https://raw.githubusercontent.com/sega1games12-alt/MAX-Hub/refs/heads/main/hub.lua"))()**

*Make sure the game is fully loaded before executing.*

---

## ✨ Features
### 🌐 Community (v2.1)
- **Hub Servers** — see live servers where MAX Hub users enabled sharing, one-click **JOIN** via teleport
- **Share my server** — opt-in: let other hub users find and join your server
- **Hub Users ESP** — hub users in your server get a cyan outline + ⚡MAX tag
- **Let hub users see me** — opt-in broadcast; nobody is tracked without consent, entries expire after 3 min

### 💰 Auto Farm
*   **Smart Flight:** Physics bypass (noclip + velocity stabilization) — you won't fall through the map.
*   **Auto End Round:** When your bag is full, the hub will automatically kill everyone (if Murderer), shoot the Murderer (if Sheriff), or fling them (if Innocent).
*   **Auto Reset:** Automatically resets your character after a full bag.

### ⚔️ Combat
*   **Kill Aura** (Murderer)
*   **Auto Shot** (Sheriff)
*   **Auto Grab Gun**
*   **Fling Murderer / Sheriff** (high-velocity fling)

### 🎨 Visuals & UI
*   Player ESP, Role ESP, Gun Dropped ESP
*   Fullbright
*   Angel Wings Aura (Beam effect)
*   Liquid Glass Mode (transparency, pulsation, hover effects)
*   6 UI themes (Blue, Red, Green, Purple, Pink, Gold)

### 🏃 Movement
*   Fly, NoClip, Speed, Jump
*   Infinite Jumps
*   Anti-Fling (protection against being flung)

### 🛠️ Utility
*   **Values/Trade Calculator** (270+ skins)
*   Teleport to Lobby / Map / Gun
*   Server Hop
*   Show Ping/FPS + FPS Unlocker
*   **Low Power Mode** (for multi-window setups)

---
### 💾 Configuration & UX
- **Auto-save config** — all toggles, values and keybinds persist between sessions
- **Keybind system** — bind any feature to a key (lives in config)
- **Players tab** — live list with roles, distance, TP and spectate
- **Murderer Warning** — pulsing red vignette + optional sound when murderer is nearby
- **Custom background** — any asset ID for window and icon, auto-rollback on dead IDs
- **Draggable stats overlay** — Ping/FPS/Coins/Role/Session total
  
## 📝 Changelog
### v2.1 (Current)
- 🌐 **Hub Servers list** (Players tab): live servers of opted-in hub users + JOIN button
- ⚡ **Hub Users ESP**: cyan highlight + ⚡MAX tag for hub users in your server (both sides opt-in)
- 🔒 Privacy-first: sharing and visibility are explicit toggles, presence auto-expires
  
### v2.0
- 🗂️ **UI Architecture:** Split Main into Farm / Combat / Move / Players tabs
- ⚔️ **Combat rewrite:** Auto Shot and Kill Aura now use the same remote-firing logic as Auto End Round (shoots through walls, custom range)
- 🛩️ **Fly overhaul:** Rewritten on BodyVelocity/BodyGyro — no inertia, no rubber-banding, adjustable speed
- 🔮 **Liquid Glass v2:** Running sheen effect, glass panels, theme-aware stroke, fixed hover bug
- 💾 **Config system:** Auto-save/load to JSON, survives script restart
- ⌨️ **Keybinds:** Any feature on any key, stored in config
- 👥 **Players tab:** Live role detection, distance, TP to player, spectate camera
- ⚠️ **Murderer Warning:** Pulsing red vignette + optional sound when murderer within range (with hysteresis)
- 🖼️ **Custom background:** Any asset ID with auto-rollback on dead assets
- 🔔 **Notification queue:** Anti-spam, no overlapping
- ⌨️ **RightShift** to toggle window visibility

### v1.8.2
*   🛡️ **Architecture:** Implemented RUN.alive() system — prevents GUI duplication on re-execution.
*   🏃 **Auto Farm v9:** Complete removal of Tween in favor of direct position interpolation (virtPos). Character now flies smoothly without falling into the void.
*   🔄 **Auto End Round v2:** Reliable full-bag detection via CashBag and server remotes.
*   ⚡ **Server Hop:** Rewritten using Cloudflare API (faster and more stable).
*   🎨 **UI:** Added online counter and Support tab.

### v1.7.0
*   🥇 Added Gold Edition.
*   🎯 Added Ping/FPS counter.
*   🎯 Added floating hub icon (minimize/maximize).
*   👼 Added Angel Aura (Beam wings with color sync).

### v1.6.5
*   ✨ Added Liquid Glass Mode (glass + pulsation).
*   💱 Improved Trade Calculator.
*   🌫️ Added Fullbright.

---

## ⚠️ Disclaimer

> Using scripts violates Roblox Terms of Service and may result in account bans. Use at your own risk, preferably on an alt account. The author is not responsible for any bans or damage.

---

## 💬 Feedback

Found a bug? Open an **Issue** in this repository.
Discord: `maks_seks_bobma` (replies may take a while).

---
*Made with ❤️ by [sega1games12-alt](https://github.com/sega1games12-alt)*
