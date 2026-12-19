# Khutwa Play release candidate

This patch is applied after `reborn-foundation/apply.py` over the exact successful 30.0 source artifact.

It removes the owner-only gateway UI from the learner build, changes the launcher label to `خطوة | Deutsch`, increments the package version to `40 / 30.0-rc1`, and enables release lint enforcement. It does not change lessons, audio, books, learner storage keys, or application ID.

The CI output is an unsigned release AAB until the owner's private upload key is configured outside source control. Publishing remains blocked on rights review, physical-device/accessibility testing, final privacy contact details, store declarations, and Play Console setup.
