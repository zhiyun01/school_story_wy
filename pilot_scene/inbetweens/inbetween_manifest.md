# Classroom Pilot In-Between Sheet Manifest

These sheets bridge the final pilot keyframes toward actual animation. Each sheet contains six sequential panels.

## In-Between Sheets

| Sheet | Transition | Frames Covered | File | Status |
|---|---|---:|---|---|
| IB01 | P01 -> P02 | 0-199 | `IB01_william_looks_up_tables_fixed.png` | Preferred corrected motion reference with classroom desks facing front |
| IB02 | P04 -> P05 | 320-539 | `IB02_reyes_freezes_orientation_fixed.png` | Preferred orientation-corrected motion reference |
| IB03 | P06 pulse entry | 540-679 | `IB03_blue_pulse_crosses_room_orientation_fixed.png` | Preferred orientation-corrected pulse reference |
| IB04 | P06 -> P07 | 680-819 | `IB04_jordan_maya_freeze_action_orientation_fixed.png` | Reference only; final render holds P07 to keep all seated students facing front |
| IB05 | P07 -> P08 | 760-959 | `IB05_william_resists_pulse_orientation_fixed.png` | Reference only; final render holds P08 to keep all seated students facing front |
| IB06 | P08 -> P09 | 960-1099 | `IB06_william_runs_to_door_orientation_fixed.png` | Preferred orientation-corrected escape motion reference |

## How To Use

Use these sheets with:

- `pilot_scene/final_keyframes/keyframe_manifest.md`
- `pilot_scene/frames/pilot_animation_frame_manifest.csv`
- `pilot_scene/lipsync/pilot_frame_mouth_map.csv`
- `production_assets/characters/character_bible.md`

Recommended frame strategy:

1. Treat the final keyframes as primary anchors.
2. Use each in-between sheet as motion reference, not as exact final frames.
3. Extract or redraw the strongest panels into the actual pilot frame sequence.
4. Normalize William's hair against `production_assets/characters/william_final_character_sheet.png`.
5. Keep blue pulse and lighting as separate compositing layers when possible.

## Cleanup Notes

- William's hair still needs strict normalization in IB05 and IB06.
- Some classroom background detail varies between sheets; use the production classroom plate for final compositing.
- Whiteboard marks should remain non-readable.
- Frozen students should hold still once the blue pulse reaches them.
- Prioritize William's body motion, eye direction, and hand movement over background detail.

## Next Step

Create an extracted pilot frame sequence:

- Select panels from these sheets and final keyframes.
- Map them to `pilot_animation_frame_manifest.csv`.
- Apply camera motion and blue pulse overlay.
- Add mouth shapes from `pilot_frame_mouth_map.csv`.
- Render a new pilot MP4 for review.
