# Pilot Lip-Sync Package

This folder contains frame-level lip-sync planning for the 55-second classroom-freeze pilot.

## Files

- `pilot_lipsync_exposure.csv`  
  Human-authored dialogue exposure sheet. Broad frame ranges for each phrase.

- `pilot_frame_mouth_map.csv`  
  Generated frame-by-frame mouth target map for the full 1,100-frame pilot at 20 fps.

- `pilot_lipsync_summary.md`  
  Generated mouth-shape counts by character.

- `pilot_lipsync_timeline.png`  
  Visual QA chart showing when each character's mouth changes over the pilot timeline.

## Scripts

- `scripts/build_pilot_lipsync_frame_map.swift`  
  Builds `pilot_frame_mouth_map.csv` and `pilot_lipsync_summary.md` from the exposure sheet.

- `scripts/render_pilot_lipsync_timeline.swift`  
  Renders the visual PNG timeline from the frame map.

## Production Notes

The frame map is not final mouth animation by itself. It is the target data for animating mouth shapes on the character frames.

Use with:

- `production_assets/lip_sync/william_mouth_chart.png`
- `production_assets/lip_sync/jordan_maya_mouth_chart.png`
- `production_assets/lip_sync/adults_mouth_chart.png`

Next step:

Apply these mouth targets to the pilot character animation frames, then review lip-sync against `pilot_scene/render/classroom_freeze_pilot_temp_voiced.mp4`.
