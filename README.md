# LEVERAGE: CINDER CITY — Vertical Slice (Gate 4)

**Studio:** D'YOUNGS GAMES
**Engine:** Godot 4.4.1 stable
**Renderer:** Mobile (Metal on iOS)
**Target:** iPhone via Xogot Lite (free)
**Asset policy:** Free / CC0 only
**Compiled:** 2026-11-28

## What this is

This is the Gate 4 vertical slice for LEVERAGE: CINDER CITY. It demonstrates the intended art, action, controls, sound and technical direction per the production brief's Gate 4 definition:

> Studio identity -> title -> cinematic -> automatic voiced call -> player control with no starting armory -> warehouse gameplay -> connected city traversal -> escalating encounter -> checkpoint/save.

It is **a quality and feasibility milestone, not the complete game.** Unfinished scope is labelled honestly in the Gate 4 Status Report.

## How to run

1. Open the project in **Godot 4.4.1 stable** (exact version — not 4.5 or 4.7).
2. The main scene is `scenes/studio_identity.tscn` (configured in `project.godot`).
3. Press F5 or Play to start the opening sequence.
4. On desktop: WASD/arrow keys to move, mouse to look, J=X(punch), Y=Y(heavy), A=A(kick), B=B(dodge/interact), T=phone, M=map, ESC=pause.
5. On iPhone via Xogot Lite: install Xogot Lite from the App Store (free), open the project, run. Touch controls appear automatically.

## Project structure

```
LEVERAGE_Vertical_Slice/
├── project.godot              # Godot 4.4, Mobile renderer, autoloads, X/Y/A/B input map
├── README.md                  # this file
├── LICENSE                    # project MIT license
├── CREDITS.md                 # asset manifest with licenses
├── scenes/
│   ├── studio_identity.tscn   # D'YOUNGS GAMES studio identity
│   ├── title_screen.tscn      # LEVERAGE: CINDER CITY title
│   ├── warehouse.tscn         # playable warehouse (Stage 1.1)
│   ├── city_edge.tscn         # Cinder Yards exterior (Stage 1.2)
│   └── ui/                    # (settings menu, phone screen — stubs)
├── scripts/
│   ├── autoload/              # GameManager, SaveSystem, Settings, AudioManager
│   ├── player/player.gd       # state-machine player, 5 disciplines, X/Y/A/B
│   ├── camera/player_camera.gd # follow camera, collision, soft aim assist
│   ├── ui/                    # touch joystick, look zone, action buttons, captions, HUD
│   ├── cinematic/             # studio identity, title, warehouse, city_edge, cinematic_director, phone_call_director
│   ├── combat/enemy.gd        # Yard Hand enemy (Brawler type)
│   └── environment/interactable_phone.gd
├── assets/
│   ├── audio/vo/              # 7 TTS placeholder VO files (Marcus + Brother)
│   ├── audio/sfx/             # 12 synthesized placeholder SFX
│   ├── environment/warehouse_env.tres  # WorldEnvironment (fog/glow off for performance)
│   └── textures/icon_placeholder.png
```

## What's built (real, runnable)

- **Opening flow** (LOCKED by brief Section 5): studio identity -> title -> 8-shot cinematic -> automatic phone call -> player control. The phone call rings and is picked up **automatically — no tap required**.
- **Approved first-call dialogue**: verbatim from brief Section 6, with TTS placeholder VO in two distinct voices (Marcus = `jam` voice, Brother = `xiaochen` voice). Captions on by default.
- **Player controller**: state machine (idle/walk/run/punch/heavy/kick/dodge/interact/hit_react), five combat disciplines (Brawler active, four declared), camera-relative movement, X/Y/A/B mapping per brief Section 13.
- **Touch controls**: floating joystick (left) + floating look zone (right) + four fixed action buttons (Y/A/B/X diamond, bottom-right). Safe-area aware. Left-handed layout option.
- **Camera rig**: follow camera with collision ray, soft aim assist toward nearest enemy, directed-camera mode for cinematics.
- **Warehouse scene**: greybox warehouse (floor, walls, workbench, phone, loading bay, racking). Two Yard Hand enemies (Brawler type) that activate after the call.
- **City edge scene**: Cinder Yards exterior with refinery flare stack landmark (the first landmark navigation cue per GDD Section 7.3).
- **Save system**: atomic writes (temp file + rename), schema versioning, separate decisions.log, iOS interruption handler (NOTIFICATION_WM_CLOSE_REQUEST).
- **Settings**: accessibility (subtitle size/background, speaker labels, important sound captions, camera sensitivity/inversion, reduced camera shake, hold/toggle alternatives, difficulty, colorblind mode), audio (master/music/sfx/vo), left-handed layout. All persisted.
- **Audio buses**: master/music/sfx/vo with per-bus volume control.
- **Enemy AI**: detection area, bounded pursuit (RE4 Remake pattern), attack telegraph, hit react, defeat. HP constant (30) — difficulty is NOT HP.

