# Pilot Style Consistency Report

Date: 2026-06-16

## Scope

Reviewed the classroom pilot visual anchors and in-between references for consistency with:

- `production_assets/characters/character_bible.md`
- `production_assets/characters/william_final_character_sheet.png`
- `pilot_scene/final_keyframes/keyframe_manifest.md`
- `pilot_scene/inbetweens/inbetween_manifest.md`

## Cleanup Completed

### Classroom Orientation Pass

Corrected the classroom pilot so seated students, desks, and chair backs face the front whiteboard/teacher consistently across the rendered animation.

Updated anchors:
- `pilot_scene/final_keyframes/P01_normal_classroom_tables_fixed.png`
- `pilot_scene/final_keyframes/P02_william_notices_silence_orientation_fixed.png`
- `pilot_scene/final_keyframes/P03_jordan_maya_react_orientation_fixed.png`
- `pilot_scene/final_keyframes/P04_reyes_pauses_orientation_fixed.png`
- `pilot_scene/final_keyframes/P05_reyes_frozen_william_calls_orientation_fixed.png`
- `pilot_scene/final_keyframes/P06_blue_pulse_enters_orientation_fixed.png`
- `pilot_scene/final_keyframes/P07_jordan_maya_freeze_orientation_fixed.png`
- `pilot_scene/final_keyframes/P08_william_resists_pulse_orientation_fixed.png`
- `pilot_scene/final_keyframes/P09_william_runs_to_door_orientation_fixed.png`

Render decision:
- The final candidate holds corrected P07/P08 during the two spans where the in-between sheets still made seated students turn too far toward camera.
- Generated mouth overlays are disabled for the orientation-clean render to prevent old placement coordinates from creating visual artifacts.

### P02

Original:
- `pilot_scene/final_keyframes/P02_william_notices_silence.png`

Cleaned replacement:
- `pilot_scene/final_keyframes/P02_william_notices_silence_orientation_fixed.png`

Reason:
- Original William hair was a little too stylized.
- Cleaned version better matches the locked production design and fifth-grade age read.

### P08

Original:
- `pilot_scene/final_keyframes/P08_william_resists_pulse.png`

Cleaned replacement:
- `pilot_scene/final_keyframes/P08_william_resists_pulse_orientation_fixed.png`

Reason:
- Original William hair was too spiky during the pulse-resistance shot.
- Cleaned version keeps the emotional acting but moves closer to the locked production design.

## Files Updated

- `pilot_scene/final_keyframes/keyframe_manifest.md`
- `scripts/render_extracted_pilot_sequence.swift`
- `scripts/render_pilot_keyframe_contact_sheet.swift`
- `scripts/render_pilot_mouth_final_candidate.swift`
- `scripts/render_pilot_mouth_proof.swift`
- `pilot_scene/final_keyframes/pilot_keyframe_contact_sheet.png`
- `pilot_scene/extracted_frames/render/classroom_freeze_extracted_sequence_silent.mp4`
- `pilot_scene/extracted_frames/render/classroom_freeze_extracted_sequence_temp_voiced.mp4`

## Remaining Style Risks

- Some generated classroom backgrounds vary slightly between keyframes and in-between sheets.
- Final pilot should composite characters over the stable classroom plate where possible.
- The orientation-clean render does not draw generated mouth overlays; dialogue remains in the audio bed.

## Recommendation

Use the `_orientation_fixed.png` classroom assets as preferred anchors. Keep original P02/P08 and older in-between sheets only as backup references.
