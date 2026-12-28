<div align="center">
  <img src="native/assets/icon.svg" width="96" alt="doodleshooter-port icon" />
  <h1>doodleshooter-port</h1>
  <p>An unofficial native port of <a href="https://doodleshooter.vercel.app/">Doodle District</a> for Mobile and Desktop.</p>
</div>

The name combines **port** and **portable**. *Reproduce the original game first; create new maps afterward.*

The project provides **offline survival**, **offline free-for-all with bots**, **built-in LAN hosting**, and an **experimental online lobby mode**. **It is not yet a complete clone**: reference comparison, complete multiplayer validation, and device verification remain unfinished. See [docs/PARITY.md](docs/PARITY.md) for the full status.

All port UI and project documentation are in English. Original-game attribution appears in the game and in [CREDITS.md](CREDITS.md); the reference source's commit history attributes the original development to **Evan Milenko**. The historical upstream source snapshot is preserved unchanged for provenance and contains its own localized strings; it is *not* shipped in the native application.

## 📑 Contents

- [🗺️ Maps](#-maps) — original and port maps with stats
- [👾 Survival enemies](#-survival-enemies) — 18 enemy types and their attacks
- [💀 Survival bosses](#-survival-bosses) — original and port bosses by wave
- [🔫 Weapons](#-weapons) — loadout, damage, and ammo
- [🕹️ Controls](#-controls) — keyboard, controller, and touch
- [🎮 Offline play](#-offline-play) — Survival and bot matches
- [📡 Local network (LAN)](#-local-network-lan) — host and join on the same network
- [🌐 Experimental online play](#-experimental-online-play) — online lobbies (experimental)
- [🚀 Run](#-run) — run from source with Godot
- [✅ Verification](#-verification) — checks, tests, and replay recording
- [🤖 Android](#-android) — APK builds and signing
- [🍎 iOS](#-ios) — iOS export (deferred)
- [💻 Desktop (Windows, Linux, macOS)](#-desktop-windows-linux-macos) — desktop builds
- [🛠️ Tech stack](#-tech-stack) — engine, targets, and tools
- [📁 Reference and layout](#-reference-and-layout) — upstream snapshot, folders, and asset regeneration
- [🙌 Credits](#-credits) — original game and licenses

## 🗺️ Maps

**Doodle District**, **Doodle Jungle**, and **Doodle Mexico** come from the original game (*Jungle* comes from the deployed web version archived separately on November 19, 2026). The other seven are **port additions** and are *not* part of the original. All are shown in the port's coloured-pencil shading; the original hatching is available in **Settings**.

<table>
  <tr>
    <td width="32%"><img src="docs/screenshots/maps/district.jpg" alt="Doodle District" /></td>
    <td width="18%" valign="middle"><b>Doodle District</b><br /><sub><i>original</i><br />116 × 116<br />8 meshes<br />520 colliders<br />9 draw calls<br />1.98 ms/frame</sub></td>
    <td width="32%"><img src="docs/screenshots/maps/jungle.jpg" alt="Doodle Jungle" /></td>
    <td width="18%" valign="middle"><b>Doodle Jungle</b><br /><sub><i>original</i><br />208 × 208<br />970 meshes<br />667 colliders<br />945 draw calls<br />3.30 ms/frame</sub></td>
  </tr>
  <tr>
    <td width="32%"><img src="docs/screenshots/maps/mexico.jpg" alt="Doodle Mexico" /></td>
    <td width="18%" valign="middle"><b>Doodle Mexico</b><br /><sub><i>original</i><br />134 × 134<br />347 meshes<br />324 colliders<br />294 draw calls<br />2.89 ms/frame</sub></td>
    <td width="32%"><img src="docs/screenshots/maps/castle.jpg" alt="Doodle Castle" /></td>
    <td width="18%" valign="middle"><b>Doodle Castle</b><br /><sub><i>port addition</i><br />100 × 100<br />25 meshes<br />201 colliders<br />24 draw calls<br />1.64 ms/frame</sub></td>
  </tr>
  <tr>
    <td width="32%"><img src="docs/screenshots/maps/harbor.jpg" alt="Doodle Harbor" /></td>
    <td width="18%" valign="middle"><b>Doodle Harbor</b><br /><sub><i>port addition</i><br />104 × 104<br />24 meshes<br />174 colliders<br />25 draw calls<br />1.67 ms/frame</sub></td>
    <td width="32%"><img src="docs/screenshots/maps/pyramid.jpg" alt="Doodle Pyramid" /></td>
    <td width="18%" valign="middle"><b>Doodle Pyramid</b><br /><sub><i>port addition</i><br />108 × 108<br />18 meshes<br />230 colliders<br />19 draw calls<br />1.71 ms/frame</sub></td>
  </tr>
  <tr>
    <td width="32%"><img src="docs/screenshots/maps/station.jpg" alt="Doodle Station" /></td>
    <td width="18%" valign="middle"><b>Doodle Station</b><br /><sub><i>port addition</i><br />104 × 104<br />24 meshes<br />245 colliders<br />25 draw calls<br />1.87 ms/frame</sub></td>
    <td width="32%"><img src="docs/screenshots/maps/forest.jpg" alt="Doodle Forest" /></td>
    <td width="18%" valign="middle"><b>Doodle Forest</b><br /><sub><i>port addition</i><br />108 × 108<br />19 meshes<br />208 colliders<br />20 draw calls<br />1.91 ms/frame</sub></td>
  </tr>
  <tr>
    <td width="32%"><img src="docs/screenshots/maps/school.jpg" alt="Doodle School" /></td>
    <td width="18%" valign="middle"><b>Doodle School</b><br /><sub><i>port addition</i><br />104 × 104<br />28 meshes<br />193 colliders<br />27 draw calls<br />1.73 ms/frame</sub></td>
    <td width="32%"><img src="docs/screenshots/maps/military.jpg" alt="Doodle Base" /></td>
    <td width="18%" valign="middle"><b>Doodle Base</b><br /><sub><i>port addition</i><br />108 × 108<br />18 meshes<br />256 colliders<br />19 draw calls<br />1.90 ms/frame</sub></td>
  </tr>
</table>

<details>
<summary><sub>About the map stats</sub></summary>

Dimensions are the ground footprint in world units. Mesh counts refer to Godot mesh instances. One mesh can batch several props. Collider counts include grappling targets.

Performance figures are medians from 180 frames after a 60-frame warmup, using the scenic screenshot camera and static Survival map geometry. Measurements were taken at 1280 × 720 on an Apple M4 with macOS 26.5.1 and Godot 4.6.3 Compatibility, with VSync disabled. Run `make benchmark-maps` from a graphical desktop session to measure on your hardware.

</details>

Regenerate screenshots with `make screenshots` (*desktop renders, converted with macOS `sips`*).

## 👾 Survival enemies

Survival has seven original enemies and eleven port additions. HP and points are base values. Every enemy type is eligible from the first wave. A wave mixes ranged and close-range enemies with a rotating selection of specialists. The first wave has at most one specialist, and later waves can include more.

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/grunt.png" alt="Grunt" /><br /><b>Grunt</b> <i>(original)</i><br /><sub>100 HP · 100 pts<br />Short rifle bursts</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/rusher.png" alt="Rusher" /><br /><b>Rusher</b> <i>(original)</i><br /><sub>70 HP · 120 pts<br />Blade lunge</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/bomber.png" alt="Bomber" /><br /><b>Bomber</b> <i>(original)</i><br /><sub>26 HP · 150 pts<br />Lights fuse up close</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/sniper.png" alt="Sniper" /><br /><b>Sniper</b> <i>(original)</i><br /><sub>60 HP · 180 pts<br />Laser-tracked shots</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/flyer.png" alt="Flyer" /><br /><b>Flyer</b> <i>(original)</i><br /><sub>40 HP · 140 pts<br />Circles and dives</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/heavy.png" alt="Heavy" /><br /><b>Heavy</b> <i>(original)</i><br /><sub>320 HP · 260 pts<br />Shotgun blasts</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/shield.png" alt="Shield Bearer" /><br /><b>Shield Bearer</b> <i>(original)</i><br /><sub>150 HP · 200 pts<br />Blocks frontal shots, pistol</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/skater.png" alt="Skater" /><br /><b>Skater</b> <i>(port)</i><br /><sub>54 HP · 135 pts<br />Fast blade lunge</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/sentry.png" alt="Sentry" /><br /><b>Sentry</b> <i>(port)</i><br /><sub>86 HP · 155 pts<br />Holds its sight line and fires five-shot bursts</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/slinger.png" alt="Slinger" /><br /><b>Slinger</b> <i>(port)</i><br /><sub>76 HP · 175 pts<br />Lobs grenades and backs away up close</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/blotter.png" alt="Blotter" /><br /><b>Blotter</b> <i>(port)</i><br /><sub>108 HP · 190 pts<br />Telegraphs a fan of ink shots</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/moth.png" alt="Ink Moth" /><br /><b>Ink Moth</b> <i>(port)</i><br /><sub>48 HP · 205 pts<br />Circles overhead and fires ink</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/ram.png" alt="Ram" /><br /><b>Ram</b> <i>(port)</i><br /><sub>145 HP · 225 pts<br />Resists frontal fire while idle and charges a marked lane</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/medic.png" alt="Page Medic" /><br /><b>Page Medic</b> <i>(port)</i><br /><sub>78 HP · 240 pts<br />Heals nearby wounded enemies</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/splitter.png" alt="Splitter" /><br /><b>Splitter</b> <i>(port)</i><br /><sub>138 HP · 250 pts<br />Releases two weakened Rushers when defeated</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/scrap_spider.png" alt="Scrap Spider" /><br /><b>Scrap Spider</b> <i>(port)</i><br /><sub>22 HP · 115 pts<br />Tiny paper spider with a short pounce</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/pocket_picker.png" alt="Pocket Picker" /><br /><b>Pocket Picker</b> <i>(port)</i><br /><sub>66 HP · 240 pts<br />Steals reserve ammo and flees. Defeat it to recover the ammo.</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/enemies/chalk_puffer.png" alt="Chalk Puffer" /><br /><b>Chalk Puffer</b> <i>(port)</i><br /><sub>68 HP · 260 pts<br />Throws smoke when approached and runs for cover.</sub></td>
  </tr>
</table>

Regenerate the portraits with `make capture-enemies` from a graphical desktop session.

## 💀 Survival bosses

The Doodler, The Eraser, and The Inkblot come from the original game. The other six are **port additions** (*not* part of the original). HP and points are base values.

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-doodler.png" alt="The Doodler" /><br /><b>The Doodler</b> <i>(original)</i><br /><sub>2,600 HP · 2,500 pts<br />Throw and stomp</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-eraser.png" alt="The Eraser" /><br /><b>The Eraser</b> <i>(original)</i><br /><sub>3,400 HP · 3,200 pts<br />Charge and rub</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-inkblot.png" alt="The Inkblot" /><br /><b>The Inkblot</b> <i>(original)</i><br /><sub>3,000 HP · 3,600 pts<br />Hop, ink spray, summon</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-ruler.png" alt="The Ruler" /><br /><b>The Ruler</b> <i>(port)</i><br /><sub>3,300 HP · 3,800 pts<br />Sweeps a marked lane</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-compass.png" alt="The Compass" /><br /><b>The Compass</b> <i>(port)</i><br /><sub>3,500 HP · 4,100 pts<br />Expanding circle sweep</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-stapler.png" alt="The Stapler" /><br /><b>The Stapler</b> <i>(port)</i><br /><sub>3,800 HP · 4,400 pts<br />Staples and obstacles</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-highlighter.png" alt="The Highlighter" /><br /><b>The Highlighter</b> <i>(port)</i><br /><sub>3,700 HP · 4,700 pts<br />Slowing ink strip</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-paper-plane.png" alt="The Paper Plane" /><br /><b>The Paper Plane</b> <i>(port)</i><br /><sub>3,600 HP · 5,000 pts<br />Marked dive</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/bosses/the-binder.png" alt="The Binder" /><br /><b>The Binder</b> <i>(port)</i><br /><sub>4,400 HP · 5,400 pts<br />Front block, page fan</sub></td>
  </tr>
</table>

Boss waves and checkpoints occur every five waves. Each run draws the nine bosses in a random order and reshuffles after all nine have appeared. Resuming from a checkpoint starts a new draw. Early boss waves cap base health so any boss can be drawn first. Easy and Normal spawn one boss. Hard adds a second from wave 25. Insane spawns two from wave 20 and three from wave 40. Bosses in each group spawn together, and each has its own health bar. Difficulty adjusts boss health, and health scales further every 45 waves.

Regenerate the portraits with `make capture-bosses` from a graphical desktop session.

## 🔫 Weapons

<table>
  <tr>
    <td width="28%" align="center"><img src="docs/screenshots/weapons/weapon-wheel.png" alt="Weapon wheel" /><br /><sub>Weapon wheel <i>(port addition)</i></sub></td>
    <td valign="middle">

Switch with `1`–`7`, the mouse wheel, or the controller (see [Controls](#-controls)). The rifle, shotgun, sniper, katana, and grenade come from the original loadout. The revolver is defined in the original source but was not in its loadout. The SMG, bazooka, and smoke grenade are **port additions** (*not* part of the original).

Damage is the base per-hit value. Survival raises the sniper to 200 (600 on a headshot), the shotgun to 24 per pellet up close, and the bazooka to 210. Bot and network matches use their own balance. See [docs/PARITY.md](docs/PARITY.md) for details.

</td>
  </tr>
</table>

| Key | Weapon | Origin | Damage | Ammo | Notes |
| :---: | --- | --- | ---: | :---: | --- |
| `1` | **Rifle** | Original | 24 | 35 / 175 | Automatic; accurate when aiming |
| `2` | **Shotgun** | Original | 19 × 10 | 6 / 36 | Pump action, shell-by-shell reload |
| `3` | **Sniper** | Original | 150 | 5 / 25 | Bolt action with scope |
| `4` | **Katana** | Original | 75 | ∞ | Combos, block, parry, execution |
| `5` | **Revolver** | Original | 62 | 6 / 36 | Cylinder reload |
| `6` | **SMG** | Port | 15 | 30 / 210 | Fast automatic fire, iron sights |
| `7` | **Bazooka** | Port | 160 | 1 / 6 | Rocket with a 5 m blast |
| `G` | **Grenade** | Original | Radial | — | Hold to throw further |
| `H` | **Smoke grenade** | Port | — | — | Blocks enemy line of sight |


## 🕹️ Controls

<p align="center">
  <img src="docs/screenshots/touch-layout-editor.png" alt="Touch layout editor" width="720" /><br />
  <sub>Touch layout editor <i>(port addition)</i></sub>
</p>

### ⌨️ Mouse + keyboard & 🎮 Controller

| Action | Mouse + Keyboard | PlayStation / Xbox Controller |
| --- | --- | --- |
| Move | `W` `A` `S` `D` | Left Stick |
| Look | Mouse | Right Stick · Gyroscope *(DualShock / DualSense on macOS & iOS, or mobile IMU; uses Look / Aim / Gyro settings)* |
| Sprint | `Shift` *(hold)* | `L3` / `LS` *(toggle while moving forward)* |
| Fire / Slash | `LMB` | `R2` / `RT` |
| Aim / Block | `RMB` | `L2` / `LT` |
| Charged katana execution *(survival)* | `LMB` + `RMB` | `L2` + `R2` / `LT` + `RT` |
| Jump / Wall jump / Double jump | `Space` | `×` / `A` |
| Slide *(ground)* / Air dash *(air)* | `C` | `○` / `B` |
| Grapple *(tap swing, hold reel, press again to release)* | `Q` (`Space` to launch) | `L1` / `LB` (`×` / `A` to launch) |
| Quick katana slash | `F` | `R1` / `RB` |
| Reload | `R` | `□` / `X` |
| Switch weapons | `1`–`7` / Mouse Wheel Up & Down · `MMB` *(hold, 7-weapon radial wheel, port)* | `△` / `Y` *(next)* · `D-pad Up / Down` *(prev / next)* · `Touchpad swipe` *(7-weapon radial wheel, port)* |
| Grenade *(hold to throw further)* | `G` | `R3` / `RS` or `D-pad Left` |
| Smoke grenade *(port)* | `H` | `D-pad Right` |
| Scoreboard *(bot / network matches)* | `Tab` | `Touchpad click` or `Create` / `View` |
| Pause | `Esc` | `Options` / `Menu` |
| Menu navigate / Select / Back | Arrows · `Enter` · `Esc` | D-pad / Left Stick · `×` / `A` · `○` / `B` |

### 📱 Touch & gyroscope

Touch controls appear automatically on mobile — hiding seamlessly while a controller is used and reappearing as soon as you touch the screen (*menus use mouse emulation; gameplay uses dedicated multitouch input*):

- **Movement & sprint**: push the left joystick fully forward to sprint; drag up to the `RUN` marker to auto-run with your thumb lifted.
- **Camera**: drag anywhere outside the joystick to turn the camera — *including while holding fire*.
- **Right-thumb cluster**: fire, jump, `SLIDE` / `DASH` (*slides on the ground, dashes in the air*), aim (*tap to latch*), grapple, quick slash, and grenade. Arena modes also add a **scoreboard** button.
- **Weapons & reload**: empty magazines reload automatically; tap the active weapon chip to reload early, or tap another chip to switch weapons.
- **Custom layout**: open **Controls & settings → Customize touch layout** to drag, resize, and adjust opacity for every button (*saved locally on the device*).
- **Touch & aiming / Controller options**: configure look/aim sensitivity, inverted vertical look, **gyroscope aiming** (*off*, *while aiming*, or *always* — works for mobile sensors and DualShock / DualSense controllers even with touch controls hidden), **controller vibration** (*rumble*), **controller LED light bar** (*DualShock / DualSense reactive ink colours, port addition*), auto-fire on target, hold-to-aim, a second left-side fire button, a dedicated reload button, and a fixed joystick.

## 🎮 Offline play

> **Port additions** *(not in the original game)*: seven extra maps with animated preview cards, the **SMG** and **bazooka**, **smoke grenades** (`H`) that blur anyone inside the cloud, a **woozy low-health view** (*toggleable in Settings*), **Easy / Normal / Hard / Insane** and wave-size choices for survival, a **graphics detail** setting, a **coloured-pencil shading** style (**Settings → Shading** switches back to the original hatching), **accessibility & visual comfort options** (**Settings → Accessibility**: **Paper brightness** defaulting to `95%` and going down to dark chalkboard mode, **Edge shadow** vignette defaulting to `5%`, paper themes, colorblind-safe inks, screen-shake/damage-flash sliders, high-contrast crosshair, and bold 3D outlines), and an **FPS counter**. *The revolver comes from the original source.*

Choose **Play offline** from the main menu:

- 🛡️ **Survival**: fight growing enemy waves and bosses, with saved checkpoints.
- 🤖 **Free for all with bots**: choose `1–9` bots and **Easy**, **Normal**, or **Hard** difficulty. Bots fight you and each other. First to **20 kills** wins; otherwise the highest score wins after **10 minutes**. Respawns are automatic with 2 seconds of spawn protection, and pausing stops the match.

Both modes work without Internet access or a server. *The bot mode is a port feature, not a claim that the original game provides the same AI mode.*

## 📡 Local network (LAN)

1. Connect all devices to the same **Wi-Fi network** or **hotspot**.
2. On the host device, open **Local network · LAN → Host LAN game** (*the lobby displays available local IPv4 addresses*).
3. On guest devices, enter the host's IP in **Join LAN game**. Default port: `TCP 8912` (*explicit `address:port` is also accepted*).
4. The host selects the map and starts the match. Up to **10 players** can join, including late joiners, using the same **20-kill / 10-minute** rules as online matches.

- **Built-in server**: runs inside the hosting game — *no Internet, account, or Python installation required*. Keep the host in the game; closing the room disconnects guests.
- **Current notes**: guest Wi-Fi isolation or local firewalls can block connections. LAN rooms currently support human players only (*bots are offline-only*). LAN room discovery and host migration are not implemented.
- **Testing**: headless tests exercise two actual Godot game processes through arena loading, remote avatars, damage, scoring, and respawning; *physical-device LAN play still needs verification*.

## 🌐 Experimental online play

Run the native lobby server with **Python 3.11+**:

```sh
make server-deps
make server
```

- **Default bind**: `127.0.0.1:8911`. Set `DOODLE_BIND=0.0.0.0` to expose it to other devices on your network (*the built-in LAN menu does not need this server*).
- **Client URLs** (in **Play online**):
  - Same desktop: `ws://127.0.0.1:8911`
  - Android emulator: `ws://10.0.2.2:8911`
  - Phone on LAN: `ws://<server-lan-ip>:8911`
- **Features & status**: public/private lobbies, room codes, quick play, 10-player rooms, late joining, 20-kill / 10-minute matches, respawning, and host migration. Server protocol tests pass; *a full match between Godot clients has not been verified*. There is no hosted matchmaking service or web-lobby interoperability. The server caps reported damage but trusts client hit reports and movement.

### 🔗 How the original connects, and the planned native version

The original game has no game server of its own. It uses the public **PeerJS** signalling service (`0.peerjs.com`) only to introduce players, then connects them directly over **WebRTC** data channels where the host player's device is the authority. Lobby codes are PeerJS IDs, and quick play checks sixteen public slots (`PUB0`–`PUB15`).

The port plans the same approach: first a port-only mode with its own ID prefix, then a separate cross-play mode joining the original's web lobbies with only its maps and weapons. **Not implemented yet** — it requires bundling the official Godot WebRTC extension (`godotengine/webrtc-native`, MIT), which is waiting for approval.

> **Known limitation** *(shared with the original)*: connections use public **STUN** servers only (Google and Cloudflare) with no **TURN** relay. Players behind strict NAT (*some mobile carriers or corporate Wi-Fi*) may fail to connect; switching one player to another network usually helps.

## 🚀 Run

Install standard **Godot 4.6.3**. Open `native/project.godot` and press **Run**, or use the `Makefile` from the repository root:

```sh
make run
```

To display touch controls on desktop:

```sh
make touch
```

- **Offline** and **LAN** modes work out of the box with no extra server; **Online** mode requires the separate lobby server described below.
- Run `make help` for all targets. Override executables on the command line with `GODOT_BIN`, `PYTHON`, `ADB`, `NODE`, or `NPM`.

## ✅ Verification

```sh
make check
make test-server
```

- `make check` verifies reference hashes, imports the project, rejects engine/script errors, and runs headless gameplay, bot-match, menu-routing, native LAN protocol, and two-process LAN checks (*covering weapons, parries, grappling, multitouch, enemy hitboxes, boss projectiles, bot-vs-bot fire, melee, respawns, and kill limits*).
- Run `make server-deps` before `make test-server` to install WebSocket lobby test dependencies.
- Desktop and Android-emulator still frames of the menus, HUD, and touch layout have been captured and inspected. *Physical-device play, physical touch, and gameplay visual parity against the original remain unverified.* See [docs/VALIDATION.md](docs/VALIDATION.md).

To capture the four menu screens in a graphical desktop session:

```sh
make capture-menus
```

### Record a main-menu background take

Run `make record-replay` to open the desktop map picker. Choose a map, set the recording length from 10 to 120 seconds in five-second steps, and press `START` to begin the three-second countdown. The recording length starts at 30 seconds unless you set `REPLAY_SECONDS`. Each take is saved as a separate JSON file in `native/data/menu_replays/`.

The `Game speed` selector sets how fast game time advances during the take, from 1× to 5× (1×, 1.5×, 2×, 2.5×, 3×, 4×, 5×). A 20-second take at 4× records 20 seconds of game time in about five real seconds and plays back at normal speed. The countdown runs at normal speed. Direct recordings use 1×.

```sh
make record-replay MAP=jungle TAKE=jungle-bridge REPLAY_SECONDS=20
```

Set `MAP` to skip the picker and start on that map. It accepts the same map keys as the map previews. Omit `TAKE` to generate a name from the map and time. Direct recordings accept any whole-second duration from 3 to 120 seconds. Closing the recorder window before it saves discards the take. To change the take used at launch, set `DEFAULT_TAKE` in `native/scripts/replay.gd` to the new JSON filename. If the default take cannot be loaded, the menu tries the saved personal replay, then a random bundled take, then the District camera glide.

Screenshots are written to `builds/validation/` (*override with `DOODLE_CAPTURE_DIR`*).

## 🤖 Android

- **Application ID**: `com.doodleshooter.port`
- **ABIs**: `ARM64` and `x86_64` (`Android` preset in `native/export_presets.cfg`).
- **Status**: APK signature and bundled resources were verified on November 10, 2026; *physical-device play remains unverified*. Not published to Google Play.

**Prerequisites**: the **Godot 4.6.3** export templates, plus **Java 17**, the **Android SDK**, and a debug keystore set in Godot's **Editor Settings → Export → Android**.

| Command | Output |
|---|---|
| `make android` (or `make build`) | debug APK `builds/android/doodleshooter-port-v<version>-<versionCode>-debug.apk` |
| `make android-release` | release APK `builds/android/doodleshooter-port-v<version>-<versionCode>-release.apk`, signed with `keys/release.properties` |
| `make android-apklist` | Apklis APK with voluntary contributions, `...-release-apklist.apk`, signed with `keys/release.properties` |
| `make install-android` | installs the current debug APK on an `adb`-connected device |

For example, version `2.0.6` with Android version code `13` gives `doodleshooter-port-v2.0.6-13-debug.apk`. The debug APK uses the `Android` preset (`ARM64` and `x86_64`); the release APK uses the `Android Release (arm64)` preset (`ARM64` only), exported unsigned and signed afterwards. `bump_version.py` keeps both presets' versions in step. `AAB` exports require a Gradle build and are not set up.

Run one Godot export at a time, also across projects: parallel exports share Godot's temporary APK in its global cache and fail with "Could not unzip temporary unaligned APK" or produce a broken APK.

### Apklis build (`make android-apklist`)

`builds/android/doodleshooter-port-v<version>-<versionCode>-release-apklist.apk` is the release APK plus a **Support this port** menu entry for voluntary contributions, signed with `keys/release.properties` (same key as `make android-release`). Contributions unlock nothing, and the other builds contain neither the button nor the payment library.

- The `Android Apklis (arm64)` preset uses a Gradle build; `native/addons/apklis_support/` adds the plugin compiled from `android-plugin/` and the official Apklis license library.
- Contributions are one-day licenses in the `cu.doodleshooter.port` group at console.apklis.cu. Their UUIDs and prices live in `SUPPORT_TIERS` (`native/scripts/game.gd`); the group's **public** key is `android-plugin/src/main/assets/license_private_key.pub` (the library requires that misleading name).
- Version codes are even here and odd in the other Android APKs, so they never repeat (see below).
- The APK uses the same signing certificate as `make android-release`, so Android allows upgrading from a lower to a higher version code across both builds.

### Version and version code

The version comes from `config/version` in `native/project.godot` and the version code from `version/code` in `native/export_presets.cfg`. Each release has a base number `N`, used as is on iOS and desktop; Android uses `2N + 1` (odd) and the Apklis APK `2N` (even). `tools/bump_version.py` reads both (`--version`, `--code`, `--show`) and the `Makefile` names the APKs from them, so never edit the file names by hand:

```sh
make version      # version=X.Y.Z version_code=N android=2N+1 apklist=2N
make bump-patch   # or bump-minor / bump-major: new version, version code + 1
```

### Release signing

`make android-release` exports the unsigned `Android Release (arm64)` preset and then runs `tools/sign_apk.py`, which aligns it with `zipalign` (16 KB pages on build-tools 35+) and signs it with `apksigner` using `keys/release.properties` (git-ignored; copy `keys/release.properties.example`):

```properties
storeFile=release.jks
storePassword=...
keyAlias=key0
keyPassword=...
```

- `storeFile` is relative to `keys/`.
- The file follows Java Properties rules: a literal backslash is written `\\`; other characters (`= : # ! $`, quotes) go as they are, without quotes.
- The passwords reach `apksigner` through environment variables and are never printed.

Godot is not left to sign the release itself because it passes the keystore password through a shell: a password with shell characters (such as `$`, `!`, `|`, `\`, `"`, `` ` ``, `&`, `<`, `>`) makes its export fail with a shell syntax error or "Release Username and/or Password is invalid". The script needs Python 3 and the Android SDK build-tools (found through `ANDROID_HOME`, `ANDROID_SDK_ROOT` or `~/Library/Android/sdk`). Never commit keystores or passwords.

## 🍎 iOS

- **Bundle identifier**: `com.doodleshooter.port` (`iOS` preset).
- **Prerequisites**: Xcode signed in to your Apple ID and the Godot 4.6.3 export templates.

`make ipa` writes `builds/ios/doodleshooter-port-v<version>-<build>-release.ipa`, signed through Xcode:

1. Godot exports the iOS preset as an Xcode project (release template).
2. `xcodebuild` archives it in Release and exports the IPA with automatic signing.

- **Team:** `DEVELOPMENT_TEAM` in `keys/ios.properties` (git-ignored; copy `keys/ios.properties.example`), or `TEAM=<id>`. `tools/export_ipa.sh` writes it into the iOS preset only for the export, together with `application/export_project_only=true`, and always restores `native/export_presets.cfg` afterwards, so the team id never reaches git.
- **Version:** `application/short_version` and `application/version` in the `iOS` preset, kept in step with Android by `make bump-patch|minor|major`.
- **Export method:** `IPA_METHOD=debugging` (default with a free personal team), `release-testing` (Ad Hoc) or `app-store-connect` (default with a paid team). A free personal team only allows `debugging`: the IPA installs on your own registered devices and stops opening after 7 days. Ad Hoc, TestFlight and the App Store need the paid Apple Developer Program.

`make ios` still writes the plain Xcode project to `builds/ios/doodleshooter-port-v<version>.zip`.

## 💻 Desktop (Windows, Linux, macOS)

The shared project in `native/` runs on desktop with mouse + keyboard or controllers (`use_touch` defaults to off outside mobile), and includes a **Fullscreen** toggle in **Settings** (`video/fullscreen`). `native/project.godot` enables `import_s3tc_bptc` alongside `import_etc2_astc` for desktop VRAM texture compression.

`native/export_presets.cfg` defines three desktop presets (*requires Godot 4.6.3 export templates*):

- 🪟 **Windows Desktop** (`x86_64`, embedded PCK) → `builds/windows/doodleshooter-port-v<version>-<code>-release.exe` (`make windows`)
- 🐧 **Linux** (`x86_64`, embedded PCK) → `builds/linux/doodleshooter-port-v<version>.x86_64` (`make linux`)
- 🍏 **macOS** (`universal`, bundle ID `com.doodleshooter.port`, ad-hoc signed / `codesign=1`) → `builds/macos/doodleshooter-port-v<version>-<code>-release.dmg` (`make dmg`), or the plain `builds/macos/doodleshooter-port-v<version>.zip` (`make macos`)

`make bump-patch|minor|major` writes the version code as the macOS build number (`application/version`) and as the fourth number of the Windows `file_version`/`product_version` (`2.0.2.2`).

**First launch on another Mac (Gatekeeper).** The app is ad-hoc signed but not notarized, so macOS blocks a copy that was downloaded (web, AirDrop, chat apps) with "cannot verify the developer". To open it:

- **macOS 15 Sequoia or later:** try to open it once, then System Settings → Privacy & Security → **Open Anyway**. Right-click → Open no longer bypasses the check.
- **macOS 14 or earlier:** right-click the app → **Open**, then confirm.
- **Any version, from Terminal:** `xattr -dr com.apple.quarantine "/Applications/doodleshooter-port.app"`

The Mac that built it opens it directly. Only a Developer ID certificate plus Apple notarization (paid Apple Developer Program) removes the warning. The disk image has no Applications shortcut: drag the app to Applications, or run it from the image.

## 🛠️ Tech stack

- **Engine & language**: **Godot 4.6.3** (`GL Compatibility` renderer) & **GDScript**
- **Targets**: **Android** (`ARM64` / `x86_64`), **iOS** (*deferred*), **Windows**, **Linux**, and **macOS**
- **Online lobby server**: **Python 3.11+** (`websockets`)
- **Asset conversion & audio rendering**: **Node.js**, local **Three.js** reference generators, `ffmpeg`, and `Makefile` scripts

## 📁 Reference and layout

- `native/`: shared native project and gameplay code.
- `reference/upstream/`: unmodified web source snapshot.
- `reference/manifest.json`: source repository, revision, and original file hashes.
- `tools/extract-reference.mjs`: deterministic geometry, model, hitbox, and parameter conversion.
- `tools/extract-audio.mjs`: offline rendering of the original soundtrack and effects.
- `server/` and `tests/`: native lobby server and protocol tests.
- `docs/PARITY.md`: specific differences from the original game.

To regenerate native data without downloading dependencies:

```sh
make assets-reference
```

The converter executes the reference's procedural generators with its local Three.js dependency, reverses triangle winding for Godot, and preserves coordinates. Bot, LAN, and online matches load the converted arena variants, with extracted display names normalized to English.

To render the original audio again, install **Node.js**, `ffmpeg`, and the build-only dependencies:

```sh
make audio-deps
make assets-audio
```

*The renderer reuses existing music files; remove the relevant generated `.ogg` files before regenerating a changed composition. The reference snapshot remains unchanged.*

## 🙌 Credits

**Credits** on the main menu contains original-game attribution, source provenance, music/effect credits, engine/font credits, full bundled notices, the font license, and Godot's license, along with links to the original game and reference repository.