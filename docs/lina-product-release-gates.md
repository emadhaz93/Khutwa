# Khutwa Lina — product release gates

Scope: academy-foundation Flutter Android, local-first preview. Do not label a feature released solely because source was committed. Do not publish an older APK as a newer release.

## Stage 1 — Living City vertical slice (current)
- [x] Replace flat menu with six-district map and connected walking routes.
- [x] Route all 28 pre-existing activities into districts; retain direct-access list.
- [x] Save selected outfit and day/night mode locally.
- [x] Add six-step German postal delivery with feedback for wrong locations, saved progress, and completion stamp.
- [x] Flutter analysis and unit/widget tests for revision 6d5b34585ef8e53ddecfa4a032b723153de89df6 passed in run 52793836287 (Android APK build not yet confirmed at writing).
- [ ] Signed preview APK for exact source revision produced and signature checked.
- [ ] Android 13 release APK: actual map opens, tap a building, avatar arrives, correct postal step advances, wrong destination does not advance, second correct step advances, leave and reopen to confirm saved clue.
- [ ] Actual emulator screenshots retained with run and APK identity; no promotional mockups counted as evidence.
- [ ] Manual phone review: first-run understanding, Arabic layout, touch targets, readable German, smooth navigation and no blocking errors. This needs a real device/user review.
- [ ] Resolve failures before the next major feature. No new districts until core journey works.

## Stage 2 — Visual and play quality (not yet complete)
Acceptance: a polished 2D map with distinguishable building silhouettes, real character movement, clear district names, legible day/night palettes, accessible controls, and at least one complete repeatable educational adventure. Test small screens and reduced motion; improve using real screen captures. Character art, sound design, and professional 3D graphics are separate work, not delivered yet.

## Stage 3 — Private account and social foundation (blocked)
Verify backend ownership, restore database connectivity, review RLS and rate limiting, implement email verification/recovery, user IDs, consent-based friend requests, block/report/delete. Test two authorized accounts and an unrelated third account against unauthorized reads/writes. Do not ship fake accounts or claim online multiplayer. Local progress migration and privacy policy required.

## Stage 4 — Monetization (proposal, no payments active)
Keep basic study and local city access free. Validate usefulness with testers before selecting subscription price; consider optional advanced learning services and cosmetic upgrades. Publish pricing/renewal/cancellation terms, integrate appropriate store billing and verify purchases server-side before activating premium. No ads or payments are implemented by this document. No revenue forecasts treated as guarantees.

Release evidence per revision: commit SHA, CI conclusion, APK artifact and hash, emulator screenshot evidence, known issues and manual acceptance result. Only call the release ready when the relevant gates are met.
