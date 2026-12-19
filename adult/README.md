# خطوة · رسائل من برلين

Flutter client for Arabic-speaking adults learning German. The app opens with a message at the selected level. Tap the underlined phrase to get a translation, listen on the device, choose its meaning, build a reply, then complete a different sentence from memory. Each level has three illustrated scenes. Use the index to switch level or open the existing lessons, practice exams, simulations, voice sessions, review book, learning map, progress and references.

## Content and scope

The 18 scenes in lib/story_data.dart are authored practice material. Each record links to a vocabulary or grammar reference for a specific teaching point. The labels A1–C2 are instructional targets. The scenes are neither an official examination nor a complete syllabus. The old course archive remains supplemental. Review individual items with a qualified German educator before selling access. The shared illustration atlas in assets/berlin.webp was generated for this project. Noto typefaces are packaged with their license in the Android workflow.

The Goethe-Institut word list and Deutsch Online A1 grammar guide inform the entry scenes. IDS grammis covers declaratives, verb-final clauses, indirect speech and counterfactuals. The Council of Europe action-oriented approach informs the scenarios. The IES practice guide supports spacing and active retrieval. The exact day schedule of 1, 3, 7, 14, 30 is a product hypothesis. Only an unaided due recall lengthens it. Hints and errors move the next attempt to the next calendar day. Progress, text size, reading mode and speech rate live on the installation. Speech uses device services and may depend on installed languages, OS permissions and network access.

## Build and pilot

The Khutwa Adult Rebuild workflow stages adult/lib, adult/test, pubspec.yaml, assets/berlin.webp, Noto Sans Arabic, Noto Sans, Noto Serif and Material icons into a generated Flutter 3.29.3 project. Run flutter pub get, dart format lib test, flutter analyze --no-fatal-infos and flutter test --reporter expanded in that generated project. The workflow exports actual Flutter screen renders, a static web bundle and a test APK. The CI application ID changes per run and signing is temporary. Separate builds do not share progress automatically.

For a supervised pilot, let a learner complete the first conversation unaided. Check if they can reschedule a different meeting without a translation the next day. Record completion and voluntary return with consent. Use those outcomes to decide whether to produce paid packs for workplace or housing conversations. The app has no analytics, payments, commercial license, or entitlement service. Stable application ID, release signing, privacy and accessibility review, device tests and store billing are separate launch work.
