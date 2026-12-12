# Khutwa Studio — historical approved reference design

**Superseded for Reborn visual design:** see [Original by Design](khutwa-original-by-design.md). Retain this record for historical QA only. Artwork and poster rights are pending review; do not reuse as the Reborn brand source or treat approval as a license.

Source of truth: owner-approved poster (114519.png), not the earlier prototype. Reuse the same artwork and visual hierarchy; implement real Flutter widgets rather than screenshot backgrounds.

| Surface | Acceptance target |
| --- | --- |
| Welcome | Staircase/German flag mark, Khutwa wordmark, Berlin, Arabic introduction and green start action. Local profile setup follows. Do not show an account button until account service exists. |
| Learning path | Level and real progress on top, linked circular illustrated nodes, distinguish completed/current/available practice, visible first lessons without secondary panels. |
| Speaking | German sentence centered, translation toggle, audible example, functional microphone, transcript feedback and next action. No fabricated pronunciation score. |
| Conversation | Scene image, overlaid German prompt with playback, optional Arabic meaning, selectable replies and corrective feedback, retained conversation history. |
| Profile | Real level and name, progress, streak/lesson/point stats, earned and unearned medals. No illustrative statistics in production. |
| Shared | Arabic RTL except German text, emerald primary actions, pale blue-white background, navy text, gold medals, no excessive cards or stacked prototype styles. |

## Delivery gates
1. Dart analyzer and learning tests pass.
2. Real user journey: start, path, lesson, leave/reopen, review, dialogue, profile.
3. Signed internal APK produced by CI. Keep previous application IDs/data untouched.
4. Actual on-device screenshots compared to the approved reference; microphone permission, German voice and offline audio checked on a physical device.
5. Owner approval of visual fidelity before extending scope.

## Commercial gaps
The microphone uses device speech recognition, which may use a network service. It does not measure phoneme-level pronunciation. AI tutor, cloud accounts, actual store billing, exam alignment/content review, licensing review, release signing and privacy disclosures are separate work. Never represent an internal preview as a completed commercial product.
