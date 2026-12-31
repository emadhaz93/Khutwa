# Khutwa Lina — product release gates

Scope: academy-foundation Flutter Android, local-first preview. Do not label a feature released solely because source was committed. Do not publish an older APK as a newer release.

## Stage 1 — Living City vertical slice (current)
- [x] Replace flat menu with six-district map and connected walking routes.
- [x] Route all 28 pre-existing activities into districts; retain direct-access list.
- [x] Save selected outfit and day/night mode locally.
- [x] Add six-step German postal delivery with feedback for wrong locations, saved progress, and completion stamp.
- [x] Flutter analysis and unit/widget tests for revision 6d5b34585ef8e53ddecfa4a032b723153de89df6 passed in run 52793836287 ; APK build completed successfully in the same run.
- [x] Signed preview APK for revision 6d5b34585ef8e53ddecfa4a032b723153de89df6 produced in run 52793836287, artifact 18260125324. SHA-256: 38c7a3b3636cb9963a82d25e593c23885d9e5f1cc14d1dff30c513d324375b54.
- [x] Android 13 release APK for revision 6d5b34585ef8e53ddecfa4a032b723153de89df6 passed the expanded offline journey (test revision 62323aa133e259fd702b182efbe6955ae4e34d20), run 52795584851. Actual map arrival, correct/wrong/correct postal steps, saved clue after reopen, focus answer, resumed lessons, notebook, audio and video were verified. Evidence artifact 18259743786. Newer UI revision 6d12a3d14a37feab6cb6dea13882e3d412ce7197 needs re-verification; one widget assertion failed after layout changes, fixed by scrolling to arrival. Separate bundle-derived Android test failed on ADB transport; do not claim commercial build acceptance.
- [x] Actual emulator screenshot 70-game-city.png retained in artifact 18258578094, run 52793836511. Map launched successfully; full device test failed while locating the focus feature in the long list. The screenshot proves rendering only, not completion of the full journey.
- [x] Social Preview revision 69c691fbfc28342919117a44f471c012c743239a passed Flutter build (52797673242) and expanded Android 13 offline journey (52797673191). Unsigned bundle validation passed (52797673421), but the separate 16KB device journey (52797673331) timed out during UIAutomator and ADB disconnected; commercial acceptance remains open.
- [ ] Manual phone review: first-run understanding, Arabic layout, touch targets, readable German, smooth navigation and no blocking errors. This needs a real device/user review.
- [ ] Resolve failures before the next major feature. No new districts until core journey works.

## Stage 2 — Visual and play quality (not yet complete)
Six interactive interior scenes with 24 vocabulary objects and a replayable object hunt are implemented in the next revision; verify widget tests, the exact APK, and real phone usability before marking complete.
Acceptance: a polished 2D map with distinguishable building silhouettes, real character movement, clear district names, legible day/night palettes, accessible controls, and at least one complete repeatable educational adventure. Test small screens and reduced motion; improve using real screen captures. Character art, sound design, and professional 3D graphics are separate work, not delivered yet.

## Stage 3 — Private account and social foundation (client staged; deployment blocked)
Closed-pilot client and updated schema are staged but not deployed. Verify backend ownership, restore database connectivity, review RLS and rate limiting, implement email verification/recovery, user IDs, consent-based friend requests, block/report/delete. Test two authorized accounts and an unrelated third account against unauthorized reads/writes. Do not ship fake accounts or claim online multiplayer. Local progress migration and privacy policy required.

## Release update control (staged, inactive by default)
An app-level mandatory update gate, installed Android version lookup, and official Play listing navigation are staged. See docs/lina-update-policy.md. The HTTPS policy endpoint must be owned and configured before first public distribution; never enforce an update until a compatible release is available to affected users. Offline checks use a bounded cache and never erase learning data. Play Core immediate update flow itself is not integrated; commercial store validation remains pending.

## Stage 4 — Monetization (proposal, no payments active)
Keep basic study and local city access free. Validate usefulness with testers before selecting subscription price; consider optional advanced learning services and cosmetic upgrades. Publish pricing/renewal/cancellation terms, integrate appropriate store billing and verify purchases server-side before activating premium. No ads or payments are implemented by this document. No revenue forecasts treated as guarantees.

Release evidence per revision: commit SHA, CI conclusion, APK artifact and hash, emulator screenshot evidence, known issues and manual acceptance result. Only call the release ready when the relevant gates are met.
