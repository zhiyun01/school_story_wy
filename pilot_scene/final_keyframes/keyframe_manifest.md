# Classroom Pilot Final Keyframe Manifest

These are visual anchor keyframes for the 55-second classroom-freeze pilot. They are intended to guide final in-between frame generation and compositing.

## Keyframes

| Shot | Frames | File | Purpose | Status |
|---|---:|---|---|---|
| P01 | 0-99 | `P01_normal_classroom_tables_fixed.png` | Normal classroom establishing shot with desks facing the board | Preferred corrected anchor |
| P02 | 100-199 | `P02_william_notices_silence_orientation_fixed.png` | William notices the room going quiet | Preferred orientation-corrected anchor |
| P03 | 200-319 | `P03_jordan_maya_react_orientation_fixed.png` | Jordan jokes, Maya becomes concerned | Preferred orientation-corrected anchor |
| P04 | 320-419 | `P04_reyes_pauses_orientation_fixed.png` | Mr. Reyes pauses, clock/room stillness | Preferred orientation-corrected anchor |
| P05 | 420-539 | `P05_reyes_frozen_william_calls_orientation_fixed.png` | Mr. Reyes frozen, William worried | Preferred orientation-corrected anchor |
| P06 | 540-679 | `P06_blue_pulse_enters_orientation_fixed.png` | Blue pulse enters classroom | Preferred orientation-corrected anchor |
| P07 | 680-819 | `P07_jordan_maya_freeze_orientation_fixed.png` | Jordan pencil drop, Maya warning William | Preferred orientation-corrected anchor |
| P08 | 820-959 | `P08_william_resists_pulse_orientation_fixed.png` | William resists pulse | Preferred orientation-corrected anchor |
| P09 | 960-1099 | `P09_william_runs_to_door_orientation_fixed.png` | William breaks free and runs to door | Preferred orientation-corrected anchor |

## Production Notes

- These keyframes are more polished and scene-specific than the earlier rough animation sheets.
- P01 was corrected so the classroom desks/tables all face the front whiteboard/teacher consistently.
- P02-P09 were regenerated for the classroom-orientation pass: seated students, chairs, and desks face the board/teacher; only standing/running action breaks from seat direction.
- Use the locked production character sheets in `production_assets/characters/` to correct character drift during in-betweens.
- Use `pilot_scene/frames/pilot_animation_frame_manifest.csv` for exact frame timing.
- Use `pilot_scene/lipsync/pilot_frame_mouth_map.csv` for mouth shapes.
- Use `pilot_scene/render/classroom_freeze_pilot_temp_voiced.mp4` as timing/audio reference.

## Cleanup Before Final Pilot Render

Priority fixes:

1. Keep all classroom whiteboard marks non-readable.
2. Make sure William's blue hoodie remains the same color in every shot.
3. Keep Jordan and Maya age 10-11, not older.
4. Use blue pulse as a separate compositing layer where possible, especially between P06-P09.
5. Treat the original non-clean P02 and P08 files as backup references only.

## Next Animation Step

Generate or draw in-between frames between these keyframes:

- P01 -> P02: William looks up.
- P02 -> P03: cut to classmates.
- P04 -> P05: Mr. Reyes freezes sharply.
- P06 -> P07: pulse crosses desks and freezes Jordan/Maya.
- P07 -> P08: pulse reaches William.
- P08 -> P09: William recovers and runs.

The in-between pass should prioritize real motion for William and held/frozen poses for everyone else.
