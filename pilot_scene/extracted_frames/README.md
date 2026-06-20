# Extracted Pilot Frame Sequence

This package converts the classroom pilot keyframes and in-between sheets into a timed 20 fps review sequence.

## Outputs

- `render/classroom_freeze_extracted_sequence_silent.mp4`
- `render/classroom_freeze_extracted_sequence_temp_voiced.mp4`
- `sources/*.png`

## What This Is

This is a reviewable pilot sequence built from:

- final keyframe anchors in `pilot_scene/final_keyframes/`
- cropped in-between panels from `pilot_scene/inbetweens/`
- the existing temp dialogue and temp SFX audio

It is closer to an animation pass than the earlier slideshow because it uses more visual source frames and follows the 55-second pilot timing.

## What Is Still Temporary

- The frames are extracted/cropped from generated sheets, not hand-cleaned final animation frames.
- Character consistency still needs cleanup, especially William's hair in pulse/action shots.
- Mouth shapes are not composited onto every frame yet.
- The audio is still temporary system-voice dialogue and generated placeholder SFX.
- Backgrounds vary slightly between generated source frames.

## Source Preview Frames

The `sources` folder contains the 45 source images used by the renderer:

- 9 final keyframes
- 36 cropped in-between panels

## Next Step

Use this extracted sequence as the motion/timing reference for the next pass:

1. Normalize character designs against `production_assets/characters/`.
2. Apply mouth shapes from `pilot_scene/lipsync/pilot_frame_mouth_map.csv`.
3. Composite over the stable classroom background plate.
4. Replace temp voices and SFX with final audio.
