# Khutwa 0.30: accounts-first activation

Status: prepared in source, not deployed. No project or production credentials connected at authoring time.

1. Connect the project owner's Supabase integration, identify a dedicated Khutwa staging project in their account (never assume that an unrelated existing project is the intended target). Review plan/region before provisioning paid resources.
2. Apply the five migrations in order to a new staging project. Do not execute supabase/tests/ci_auth_stub.sql on a hosted project. The stub is only for isolated CI. Run the CI database authorization checks first.
3. Enable verified email sign-in and configure the email OTP template with the verification token. Configure email delivery/SMTP and check delivery/rate limits. Use dedicated test accounts, not existing learner data. Never request a password, OTP or secret key in chat.
4. Add GitHub repository Actions variables KHUTWA_CLOUD_URL (exact https://<project-ref>.supabase.co, no trailing slash) and KHUTWA_CLOUD_PUBLIC_KEY (sb_publishable_...). These are public client settings only. The workflow rejects admin/secret keys. Do not expose a service role or management token in APK, logs, repo or chat.
5. Build 0.30 from cloud-ready with the variables. Test actual sign-in, save, read, restore, delete backup, two accounts on separate devices, and revision conflicts. Test airplane mode and expired sessions. Manual backup only; no silent sync. Deleting a cloud backup does not delete the account, its local history or any previously exported file.
6. The accounts-first migration revokes social table/function access for authenticated and anonymous clients. No public social APIs, chat, rooms, calls or broadcast until a separately reviewed migration enables a closed pilot, moderation and age-appropriate controls are operational, and actual security tests pass. Client flags alone are not a server gate.
7. Before commercial release: complete account deletion, data export, retention policy, verified SMTP, support, stable app signing and independent security review. Existing previews remain separate packages; local backup and restore remain available.

The new database workflow validates migration execution, account isolation, stale revision rejection, strict snapshot shape, cloud backup deletion, and server-side social shutdown using a disposable PostgreSQL database with a simulated auth.uid. It is not a substitute for testing real Supabase Auth, PostgREST, email, or a device.
