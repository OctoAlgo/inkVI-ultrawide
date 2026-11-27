# Changelog

## v0.1 (first release, work in progress) - on inkVI v0.2.1, five patches

Base: inkVI v0.2.1 (victory-fork `4c6046614` + 38 patches). The changes below are against the unpublished
two-patch state on inkVI v0.1 (last section).

| patch | change |
|-------|--------|
| 0001 borderless window | With `VICTORY_ASPECT=auto` the window fills the whole monitor (before: the largest window of the title's 16:9 shape). The restart on a desktop of its own happens only under Wine (ntdll's `wine_get_version`); on Windows the borderless popup alone. |
| 0002 ultrawide aspect | Unchanged code; rebased onto inkVI's `hooks.rs` of v0.2.1 (its `write` helper, patch 0038). |
| 0003 output size (new) | `VICTORY_OUTPUT=WxH`: the title's own output size, any size up to 3840x2160's pixel count (5120x1440 = native 32:9), and `VICTORY_RENDER_SCALE`. Ported from avatarmanz's `resolution.rs` (VIctory-7900XTX `4d7185edf`, GPL-3.0). |
| 0004 render pools (new) | `VICTORY_GFX_POOL_MB`, `VICTORY_RT_PAGES_MB`: the title's GPU pool and render-target pages raised so render scales above 2/3 run at 5120x1440 (use 0.8: a rendered width above 4096 comes out dark on the right, see the README); a log line naming the pool when the title runs out of memory. |
| 0005 cutscene bars (new) | `VICTORY_CUTSCENE_BARS=0` (no cinematic bars) and `=letterbox` (top and bottom only, untested). |

Checked: `git am` of inkVI's 38 + these 5 on a clean victory-fork `4c6046614`; release + diagnostics build (Windows
target, cross-built from Linux, offline); `cargo check --tests -p victory-loader` (Windows target); the native aspect
and resolution tests (13 passed, with the title's exe for the pattern check); `build.sh` into an empty directory.
In game (octo, RTX 5090, Proton, Series X, 5120x1440, on inkVI v0.2 with 0001-0003): prison cell about 6 fps (4.6-9 over 90 s), boat on
open water 8.9 fps, cutscenes 6.8-15 fps, default render scale. 0004 and 0005: headless runs with full-size captures
(a cutscene without bars at render scale 0.8). Not run on Windows.

README: the HUD is not a centred 16:9 block (it was said to be); status, render scale, cutscene bars, Windows,
roadmap and credits added. Launch: `VICTORY_OUTPUT` in the preset, commented screenshot and cutscene lines,
`launch/windows.md`. Issue form: the new switches and log lines.

## Before the first release (unpublished) - on inkVI v0.1, two patches

Base: inkVI v0.1 (victory-fork `ceb9e1f7a` + 39 patches).

- 0001 `VICTORY_BORDERLESS=1`: a borderless window at the monitor's size, started outside the prefix's Wine virtual
  desktop; `VICTORY_TITLE_FPS=0`.
- 0002 `VICTORY_ASPECT=auto` (Hor+ camera) and `VICTORY_FOV_SNAP=0`.

Built and unit-tested; not checked in a game run at the time.
