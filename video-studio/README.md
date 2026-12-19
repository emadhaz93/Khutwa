# Khutwa Video Studio — internal alpha

The studio is a separate patch over the exact existing 30.0 source and Reborn foundation.
It appears only in the internal debug APK under **الأدوات → الإعدادات وحفظ تقدمك → إعدادات اختبار المالك → استوديو خطوة · صناعة الفيديو**.
It is deliberately not a student-facing tool, not externally exported, and not accessible in a non-debug application.

## Creator workflow

- Change the episode title, choose the original cafe/city/classroom visual theme, and edit 1–6 bilingual scenes. Select Adam or Layan per scene.
- Use local Android German and Arabic TTS voices when installed (network-required voices are excluded), attach an existing locally stored audio file per scene (MP3, M4A, PCM WAV supported by the device), or explicitly choose music-only. Attached narration should contain the intended scene utterances; preview it before publishing.
- Original background melody is generated on-device. Toggle music, German repetition, and the automatically generated final recall question.
- Create a 720×1280, 24 fps H.264/AAC-LC MP4 with visible progress and cancellation. Frames and AAC are generated on-device, then multiplexed into one file. The editor verifies both tracks, their duration and that nonempty samples exist.
- Play the actual generated MP4 inside the studio before saving it via Android's document picker. Draft text and copied recordings are stored locally under separate keys; original learner progress, archives and lesson/audio assets are untouched.

There is no Runway subscription, backend, new account, paid API, upload or new network permission. Offline TTS availability/quality depends on the installed engine and language packs; the alpha does not present synthetic speech as a human recording. Missing voice packs fail explicitly rather than exporting a silently narrated episode. Music-only is clearly labelled, and does not claim narration. Audio import replaces the speech for that scene and may include both languages.

## Verify and scope

- The patch checks exact anchors and hashes every pre-existing file, permitting only the MainActivity entry, manifest and version metadata changes.
- JVM timeline tests verify clip bounds, quiz, mouth activity, explicit music-only mode and validation. Existing educational inventory and foundation tests are preserved.
- CI builds a **debug/internal** APK from the pinned existing source/voice artifacts, exercises the owner route and a real on-device AVC/AAC export/preview, and uses FFmpeg to check that the exported soundtrack is decodable and non-silent. The emulator smoke test intentionally uses music-only because language packs are device-specific; it does not certify real German or Arabic speech.
- Limits: at most six scenes, 150 characters per language per scene, 16 seconds/16 MB per attached audio, 90-second total video; a compatible local hardware/software AVC/AAC encoder is required. Phone voice locale and output must be reviewed on a physical device, as must performance, accessibility, imported recordings and final export. The alpha is not a commercial app release; no migration or signing claim.
