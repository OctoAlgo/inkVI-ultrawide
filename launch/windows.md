# Launch on Windows

Not run on Windows yet: these are the Linux preset's lines (`linux-preset.sh`) written for a Windows console.
Set them in the window you start `victory.exe` from, after inkVI's own settings (inkVI's `launch/README.md` and
`speed.env`: the same variables; the Wine and Proton ones there do not apply). Set the mode to your monitor's own
size: 5120x1440 below, 3840x1080 (same shape, fewer pixels) or 3440x1440 (21:9) for example.

Command Prompt (`cmd`):

    set VICTORY_DISPLAY_MODE=5120x1440
    set VICTORY_OUTPUT=5120x1440
    set VICTORY_ASPECT=auto
    set VICTORY_BORDERLESS=1
    rem 21:9 and other shapes that are not a multiple of 16:9 (untested):
    rem set VICTORY_FOV_SNAP=0
    rem Screenshot preset (Series X profile only; about half the frame rate, ~3 GB more video memory):
    rem set VICTORY_RENDER_SCALE=0.8
    rem set VICTORY_GFX_POOL_MB=4095
    rem set VICTORY_RT_PAGES_MB=1536
    rem Cutscenes without the title's bars (0), or top/bottom bars only (letterbox, untested):
    rem set VICTORY_CUTSCENE_BARS=0
    rem set VICTORY_CUTSCENE_BARS=letterbox

PowerShell:

    $env:VICTORY_DISPLAY_MODE = "5120x1440"
    $env:VICTORY_OUTPUT = "5120x1440"
    $env:VICTORY_ASPECT = "auto"
    $env:VICTORY_BORDERLESS = "1"
    # 21:9 and other shapes that are not a multiple of 16:9 (untested):
    # $env:VICTORY_FOV_SNAP = "0"
    # Screenshot preset (Series X profile only; about half the frame rate, ~3 GB more video memory):
    # $env:VICTORY_RENDER_SCALE = "0.8"; $env:VICTORY_GFX_POOL_MB = "4095"; $env:VICTORY_RT_PAGES_MB = "1536"
    # Cutscenes without the title's bars (0), or top/bottom bars only (letterbox, untested):
    # $env:VICTORY_CUTSCENE_BARS = "0"
    # $env:VICTORY_CUTSCENE_BARS = "letterbox"

On Windows `VICTORY_BORDERLESS=1` only makes the window a borderless one filling the primary monitor; the restart
on a desktop of its own that it does under Wine is skipped (there is no Wine virtual desktop to leave).

To keep the log for a report, send the output to a file, e.g. `victory.exe run ... > victory-log.txt 2>&1`, and
find the lines the issue form asks for with
`findstr /C:"resolution:" /C:"hook applied" /C:"ran out of memory" /C:"title window" /C:"display mode reported" victory-log.txt`.
