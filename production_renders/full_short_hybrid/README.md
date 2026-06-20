# Full Short Hybrid Render

This folder contains the first full-short render where finished pilot work replaces part of the animatic.

## Output

- `subject_awake_hybrid_scene01_02_temp_voiced.mp4` - 5:40 full-short review cut.
- `subject_awake_hybrid_scene01_04_temp_voiced.mp4` - 5:40 full-short review cut with Scenes 1-4 replaced by stronger passes.
- `subject_awake_hybrid_scene01_06_temp_voiced.mp4` - 5:40 full-short review cut with Scenes 1-6 replaced by stronger passes.
- `subject_awake_hybrid_scene01_08_temp_voiced.mp4` - 5:40 full-short review cut with Scenes 1-8 replaced by stronger passes.
- `subject_awake_hybrid_scene01_11_temp_voiced.mp4` - 5:40 full-short review cut with Scenes 1-11 replaced by stronger passes.
- `subject_awake_clean_full_movie_candidate.mp4` - 5:40 full-short clean candidate using the orientation-corrected classroom pilot and clean no-label replacement scenes.
- `hybrid_scene01_02_contact_sheet.png` - eight-frame QA sheet checking the pilot replacement, join point, and later story progression.
- `hybrid_scene01_04_contact_sheet.png` - nine-frame QA sheet checking the Scene 3-4 hallway/agent replacement and later story progression.
- `hybrid_scene01_06_contact_sheet.png` - ten-frame QA sheet checking the cafeteria/gym/catwalk replacement and later story progression.
- `hybrid_scene01_08_contact_sheet.png` - ten-frame QA sheet checking the science-wing/lab-reveal replacement and later story progression.
- `hybrid_scene01_11_contact_sheet.png` - twelve-frame QA sheet checking the complete replacement cut through the note ending.
- `clean_full_movie_candidate_contact_sheet.png` - twelve-frame QA sheet for the clean full movie candidate.
- `clean_full_movie_candidate_dense_contact_sheet.png` - dense full-movie QA sheet sampling the clean candidate every 10 seconds.
- `classroom_orientation_dense_contact_sheet.png` - dense classroom-only QA sheet sampling the first 55 seconds every 3 seconds.
- `qa_frames/` - sampled frames from the hybrid MP4.

## What Changed

- `0:00-0:55` in the clean candidate uses `pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_silent.mp4` with the full-short audio bed carried across the movie.
- The classroom pilot now uses orientation-corrected keyframes/in-between timing: seated students, desks, and chair backs face the whiteboard/teacher; the two problem transition spans hold corrected P07/P08 rather than using turned-around seated panels.
- Generated mouth overlays are disabled in the orientation-clean classroom render to avoid stale coordinate artifacts after the composition changes.
- Clean replacement scenes disable rough stick-figure character overlays so the final candidate relies on the illustrated plates, camera movement, pulse washes, scan beams, and practical effects instead of placeholder marks.
- The cafeteria/gym section now uses illustrated action plates for the chase beats instead of empty cafeteria/gym background holds.
- The ending note card now includes faint ruled lines before the final message reveal, so it does not read as a blank white block in review frames.
- `0:55-5:40` uses the previous full-short temp-voiced animatic.
- In the Scene 1-4 hybrid, `0:55-1:45` is replaced by `production_renders/scene03_04_hallway_agents/scene03_04_hallway_agents_temp_voiced.mp4`.
- In the Scene 1-6 hybrid, `1:45-3:15` is replaced by `production_renders/scene05_06_cafeteria_gym/scene05_06_cafeteria_gym_temp_voiced.mp4`.
- In the Scene 1-8 hybrid, `3:15-4:20` is replaced by `production_renders/scene07_08_science_lab/scene07_08_science_lab_silent.mp4`, with the full temp-voiced audio bed carried once across the whole cut.
- In the Scene 1-11 hybrid, `4:20-5:40` is replaced by `production_renders/scene09_11_climax_ending/scene09_11_climax_ending_silent.mp4`, with the full temp-voiced audio bed carried once across the whole cut.

## Verified State

- Runtime: 340.0 seconds.
- Video tracks: 1.
- Audio tracks: 74.
- Pilot replacement range: 0.0-55.0 seconds.
- QA frames: 8.

For `subject_awake_hybrid_scene01_04_temp_voiced.mp4`:

- Runtime: 340.0 seconds.
- Video tracks: 1.
- Audio tracks: 211.
- Scene 1-2 replacement range: 0.0-55.0 seconds.
- Scene 3-4 replacement range: 55.0-105.0 seconds.
- QA frames: 9.

For `subject_awake_hybrid_scene01_06_temp_voiced.mp4`:

- Runtime: 340.0 seconds.
- Video tracks: 1.
- Audio tracks: 485.
- Scene 1-2 replacement range: 0.0-55.0 seconds.
- Scene 3-4 replacement range: 55.0-105.0 seconds.
- Scene 5-6 replacement range: 105.0-195.0 seconds.
- QA frames: 10.

For `subject_awake_hybrid_scene01_08_temp_voiced.mp4`:

- Runtime: 340.0 seconds.
- Video tracks: 1.
- Audio tracks: 63.
- Scene 1-2 replacement range: 0.0-55.0 seconds.
- Scene 3-4 replacement range: 55.0-105.0 seconds.
- Scene 5-6 replacement range: 105.0-195.0 seconds.
- Scene 7-8 replacement range: 195.0-260.0 seconds.
- QA frames: 10.

For `subject_awake_hybrid_scene01_11_temp_voiced.mp4`:

- Runtime: 340.0 seconds.
- Video tracks: 1.
- Audio tracks: 63.
- Scene 1-2 replacement range: 0.0-55.0 seconds.
- Scene 3-4 replacement range: 55.0-105.0 seconds.
- Scene 5-6 replacement range: 105.0-195.0 seconds.
- Scene 7-8 replacement range: 195.0-260.0 seconds.
- Scene 9-11 replacement range: 260.0-340.0 seconds.
- QA frames: 12.

For `subject_awake_clean_full_movie_candidate.mp4`:

- Runtime: 340.0 seconds.
- Video tracks: 1.
- Audio tracks: 63.
- Classroom orientation pass integrated from 0:00-0:55.
- Placeholder motion overlays removed from clean replacement scenes.
- Cafeteria/gym action plate pass integrated.
- QA frames: 12.
- Dense QA frames: 35.
- Classroom orientation dense QA frames: 19.

## Notes

This is not the final polished movie. It is the first hybrid production cut proving that completed scene work can replace animatic sections inside the full short.
