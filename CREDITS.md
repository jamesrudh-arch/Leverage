# Credits and Asset Licenses — LEVERAGE: CINDER CITY Vertical Slice

Every asset used in this vertical slice is documented below with its source,
license, and commercial-use status. All assets are free and commercial-use-clear.

## Project code

- **All GDScript and scene files**: MIT License, Copyright (c) 2026 D'YOUNGS GAMES.
  See `LICENSE` for the full MIT text.

## Voice-over (placeholder)

The first-call dialogue is spoken by TTS-generated placeholder voices.
These are NOT the approved recording and must be replaced before any public showing.

| File | Speaker | Text | Voice | Source | License |
|---|---|---|---|---|---|
| `assets/audio/vo/marcus_hey_you_alright.wav` | Marcus | "Hey. You all right?" | jam | z-ai TTS | Placeholder — replace with approved recording |
| `assets/audio/vo/brother_marcus_listen_following.wav` | Brother | "Marcus, listen to me. I think someone's following me." | xiaochen | z-ai TTS | Placeholder — replace with approved recording |
| `assets/audio/vo/marcus_where_are_you.wav` | Marcus | "Where are you?" | jam | z-ai TTS | Placeholder — replace with approved recording |
| `assets/audio/vo/brother_dont_know_lost_them.wav` | Brother | "I don't know. I thought I lost them, but they're here. Marcus, don't come looking for me." | xiaochen | z-ai TTS | Placeholder — replace with approved recording |
| `assets/audio/vo/marcus_what_tell_me_what.wav` | Marcus | "What? Tell me what you can see. I'll come get you." | jam | z-ai TTS | Placeholder — replace with approved recording |
| `assets/audio/vo/brother_wait_someone_door.wav` | Brother | "Wait. Someone's at the door. I have to go." | xiaochen | z-ai TTS | Placeholder — replace with approved recording |
| `assets/audio/vo/marcus_no_wait_stay.wav` | Marcus | "No, wait. Stay on the line. Hello?" | jam | z-ai TTS | Placeholder — replace with approved recording |

The approved dialogue text is LOCKED by brief Section 6 and is preserved verbatim.

## Sound effects (synthesized placeholders)

All SFX in this vertical slice are synthesized programmatically using Python's
wave module. They are functional placeholders for the vertical slice and will be
replaced with professional SFX from the Sonniss GDC 2026 bundle (royalty-free,
commercial use, no attribution required) in full production.

| File | Description | Source | License |
|---|---|---|---|
| `assets/audio/sfx/phone_ring.wav` | Phone ringing tone (440+480 Hz) | Synthesized | MIT (project code) |
| `assets/audio/sfx/phone_pickup.wav` | Phone pickup click | Synthesized | MIT (project code) |
| `assets/audio/sfx/phone_vibrate.wav` | Vibration buzz | Synthesized | MIT (project code) |
| `assets/audio/sfx/punch_swing.wav` | Punch whoosh | Synthesized | MIT (project code) |
| `assets/audio/sfx/punch_hit.wav` | Punch impact thud | Synthesized | MIT (project code) |
| `assets/audio/sfx/heavy_hit.wav` | Heavy attack impact | Synthesized | MIT (project code) |
| `assets/audio/sfx/kick_hit.wav` | Kick impact | Synthesized | MIT (project code) |
| `assets/audio/sfx/dodge.wav` | Dodge whoosh | Synthesized | MIT (project code) |
| `assets/audio/sfx/ui_accept.wav` | UI accept tone | Synthesized | MIT (project code) |
| `assets/audio/sfx/ui_back.wav` | UI back tone | Synthesized | MIT (project code) |
| `assets/audio/sfx/footstep_concrete.wav` | Footstep on concrete | Synthesized | MIT (project code) |
| `assets/audio/sfx/door_open.wav` | Door creak | Synthesized | MIT (project code) |

## Character model (placeholder)

- **Marcus**: CSG capsule placeholder (synthesized in-scene via Godot primitives).
  The owner's documented pick is the **Grab3D Casual Man** model (CC0, commercial
  use, no attribution required, downloadable as GLB from grab3d.com). The model
  could not be downloaded in this sandbox; the owner supplies the .glb file and
  it drops into `assets/models/` and replaces the `Visual` node's mesh in
  `scenes/warehouse.tscn` and `scenes/city_edge.tscn`.

## Environment (greybox)

- **Warehouse and city edge environments**: built from Godot CSG primitives
  (boxes, cylinders) and MeshInstance3D nodes. No external textures or models.
  MIT License (project code).

## Icon

- `assets/textures/icon_placeholder.png`: generated programmatically (PIL).
  MIT License (project code).

## Code references (studied, not copied)

Per Gate 3 verification, the following projects were studied as references.
No code or assets from these projects are included in this vertical slice.

- **solodeveloping/godot4-third-person-shooter**: MIT code by Selgesel (2021).
  The state-machine player/enemy pattern informed the architecture of
  `scripts/player/player.gd` and `scripts/combat/enemy.gd`. No code was copied.
- **godotengine/tps-demo**: MIT code, CC-BY 3.0 assets. Camera and animation
  patterns studied. Nothing included.
- **gdquest-demos/godot-4-3d-third-person-controller**: MIT code only
  (art assets are CC-BY-NC-SA 4.0 — FORBIDDEN for commercial use, NOT included).
  Code patterns studied. Nothing included.

## To be sourced (full production)

These assets are documented in the Gate 1 Section 14 shortlist and the Gate 3
Section 5 updated shortlist. They are NOT in this vertical slice and will be
added in full production.

- **Marcus character model**: Grab3D Casual Man (CC0) — pending owner supply.
- **Walk/run animations**: Grab3D included + Mixamo (Adobe free tier).
- **Combat reference animation**: CMU mocap (free for all uses) + Mixamo.
- **Drunken Fighting animation**: hand-keyed (no free source found).
- **Warehouse environment materials**: ambientCG (CC0) + Poly Haven (CC0).
- **Warehouse HDRIs**: Poly Haven (CC0).
- **City prop packs**: Kenney (CC0) + Quaternius (CC0).
- **Final SFX**: Sonniss GDC 2026 bundle (royalty-free commercial).
- **Music score**: original composition (commissioned after vertical-slice approval).
- **Real VO**: professional recording (commissioned after vertical-slice approval).
