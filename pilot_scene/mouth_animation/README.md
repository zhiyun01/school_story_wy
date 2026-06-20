# Pilot Mouth Animation Proof Pass

This folder contains the first 20 fps mouth-shape proof for the classroom freeze pilot.

## Outputs

- `render/classroom_freeze_mouth_proof_silent.mp4` - 55.0 second silent proof render at 20 fps.
- `render/classroom_freeze_mouth_proof_temp_voiced.mp4` - same proof render with temp dialogue and freeze SFX.
- `render/classroom_freeze_mouth_final_candidate_silent.mp4` - cleaner 55.0 second mouth-shape candidate at 20 fps.
- `render/classroom_freeze_mouth_final_candidate_temp_voiced.mp4` - cleaner candidate with temp dialogue and freeze SFX.
- `render/classroom_freeze_mouth_final_candidate_soundscape_voiced.mp4` - cleaner candidate with temp dialogue and richer classroom/pulse soundscape.
- `mouth_final_candidate_contact_sheet.png` - nine-frame visual review sheet for the candidate pass.
- `qa_frames/mouth_qa_0140.png` - William first reaction mouth placement.
- `qa_frames/mouth_qa_0240.png` - Jordan/Maya dialogue check.
- `qa_frames/mouth_qa_0460.png` - William/Jordan overlapping callout check.
- `qa_frames/mouth_qa_0760.png` - Maya freeze dialogue check.
- `qa_frames/mouth_qa_0990.png` - William exit line check.
- `final_candidate_qa/` - nine candidate QA frames covering teacher, William, Jordan, Maya, pulse, and exit moments.

## Source Scripts

- `scripts/render_pilot_mouth_proof.swift` renders the proof pass from the final keyframes, in-between sheets, and `pilot_scene/lipsync/pilot_frame_mouth_map.csv`.
- `scripts/add_mouth_proof_audio.swift` adds the existing temp dialogue and SFX to the proof render.
- `scripts/render_pilot_mouth_final_candidate.swift` renders the cleaner mouth pass.
- `scripts/add_mouth_final_candidate_audio.swift` adds the existing temp dialogue and SFX to the cleaner pass.
- `scripts/add_mouth_candidate_soundscape_audio.swift` adds the richer pilot soundscape and temp dialogue to the cleaner pass.
- `scripts/render_mouth_final_candidate_contact_sheet.swift` renders the candidate QA contact sheet.

## Notes

The first proof pass is a timing and placement pass. The final-candidate pass uses subtler character-colored mouth details, but it still needs a final artwork review before the pilot mouth animation can be treated as locked.
