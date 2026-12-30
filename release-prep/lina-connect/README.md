# Lina Connect — private pilot backend proposal

Status: **not deployed, not an active app feature**. A connected Supabase project was discovered, but read-only SQL and schema listing timed out. Do not apply this SQL until the project's intended use and existing schema are confirmed. It uses new prefixed tables only, no account credentials or API secrets. This is a proposal under release-prep, not an applied migration.

## Intended first release
- Optional account, keep existing offline learning usable without registration.
- Email verification/password or email OTP, password recovery, explicit sign-out and account deletion.
- Configure Google, Apple, Microsoft and Facebook OAuth independently in their provider consoles and Supabase Auth; do not assume credentials or approvals. Email login supports ordinary email addresses regardless of provider. Add other providers only when justified. Use browser OAuth + PKCE, allowlisted app callback and verified app links, never collect social passwords.
- Separate opt-in adult-only private pilot: profile with language/level and display name only; invite by exact unique username or app-assigned 12-digit Lina ID (not a phone number), recipient accepts, text chat only. Public discovery, minors, audio/images, public posts and live rooms remain off until age-appropriate safety and operational moderation are in place.
- No email in public profiles, no location, no contact harvesting. Local study progress is not automatically uploaded.
- Server-authorized blocking, reporting, message rate limits and account deletion. Moderation reports need a server endpoint copying actual message data, a moderator queue and retention/deletion policy. The proposed report table is inaccessible to clients; therefore reporting is NOT implemented yet.
- Session storage via secure device storage; publishable key only on client. Secret/service-role key server-only. Realtime subscription must verify participant authorization and block state, and not leak blocked thread payloads. Do not enable Realtime until verified.

## Acceptance tests before enabling any online feature
Use isolated test project and separate verified users A, B, C; signed-out D. Check profiles cannot be read by unrelated users; email never exposed; only A can request on behalf of A; pending request allows no messages; only B accepts; C cannot read/write thread; A cannot impersonate B; blocked pair cannot read or send; no cross-account update of profile or friendship identity; repeated/reversed requests deduplicated; verify deletion, retention and RLS. Check concurrent request/block race, auth expiry, network loss, quota, spam and reporting, token revocation, callback hijacking and duplicate account linking. Run security advisors and device tests. Do not expose a public social screen until all required protections are implemented and reviewed.

## Source docs
https://supabase.com/docs/guides/database/postgres/row-level-security
https://supabase.com/docs/guides/auth/social-sign-in
https://supabase.com/docs/guides/auth/native-mobile-deep-linking

Exact-match friend lookup requires an authenticated, rate-limited server endpoint; return only minimal opted-in profile data; no public directory or bulk search. Random Lina ID uniqueness is database-enforced; retry collisions on profile creation. Keep the ID immutable and never treat it as a password. Neither discovery nor sign-in has been activated.
