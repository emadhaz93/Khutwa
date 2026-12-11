# Khutwa cloud accounts — implementation candidate, not deployed

The stable app stays offline-first. This branch adds optional email OTP authentication and manual cloud backup/restore, using the existing validated v2 progress snapshot. No passwords or OTPs are stored. The access token is held only in memory on the account screen. No automatic upload or local overwrite occurs on login. The client is disabled unless an HTTPS Supabase project URL and sb_publishable_ key are supplied at build time.

## Deployment required (project owner or authorized administrator)
1. Create a project owned by Khutwa; enable email authentication, confirmations, and configure both confirmation and magic-link email templates to display {{ .Token }}. Configure custom SMTP, abuse protections, rate limits, and monitored delivery.
2. Apply supabase/migrations/202612110001_learning_backups.sql in a dedicated staging database first.
3. Build with --dart-define=KHUTWA_CLOUD_URL=https://PROJECT.supabase.co --dart-define=KHUTWA_CLOUD_PUBLIC_KEY=sb_publishable_... . Never embed service-role keys, privileged credentials, or SMTP passwords.
4. Verify INTERNET permission in the production Android manifest. Test real delivery, expired OTP, incorrect OTP, offline mode, logout, account recovery, authenticated user A vs B isolation, anonymous denial, concurrent updates, backup restore across two different phones, and large/malformed snapshots.
5. Finish secure persistent authentication and conflict-aware automatic synchronization only after staging verification. Provide account deletion and clear local-data behavior, retention policy, privacy disclosure and verified owner/support contact before enabling production accounts. Current implementation is manual backup only, not a full multi-user local profile system; use it with one learner per device. Full UI localization is pending.

References: https://supabase.com/docs/guides/auth/auth-email-passwordless ; https://supabase.com/docs/guides/database/postgres/row-level-security ; https://supabase.com/docs/guides/auth/auth-smtp .
