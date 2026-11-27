# inkVI-ultrawide

32:9 (and 21:9) for the title, on top of [inkVI](https://github.com/OctoAlgo/inkVI): the title renders a picture of
the monitor's own size and shape, the camera keeps its vertical field of view and sees more at the sides (Hor+), and
the window is borderless at the monitor's size. Optional: the full render size for screenshots, and cutscenes without
the title's cinematic bars. Source only: a pinned inkVI version, five patches, a build script and launch lines.
GPL-3.0, like inkVI and victory-fork.

**Work in progress.** This is an early release: the picture, the camera and cutscenes are right at 32:9 on one machine;
the loading screen and intro are not yet, and nothing here has been run on Windows or at 21:9. Reports are welcome.
Everything here is made and checked on the **Series X profile**; the Series S profile is untested with these patches.

Status: **runs in game.** Checked by octo on 2026-11-27 on an RTX 5090, Linux (Proton), Series X profile, 5120x1440:
prison cell about 6 fps (4.6-9 over 90 s), open water in the boat 8.9 fps, cutscenes 6.8-15 fps (default render scale; single
hand-played runs on inkVI v0.2 with patches 0001-0003). 0004 and 0005 were checked in headless runs with full-size
captures: a cutscene without bars at 5120x1440, render scale 0.8. The inkVI v0.2.1 base is checked by build and tests only.

**Windows users welcome.** The ultrawide fix isn't tied to Linux: `victory.exe` is a Windows program on both systems.
Please try it and open an issue with your GPU, monitor size, a screenshot and the `resolution:` lines from the log.
We read every report and fix what we can. Nothing here has been run on Windows yet; the own-desktop restart of
`VICTORY_BORDERLESS` only happens under Wine.

## What's in it

- `BASE`: the pinned inkVI version (v0.2.1, which pins victory-fork `4c6046614`).
- `patches/`: the series, applied after inkVI's (`patches/README.md`; each patch has `Kit-Source:` / `Kit-Licence:` trailers).
  - `0001-own-borderless-window.patch`: `VICTORY_BORDERLESS=1`, a borderless window filling the primary monitor;
    under Wine it is started outside the prefix's virtual desktop. `VICTORY_TITLE_FPS=0` keeps the fps out of the
    window text.
  - `0002-own-ultrawide-aspect.patch`: `VICTORY_ASPECT=auto` and `VICTORY_FOV_SNAP=0` (the camera).
  - `0003-avatarmanz-output-size.patch`: `VICTORY_OUTPUT=WxH` and `VICTORY_RENDER_SCALE` (the title's own output size
    and render scale), ported from avatarmanz's `resolution.rs`.
  - `0004-own-render-pools.patch`: `VICTORY_GFX_POOL_MB` and `VICTORY_RT_PAGES_MB` (room for render scale 1.0), and
    a log line when the title runs out of memory.
  - `0005-own-cutscene-bars.patch`: `VICTORY_CUTSCENE_BARS=0|letterbox`.
- `build.sh`: fetch inkVI and its base, check every input's sha256, apply both series, build release + diagnostics.
- `launch/linux-preset.sh`: the launch lines; `launch/windows.md`: the same as `set` / PowerShell lines.
- `CHANGELOG.md`.

Every switch is off unless set. Only the out-of-memory report of patch 0004 is always there; it only reads.

## How to build

The same needs as inkVI (git, the base's Rust toolchain; for a Linux cross build clang-cl, lld-link, llvm-lib and an
MSVC SDK, e.g. from xwin):

    XWIN=/path/to/xwin-sdk sh build.sh /path/to/empty-dir          # add --no-diag for release only

Output: `<dir>/src/target/x86_64-pc-windows-msvc/{release,diag}/victory.exe`. Offline: `INKVI_KIT=<inkVI checkout at
the pinned commit>` and `FORK_URL=<victory-fork clone>`.

## How to launch

inkVI's `launch/README.md` as it is, then, after its `speed.env`:

    . /path/to/inkVI-ultrawide/launch/linux-preset.sh

which sets `VICTORY_DISPLAY_MODE=5120x1440` (use your monitor's size; `VICTORY_DISPLAY_MODE_WIDE=3440x1440` for
example), `VICTORY_OUTPUT` to the same size, `VICTORY_ASPECT=auto` and `VICTORY_BORDERLESS=1`. On 21:9 also
`VICTORY_FOV_SNAP=0`. The screenshot preset and the cutscene switches are commented lines in the same file. On Windows:
`launch/windows.md`.

Below 15 fps the title runs in slow motion (it counts at most 1/15 s per frame). inkVI v0.2.1's `VICTORY_DT_MAX=0.2`
(its patch 0038, off unless set) brings game time back to real speed down to 5 fps; the frame rates in the status
above were taken with it on. It is untested under driving and combat.

## How it works

1. **Output size (patch 0003).** The title has its own list of display modes (1280x720, 1664x936, 1920x1080,
   2560x1440, 3840x2160) and takes its size from its saved settings; it ignores the modes the system reports, which
   is why victory-fork's `VICTORY_DISPLAY_MODE` alone changes nothing (the preset still sets it to the same size).
   `VICTORY_OUTPUT=WxH` changes three places:
   - the settings site: where the title hands its saved size to the screen size, it now writes the size asked for
     into its live settings and then takes its own path (the screen size set, and its handler called when the height
     changed), so everything that reads the settings afterwards sees the same size;
   - the mode-table row: a size that is not in the title's list (5120x1440) takes the place of its 2560x1440 row, so
     the title's mode matching finds it and the back buffers take it (`VICTORY_OUTPUT_MODE_ROW=0` leaves the row);
   - the back-buffer pool check: the back buffers' pool is sized for 3840x2160 and the title stops (an `int3`) unless
     it is used up but for 2 MB; for any other size that check is jumped over (the pool stays as large).

   Any size from 640x360 up to 3840x2160's pixel count (8.3 Mpx) is taken: 5120x1440 (7.4 Mpx), 3440x1440 and
   3840x1080 fit; 7680x2160 does not (use 5120x1440 there; the window stretches it).
2. **Camera (patch 0002).** The title does not take its camera's aspect from the screen: its aspect function asks
   "is the screen wider than 1.5?" and returns a constant, 16:9 or 4:3. Every projection multiplies its vertical
   field of view by that, so on a 32:9 screen the picture is a 16:9 one stretched to twice its width.
   `VICTORY_ASPECT=auto` changes one byte, the jump that picks the 16:9 constant, so a wide screen gets the screen's
   own width / height (which the title's test has just computed). Narrow screens, and a screen size not set yet,
   still get 4:3, as before. The vertical field of view stays; the sides widen.
3. **Field-of-view snap (patch 0002, optional).** For a screen that is not 16:9 the camera divides its field of view
   by the nearest shape of the title's own list (16:9, 16:10, 4:3, 21:9, 17:9, 5:4, 3:2, 5:3), matching multiples
   too. 32:9 is two 16:9 screens, so the factor is 1 and nothing is needed. 21:9 would lose height instead of gaining
   width: `VICTORY_FOV_SNAP=0` skips that step (a 2-byte change of a jump).
4. **Window (patch 0001).** `VICTORY_BORDERLESS=1`: the title's main window becomes a borderless popup at the
   primary monitor's size, which window managers take as fullscreen. With `VICTORY_ASPECT=auto` it fills the whole
   monitor; without it, a monitor of another shape than the window the title asked for gets the largest window of the
   title's shape, centred. Under Wine (told by ntdll's `wine_get_version`) victory first starts itself again on a
   desktop of its own, outside the prefix's virtual desktop, which would frame the window and box it in; on Windows
   that restart is skipped.
5. **HUD.** Nothing to change, and nothing changed: the title scales its UI to the screen. Seen in game at 32:9: the
   minimap sits at the far left edge, the objective text is centred and tutorial prompts are at the left. (An earlier
   version of this README said the HUD stays a centred 16:9 block; that was wrong.)

The two optional parts, render scale and cutscene bars, have their own sections below.

### Finding the sites

Two ways, both checked before anything is written; only the title's executable is changed, not its DLLs.

**Byte patterns, not addresses (patches 0002 and 0005).** These locate each site at load time by a short pattern of
instruction encodings (`??` = any byte: the addresses inside instructions) plus what they load or store:

| switch | pattern (in .text) | anchor | change |
|--------|--------------------|--------|--------|
| `VICTORY_ASPECT=auto` | `e8 ?? ?? ?? ?? 84 c0 75 0a c5 fa 10 05 ?? ?? ?? ?? eb 08 c5 fa 10 05` (call; test al; jne; two `vmovss xmm0`) | the call goes to a function of the shape `vcvtsi2ss; vcvtsi2ss; vdivss; vucomiss [1.5]; seta al; ret`, and the two loads read 4/3 and 16/9 | `75 0a` -> `75 12` (jne over the 16:9 load) |
| `VICTORY_FOV_SNAP=0` | `84 c0 75 15 c5 f8 28 c6 e8 ?? ?? ?? ?? c5 c2 59 0d ?? ?? ?? ??` | the `vmulss` reads 16/9 | `75 15` -> `eb 15` (always jump) |
| `VICTORY_CUTSCENE_BARS` | `c5 f8 c2 c2 05 c5 fb 10 15 ?? ?? ?? ?? c5 f0 59 cb c5 f8 54 c1 c5 e8 59 c0 c5 f8 13 05 ?? ?? ?? ?? c6 05 ?? ?? ?? ?? ff` (vcmpnltps; vmovsd; vmulps; vandps; vmulps; vmovlps [sizes]; mov byte [alpha], 0xff) | the sizes stored lie 0xc after the amounts loaded, the alpha byte just before the sizes | `=0`: `c5 e8 59 c0` -> `c5 f8 57 c0` (vmulps -> vxorps); `=letterbox`: `c5 f8 13 05` -> `c5 fa 11 05` (vmovlps -> vmovss) |

The instruction shape of the first pattern alone occurs 88 times in the title; with the anchor it is exactly one.
Each change is made only when the title's build hash is a known one (BLAKE3 prefix `b99f876b74d4a77f`, Series X
1.0.2.1), the pattern finds exactly one site, and that site is where that build has it; the bytes there must be the
expected ones. Otherwise nothing is changed and the log says why. Every change made is logged (`hook applied`, with
its address and bytes). A new title build needs only its hash and the places the patterns find added to `BUILDS` in
`aspect.rs`, after checking them.

