# Pilot Frame Production Package

This folder contains frame-level production instructions for the 55-second classroom-freeze pilot.

## Files

- `pilot_animation_frame_manifest.csv`  
  Primary per-frame animation instruction sheet. It has 1,100 frame rows at 20 fps.

- `pilot_animation_manifest_summary.md`  
  Short summary of the generated manifest and shot ranges.

- `pilot_animation_timeline.png`  
  Visual QA chart for the animation manifest.

## What The Manifest Defines

Each frame row includes:

- frame number
- timecode
- shot id
- background plate
- camera mode
- camera scale and offset
- blue pulse opacity
- William pose
- William mouth shape
- Mr. Reyes pose and mouth shape
- Jordan pose and mouth shape
- Maya pose and mouth shape
- active dialogue line
- sound/effects note

## How To Use This In Animation

1. Use `pilot_animation_frame_manifest.csv` as the source of truth for the classroom pilot.
2. For each frame, draw or generate character layers according to the pose and mouth-shape columns.
3. Use `blue_pulse_alpha` for the lighting overlay.
4. Use camera columns to apply pan/zoom in the final compositor.
5. Use `fx_note` when placing sound effects.

## Current Limitation

This is not the final rendered character animation yet. It is the frame-level instruction map needed to produce the final rendered character animation.
