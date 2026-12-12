# Khutwa 1.0 — Alpha 1 redesign
This branch is an internal development preview, not a commercial release.
- Prioritize the next curriculum lesson and real daily goal above discovery.
- Group training, academy, and discovery actions. Preserve existing routes and local learning model.
- Extract dashboard presentation into dashboard_v1.dart; keep existing data and cloud API unchanged.
- Keep Lina as the existing deterministic guide; no claim of AI.
- Separate Android package from 0.30. Local data is not automatically migrated.
- Staging cloud configuration uses the existing public project endpoint and publishable key; no production launch.
Acceptance: existing regression suite plus 360px primary action test, real-device usability and accessibility, verified account OTP and stable signing. Further work: lesson design, visual asset system, architecture separation, AI integration, sync, privacy and commercial release gates.
