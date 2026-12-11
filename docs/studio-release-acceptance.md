# Khutwa Studio — release acceptance record

This is the internal Android product, not a certified commercial release.

## Implemented product scope at 0.9
- Native Arabic-first Flutter app, with German LTR content and bundled Arabic/German fonts.
- 131 curriculum units, including 24 original grammar units, 657 curriculum exercises, 96 new translated grammar examples.
- Six interactive level academies. A level station opens a searchable lesson, grammar and reading catalog with real completion counts. Changing the active level is explicit.
- Local progress, lesson resume, mistake review, spaced vocabulary cards, free practice and daily challenges.
- 520 distinct dictionary entries by word/meaning at the 0.8 build; 60 curated nouns have articles, plurals where applicable and bilingual examples. Two independent vocabulary games.
- Eight guided conversation scenarios, six recorded listening sessions, device TTS and German speech recognition (device service dependent).
- 48 practical phrases with favorites. Profile statistics and earned medals.
- Twelve original skill-training packs across A1–C2: 12 bilingual texts, 36 automatically scored comprehension questions, 12 open writing tasks, model responses and self-review criteria. Best reading results and explicit writing drafts persist locally. No fake AI correction or official exam claim.

## Acceptance checks required before release
- Analyzer and all functional tests pass.
- Build a release-mode APK; verify v2 or newer APK signature and exact package identity. Current coexistence application ID is app.khutwa.studio.preview; it does not replace app.khutwa.studio or migrate its local data.
- Provision owner-controlled GitHub Actions secrets KHUTWA_PREVIEW_KEYSTORE_B64, KHUTWA_PREVIEW_KEYSTORE_PASSWORD, KHUTWA_PREVIEW_KEY_ALIAS, KHUTWA_PREVIEW_KEY_PASSWORD for a stable preview signing identity. Never store private key or password in the repository. An ephemeral signed preview cannot promise subsequent in-place updates.
- Test fresh installation and subsequent upgrade with the same certificate on real Android devices. Verify speech recognition, mic permissions, German voice, offline audio, scrolling, accessibility and persistence after process death.
- Review original curriculum and level assignments with a German instructor, verify imported content and illustration/audio rights, document attribution.
- Final commercial gates: privacy and consent, protected production signing, app-store declarations and billing, real AI backend with cost/quality controls if offered, data export/import and sync, properly evaluated pronunciation and exam alignment. No features described as available until demonstrated.
- Keep existing app IDs and branches intact. Do not advise deleting an old installation without a proven migration path.