**Fixed places, compared byte for byte (patches 0003 and 0004).** `resolution.rs` works as avatarmanz's original
does: each place is an offset in the 1.0.2.1 image, and its bytes are compared with the ones the file expects before
anything is written. If they differ (another build), that place is left alone and the log says so. Each place gives a
line, `resolution: <what> (<value>) at title+<offset>: Done` (or `Differs`, or `Failed(...)`). The places:

| switch | places (image offsets) | what |
|--------|------------------------|------|
| `VICTORY_OUTPUT` | `+0x224352b` (61 bytes), `+0x615c0f0` (16), `+0x247af25` (9) | the settings site, the 2560x1440 mode row, the back-buffer pool check |
| `VICTORY_RENDER_SCALE` | `+0x28f1e78` (10) | `mov dword [rcx+90h], 2/3`: the title's own upscaler's scale |
| `VICTORY_GFX_POOL_MB` | `+0x6186250` (160) | the title's table of memory pool sizes, both console rows |
| `VICTORY_RT_PAGES_MB` | `+0x1d488a0` (45), four 7-byte `lea` | the render-target page count; above 1 GiB, the page array's four users |
| (out-of-memory report) | `+0x221964d` (4, read only) | the title's allocation-failed stop |

Tests: `cargo test -p victory-loader --lib aspect resolution` (natively; on this base the crate's `mod crash` needs a
temporary `#[cfg(windows)]` for that, which is not part of the patches) and `cargo check --tests -p victory-loader`
for the Windows target. With `VICTORY_TEST_TITLE=<path to the title's exe>` the aspect tests also check that each
pattern finds exactly one site in the real title (the file is only read).

