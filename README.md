# Girder Rush

A fast-paced stick-figure platformer written in GML (GameMaker 2023.1 or newer).
Run, jump, slide, climb and wall-jump past spikes, wrecking balls, crushers and
rolling barrels to reach the flag, and beat your best time on each level.

Open `StickManGame.yyp` in GameMaker and press Run. Everything is drawn in code,
so the project has no sprite or sound assets.

## Controls

| Key | Action |
| --- | --- |
| A / D or arrows | Run |
| Space (or W / Up) | Jump: hold for height, tap for a short hop |
| S / Down / Shift | Slide under low hazards |
| E or W / Up | Climb a ladder (Space leaps off) |
| Jump against a wall | Wall jump |
| R | Restart level |
| P / Esc | Pause |
| F11 | Fullscreen |

Landing on top of a rolling barrel bounces you off it.

## Project layout

- `objects/obj_player`: movement. All the feel numbers (acceleration, jump
  speed, gravity, coyote time, jump buffering) are at the top of `Create_0.gml`.
- `objects/obj_game`: level flow, hazards, camera, HUD.
- `scripts/scr_levels`: the levels, built from `lv_*` helper calls. Add a case
  to `level_load()` and bump `LEVEL_COUNT` to add one.
- `scripts/scr_stickman`: the procedural stick-figure poses.
- `scripts/scr_actors`: collision queries and effects.

## Browser version

`web/index.html` is a JavaScript port of the same game logic, levels and tuning
numbers, for playing in a browser (keyboard or on-screen touch buttons). It is a
hand port, not a GameMaker HTML5 export, so changes to the GML need mirroring there.
