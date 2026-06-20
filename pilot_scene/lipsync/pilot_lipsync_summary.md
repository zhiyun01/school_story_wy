# Pilot Lip-Sync Frame Map Summary

Source: `pilot_lipsync_exposure.csv`

Output: `pilot_frame_mouth_map.csv`

- Frame rate: 20 fps
- Total frames: 1100
- Duration: 55 seconds

## Mouth Counts By Character

### William

- `AE`: 32 frames
- `MBP`: 8 frames
- `O`: 34 frames
- `REST`: 1026 frames

### Mr. Reyes

- `AE`: 38 frames
- `FV`: 9 frames
- `MBP`: 7 frames
- `O`: 6 frames
- `REST`: 1040 frames

### Jordan

- `AE`: 36 frames
- `FV`: 8 frames
- `O`: 29 frames
- `REST`: 1017 frames
- `U`: 10 frames

### Maya

- `AE`: 32 frames
- `MBP`: 6 frames
- `O`: 24 frames
- `REST`: 1033 frames
- `SHOUT`: 5 frames

### Narrator

- `REST`: 1100 frames

## Usage

Use `pilot_frame_mouth_map.csv` as the frame-by-frame mouth target for the classroom pilot. Each row gives the mouth shape each visible speaking character should use at that frame. Non-speaking characters remain at `REST` unless acting requires a gasp or expression change.
