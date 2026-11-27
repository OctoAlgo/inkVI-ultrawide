# inkVI-ultrawide launch lines: source this AFTER inkVI's launch preset (launch/README.md and speed.env there),
# so these win over speed.env's VICTORY_DISPLAY_MODE. Set the mode to your monitor's own shape.
#   . /path/to/inkVI-ultrawide/launch/linux-preset.sh
export VICTORY_DISPLAY_MODE="${VICTORY_DISPLAY_MODE_WIDE:-5120x1440}"  # 32:9; 3840x1080 = same shape, ~44 % fewer pixels; 3440x1440 = 21:9
export VICTORY_OUTPUT="$VICTORY_DISPLAY_MODE"  # the title's own output size (patch 0003); at most 3840x2160's pixel count
export VICTORY_ASPECT=auto          # the camera takes the screen's aspect (Hor+); 16:9 = the title's own (stretched on a wide screen)
export VICTORY_BORDERLESS=1         # borderless window filling the primary monitor; under Wine outside any virtual desktop
# export VICTORY_FOV_SNAP=0         # 21:9 and other shapes that are not a multiple of 16:9: keep the vertical field of view (untested)

# Screenshot preset, off by default: full render size instead of the title's 2/3 upscale. Series X profile only;
# about half the frame rate and ~3 GB more video memory (README, "Render scale").
# export VICTORY_RENDER_SCALE=0.8 VICTORY_GFX_POOL_MB=4095 VICTORY_RT_PAGES_MB=1536

# Cutscenes, off by default: without the title's cinematic bars (0), or with the top/bottom ones only (letterbox,
# untested). Cutscenes are staged for 16:9: things at the sides may be missing or idle (README, "Cutscene bars").
# export VICTORY_CUTSCENE_BARS=0
# export VICTORY_CUTSCENE_BARS=letterbox