## Render scale

The title renders at 2/3 of its output size and upscales (its own upscaler, Series X profile): at 5120x1440 it
renders 3413x960. That is the default here too. `VICTORY_RENDER_SCALE=<0.5 to 1.0>` replaces the 2/3.

1.0 at 5120x1440 needs two of the title's fixed pools raised. The title sizes them from its own table, not from the
memory the layer reports, and without them it stops at start:

- its GPU pool (pool #2: GPU buffers and render targets), 2,199 MB: `VICTORY_GFX_POOL_MB=<MB>`, 1024 to 4095 (its
  heap gives out 32-bit offsets); with the switch its use is logged every 30 s;
- its render-target pages (the frame's transient render targets share 64 KiB pages), 710 MB, 1,195 MB needed in the
  cell: `VICTORY_RT_PAGES_MB=<MB>`, 711 to 4095 (above 1 GiB with a page array of ours, allocated near the title).

When a pool runs out, the title stops at its own allocation-failed `int3`. The log then has a line
`resolution: the title ran out of memory: pool #2 (...) asked for ... bytes (...), ... MB of its ... MB in use, ...`,
which says which pool and how full it was. That report is installed with or without the switches; it only reads.

The preset's commented line is `VICTORY_RENDER_SCALE=0.8 VICTORY_GFX_POOL_MB=4095 VICTORY_RT_PAGES_MB=1536`. 0.8 and not
1.0, because a rendered width above 4096 pixels is broken: at 1.0 (5120 wide) the right fifth of the picture, from
x = 4096, loses a pass and comes out dark (seen in full-size captures of one cutscene; cause not found yet). At 0.8
the render is exactly 4096x1152 and the picture is clean. Measured headless in the prison cell on the RTX 5090: 4.4 fps
at 2/3 against 2.0-2.9 fps at 1.0, video memory 18.5 GB against 21.7 GB; 0.8 lies between (not measured in the cell).

`resolution.rs` also carries avatarmanz's `VICTORY_FFX_SCALE` and `VICTORY_UPSCALER` (AMD FidelityFX, the Series S
path) as their file has them. This kit's preset does not use them and we have not checked them; the file's own note
records a crash with `VICTORY_FFX_SCALE=0.5` on Series S.