## What's stub / placeholder (labelled honestly)

- **Marcus character model**: CSG capsule placeholder. The Grab3D Casual Man model (CC0) could not be downloaded in this sandbox (grab3d.com requires browser interaction). The owner supplies the model file; drop it into `assets/models/` and replace the `Visual` node's mesh in `scenes/warehouse.tscn` and `scenes/city_edge.tscn`.
- **Animations**: walk/run/punch/heavy/kick/dodge animations are stubs. The AnimationPlayer node exists but has no clips. Combat animations are hand-keyed in full production (GDD Section 14.4).
- **Phone pickup animation**: the `InteractablePhone.pick_up_by()` method exists and parents the phone to the player's hand attachment, but the hand-keyed finger contact animation is not yet authored.
- **Music**: no music score. Temp tracks are silent. Original score is commissioned after vertical-slice approval (GDD Section 19.2).
- **Settings menu UI**: the settings data model is complete and persisted, but the settings menu scene is a stub. Settings can only be changed by editing the save file or programmatically.
- **Phone screen / map screen**: the phone button and map button exist in the HUD but open nothing. The phone screen scene is a stub.
- **Drunken Fighting discipline**: declared in the enum but no animations or move logic. Hand-keyed in full production (no free CC0 source found in Gate 3).
- **Weapon Fighting**: the metal pipe weapon from GDD Stage 1.1 is not yet a pickup. The discipline is declared but has no animations.
- **Taptic Engine vibration on iOS**: the `AudioManager.vibrate()` method is a no-op on iOS until a native plugin is added (documented in the Gate 4 report). Works on Android via `Input.vibrate_handheld()`.

## What requires iPhone + Xogot Lite (Gate 3 remaining + Gate 6)

- **Export through Xogot Lite** to iPhone and verify the scene launches, renders, accepts touch input, and exits cleanly.
- **Touch control verification** on a real touch screen (the floating joystick uses `emulate_touch_from_mouse` on desktop).
- **Performance and thermal profiling** on the minimum target device (iPhone XS/XR) and ideal target (iPhone 14+).
- **Save and interruption verification**: background the app, force-close, take an incoming phone call during play.
- **Safe-area verification** on notch and Dynamic Island devices.
- **Accessibility verification**: every setting on a real phone screen at phone reading distance.

## Evidence labels

Per the brief Section 29:
- **DOCUMENTED**: a source claims it.
- **INSPECTED**: files, settings, licenses or assets were reviewed directly.
- **EXECUTED**: the relevant behavior actually ran (the project imports and runs headless in Godot 4.4.1).
- **VISUALLY REVIEWED**: rendered behavior inspected in motion — NOT YET (headless only in this sandbox).
- **DEVICE VERIFIED**: ran on iPhone via Xogot Lite — NOT YET (requires iPhone hardware).

## License

Project code: MIT (see `LICENSE`).
Assets: see `CREDITS.md` for per-asset licenses. All are CC0, CC-BY, MIT, or SIL OFL — commercial-use-clear.
TTS placeholder VO: generated in-session, not the approved recording. Replace before any public showing.

## Next steps

1. Owner supplies the Grab3D Casual Man model (CC0) -> replace placeholder character.
2. Owner authorizes Xogot Lite install on iPhone -> run Gate 3 device verification.
3. Owner resolves open decisions in GDD Section 21 (especially #3 brother's name, #4 iPhone targets, #6 score commissioning).
4. Author hand-keyed phone pickup animation and combat animation set.
5. Source final SFX from Sonniss GDC 2026 bundle (replacing synthesized placeholders).
6. Commission original score after vertical-slice approval.
