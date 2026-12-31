# Khutwa Lina — mandatory Android update policy
Status: staged app-level gate; not deployed and not enabled in default preview or validation builds.

Before the first public free release, choose the owner-approved permanent Play package ID, keep the same signing lineage, and configure a stable HTTPS endpoint under project control. The first release MUST include the endpoint at build time; otherwise older copies cannot later receive this policy. The build script reads LINA_UPDATE_POLICY_URL from the build environment. Do not distribute a preview package as the commercial package.

Example JSON (not a live endpoint):
```json
{"schema":1,"package_id":"app.khutwa.lina","min_supported_version_code":1,"latest_version_code":1,"available_to_all":true}
```

Use actual numeric Android versionCode, not versionName. The phone reads its installed package and code from Android. The gate checks startup and resume; a valid policy below installed support blocks the whole application UI and opens the official store listing for the installed package. It does not install silently or delete user data. The screen can recheck after a policy rollback. HTTPS is required; no redirect or arbitrary store destination is accepted.

Release sequence: upload signed release, validate compatible devices and country eligibility, wait for complete rollout and confirm actual download availability, then raise min_supported_version_code to that release. Keep latest_version_code accurate. Never set a minimum higher than latest; do not force during staged rollout. If trouble occurs, lower the minimum immediately via the endpoint. Never use an update screen to misrepresent free versus paid entitlement. Publish clear pricing/terms before offering paid features; implement subscription entitlement on the server independently of updates.

Offline policy: network fetch is bounded; the last valid matching decision is cached for 24 hours. Without a fresh valid policy or matching cache, the app allows offline learning. A user who stays offline, changes device storage, or has a modified client can evade client-only enforcement. This is intentional availability protection, not a tamperproof gate. For future online features, independently reject unsupported client versions and verify entitlements on the server; a version header alone is not trusted security. A strict always-online gate would conflict with the current offline learning promise.

Outstanding: deploy the actual HTTPS endpoint with owner-only write permissions; configure commercial build and verify release signing/package identity; test across two published internal Play track versions (upgrade without deleting progress), staged rollout and offline/expired cache, server rollback, store-not-installed case, and backend version handling. Do not mark mandatory updates live before these checks. Play Core immediate in-app update is not integrated; current button opens Google Play.
