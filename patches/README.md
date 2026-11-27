# The series

Applied in this order by `../build.sh`, after inkVI's own series (pinned in `../BASE`). Each patch carries
`Kit-Source:` and `Kit-Licence:` trailers.

| # | patch | subject | switches (all off unless set) | source | licence |
|---|-------|---------|-------------------------------|--------|---------|
| 0001 | `0001-own-borderless-window.patch` | VICTORY_BORDERLESS=1: a borderless window at the monitor's size (filling it with VICTORY_ASPECT=auto), outside the prefix's Wine virtual desktop (the restart on a desktop of its own only under Wine) | `VICTORY_BORDERLESS=1`, `VICTORY_TITLE_FPS=0` | own | GPL-3.0 |
| 0002 | `0002-own-ultrawide-aspect.patch` | VICTORY_ASPECT=auto: the camera takes the screen's aspect (Hor+ on 32:9 / 21:9); VICTORY_FOV_SNAP=0 | `VICTORY_ASPECT=auto`, `VICTORY_FOV_SNAP=0` | own | GPL-3.0 |
| 0003 | `0003-avatarmanz-output-size.patch` | VICTORY_OUTPUT=WxH: the title's own output size for any size up to 4K's pixels (5120x1440 native 32:9); VICTORY_RENDER_SCALE | `VICTORY_OUTPUT=WxH`, `VICTORY_OUTPUT_MODE_ROW=0`, `VICTORY_RENDER_SCALE`; carried from the source: `VICTORY_FFX_SCALE`, `VICTORY_UPSCALER` | avatarmanz/VIctory-7900XTX `4d7185edf` (`resolution.rs`), ported by Octo | GPL-3.0 |
| 0004 | `0004-own-render-pools.patch` | VICTORY_GFX_POOL_MB / VICTORY_RT_PAGES_MB: room for VICTORY_RENDER_SCALE=1.0 at 32:9; the title's out-of-memory stop reported | `VICTORY_GFX_POOL_MB`, `VICTORY_GFX_POOL_LOG`, `VICTORY_RT_PAGES_MB` (the out-of-memory report is always on; it only reads) | own | GPL-3.0 |
| 0005 | `0005-own-cutscene-bars.patch` | VICTORY_CUTSCENE_BARS=0 shows cutscenes without the title's cinematic bars | `VICTORY_CUTSCENE_BARS=0\|letterbox`; diagnostics builds: `VICTORY_BARS_PROBE` | own | GPL-3.0 |

Made against inkVI v0.2.1 (victory-fork `4c6046614` + inkVI's 38 patches); `git am` of both series applies cleanly
and the result builds (release + diagnostics). Files touched:

- 0001: `apps/victory/src/main.rs`, `crates/victory-gpu/src/host.rs`, `crates/victory-hle/Cargo.toml` (windows-sys
  features), `crates/victory-hle/src/modules/lifecycle.rs`. It uses `xmem::on_wine` of the base.
- 0002: `crates/victory-loader/src/{aspect.rs (new), hooks.rs, lib.rs, windows.rs}` and a doc comment in
  `crates/victory-gpu/src/dxgi.rs`; it needs inkVI's `hooks.rs` (inkVI patch 0003, the watchdog hook, and the
  `write` helper of inkVI patch 0038).
- 0003: `crates/victory-loader/src/{resolution.rs (new), lib.rs, windows.rs}`.
- 0004: `crates/victory-loader/src/resolution.rs`.
- 0005: `crates/victory-loader/src/{aspect.rs, hooks.rs, windows.rs}`.

0002 and 0005 find their sites by byte pattern (gated on the title's build hash); 0003 and 0004 change fixed places of
the 1.0.2.1 image, each compared byte for byte first (as avatarmanz's `resolution.rs` does). 0001's filling of the
whole monitor makes sense only with 0002's `VICTORY_ASPECT=auto`; 0004 matters only with 0003's
`VICTORY_RENDER_SCALE` above 2/3.