## Cutscene bars

The title draws its own cinematic bars: black rectangles over a full-width picture, sized from the cutscene's shape
(2:1 in the opening cutscene of the prison cell). Each side bar is 0.5 x (1 - shape / aspect) of the width; top and
bottom, 0.5 x (1 - 16:9 / shape) of the height. At 32:9 that leaves a centred 2880x1280 picture.

- `VICTORY_CUTSCENE_BARS=0` removes them: both sizes are stored as 0, and the cutscene is shown as the camera renders
  it (Hor+ with `VICTORY_ASPECT=auto`).
- `VICTORY_CUTSCENE_BARS=letterbox` keeps the top and bottom bars only (5120x1280 expected at 32:9; untested).
- Unset or `1`: the title's bars.

Cutscenes are staged for 16:9: actors or set pieces may be missing or idle at the sides. Checked on one opening
cutscene only (headless captures: the frames fill 5120x1440, actors and set reach the edges).

## Known issues

- The loading screen and the intro logo are stretched or cropped at 32:9 (next on the list).
- 21:9 and `VICTORY_FOV_SNAP=0` are untested.
- The title's view culling and level of detail are tuned for 16:9: things at the far left and right may pop in late.
- Screen-space effects (reflections, ambient occlusion, temporal upscaling) may show artefacts at the outer edges.
- A few UI helpers also read the aspect function; with `auto` they see the real aspect. Watch for misplaced
  prompts or markers.
- 5120x1440 is 3.6 times the pixels of inkVI's 1920x1080 preset: expect a lower frame rate. 3840x1080 has the same
  shape with ~44 % fewer pixels (the window stretches it to the monitor).
- The title has a branch for targets of 3840x2160 and up; 5120x1440 takes the other one (same as 1920x1080).
- Render scale above 0.8 at 5120x1440 (a rendered width above 4096): the right fifth of the picture is dark. Use 0.8.
  Series X profile only; a screenshot setting (lower frame rate).

## Roadmap

**In this release:** native 32:9 output, Hor+ camera, borderless window; full render size for screenshots; cutscenes
without bars.

**Next:** the loading screen and the intro at 32:9; a 21:9 check; Windows reports.

**Later:** the fix as a standalone tool.

## Credits

- avatarmanz ([VIctory-7900XTX](https://github.com/avatarmanz/VIctory-7900XTX), `resolution.rs` at `4d7185edf`,
  GPL-3.0): the output path and the render-scale site that this kit's patch 0003 is ported from.
- [fxceless/victory-fork](https://github.com/fxceless/victory-fork) and [Marvisak/VIctory](https://github.com/Marvisak/VIctory):
  the base, through inkVI.
- ThomasHFWright ([LinVxtory](https://github.com/ThomasHFWright/LinVxtory)): the opt-in ray-tracing preview on Linux.
  It is not part of this kit; our ray-traced comparison pictures at 32:9 were taken with it under these patches.

## What this kit ships, and what it does not

Ships: five patches (four our own, one ported from avatarmanz's `resolution.rs`; all GPL-3.0), a build script,
launch lines, this README, a changelog, the issue form and the licence.
Does not ship: any binary, the title or any of its files, inkVI's or victory-fork's code (fetched at pinned commits
by `build.sh`), saves, frames, screenshots or other game images. Of the title's own code and data it contains only
what the patches look for or compare before changing anything: the instruction patterns above and, in patches 0003
and 0004, the bytes compared at the fixed places (short instruction sequences, the 16-byte 2560x1440 mode row and the
160-byte table of pool sizes).

## Licence

GPL-3.0 (`LICENSE`).
