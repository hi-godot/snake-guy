# Snake Guy

A tiny Godot 4.6 toy: a slithery top-down snake you drive around the screen. The whole snake — head, eyes, tapered body, grassy backdrop — is drawn from code in a single script. No sprites, no assets.

## Controls

| Action | Keys |
| --- | --- |
| Up    | `W` / `↑` |
| Down  | `S` / `↓` |
| Left  | `A` / `←` |
| Right | `D` / `→` |

The head smoothly rotates toward the input direction; body segments ease into place behind it for a slithering trail. The snake is soft-clamped to the viewport.

## Running it

1. Open Godot 4.6 (or newer).
2. Import this folder as a project.
3. Press <kbd>F5</kbd> (or the ▶ button). The main scene is `scenes/snake.tscn`.

## Files

- [`scenes/snake.tscn`](scenes/snake.tscn) — the scene (one `Node2D` with the script attached).
- [`scripts/snake.gd`](scripts/snake.gd) — all the behavior: builds the snake in `_ready`, drives it in `_physics_process`.
- [`project.godot`](project.godot) — project config + the four `snake_*` input actions.

## Tuning

Exported vars on the root `Snake` node in the scene let you tweak it live:

- `segment_count` — how long the body is.
- `head_radius`, `segment_radius`, `segment_spacing` — size and tightness.
- `move_speed` — head travel speed (pixels/sec).
- `turn_speed` — how quickly the head rotates toward the input direction (radians/sec).
- `follow_smoothing` — higher is a stiffer chain, lower is loose and wiggly.
