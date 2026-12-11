# Khutwa | Google Play release handoff — candidate, NOT approved

## Store listing (Arabic, only existing functionality)
Name: خطوة – تعلم الألمانية
Short description: تعلم الألمانية بالعربية مع دروس ومحادثات ومراجعة تفاعلية.
Full description:
تعلّم الألمانية خطوة بخطوة، من A1 إلى C2، عبر دروس عربية الشرح وأمثلة ألمانية وتمارين تفاعلية. استكشف مستويات المنهج وتدرّب على الكلمات والقواعد، واستمع إلى حوارات مسجلة وجرّب مواقف الحياة اليومية. راجع أخطاءك وفق مواعيد تكرار، واحفظ تقدمك ومسوداتك على الجهاز. استخدم مختبر القراءة والكتابة وقارن إجاباتك بالنماذج. يساعدك اختبار استرشادي وخطة يومية على اختيار نقطة البداية، ولا يمثل الاختبار شهادة رسمية. يتطلب تدريب النطق خدمة التعرف على الكلام وإذن الميكروفون في جهازك، وقد يحتاج اتصالًا. لا يدّعي التطبيق تصحيحًا آليًا معتمدًا للنطق أو الكتابة، أو مدرسًا ذكيًا مفتوحًا.

Category: Education. Initial release: free, no ads or in-app purchases currently implemented. Adult/general language learner audience; actual age targeting and content rating must be completed truthfully by publisher.
Package proposed for first publication: app.khutwa.learn (confirm no existing Play listing or conflicting ownership). Internal previews use separate package IDs.
Version candidate: 1.0.0 / 100; this is a candidate number, not evidence of release readiness.

## Store and signing gates
- Google Play Console developer account under actual owner, identity verification and acceptance of agreements.
- Configure protected GitHub Actions secrets KHUTWA_PLAY_KEYSTORE_B64, KHUTWA_PLAY_KEYSTORE_PASSWORD, KHUTWA_PLAY_KEY_ALIAS, KHUTWA_PLAY_KEY_PASSWORD. Use owner's dedicated upload key. Never commit or send private key/password in chat. Enable Play App Signing in Play Console.
- Run .github/workflows/khutwa-play.yml on flutter-studio. Only signed candidate AAB is eligible for upload. Unsigned technical candidate is explicitly not for upload.
- API 36 target, bundletool validation, 16 KB bundle/native ELF alignment checks are implemented but must actually pass. Verify on 16 KB and normal Android devices, fresh install and upgrade via Play internal testing.
- Review Play-generated APKs, device permissions, audio, learning persistence, Arabic layout, accessibility, stability.
- New personal accounts created after 2023-11-13 must have at least 12 testers continuously opted in to closed test for at least 14 days before applying for production access. Follow actual Play Console account requirements.
- Produce listing icon 512x512, feature graphic 1024x500, genuine phone screenshots of validated release. Review asset ownership and learning content rights before distributing.
- Public privacy policy URL must be provided by owner and match actual app behavior; developer identity/contact details required. Complete Data Safety after checking dependency and device speech-service behavior, not based on a guessed no-data declaration.
- Complete content rating, target audience, app access, ads declaration and applicable legal declarations.
- No AI coach, subscription, certified exam, phoneme scoring, or official CEFR certification may be advertised as currently available.
- Do not submit until owner has approved release, license review, educator review and real-device QA. Source curriculum import currently depends on a retained GitHub Actions artifact; archive and license it before long-term release maintenance.

## Privacy policy draft — not ready for public posting until owner fields and behavior verified
App: خطوة – تعلم الألمانية
Publisher: [actual legal developer name]
Support/privacy contact: [actual verified email]
Effective date: [publication date]

The current offline-first app stores a chosen name, level, learning activity, exercise results, favorites and writing drafts in local app storage. It does not require account registration. Speech practice is optional: device speech recognition may process microphone audio using a third-party system service, which may send audio to that service's servers depending on device and provider configuration. The app does not itself save recordings. The text-to-speech service may also use the device's installed provider. Review that provider's privacy terms. No proprietary analytics, advertising, payment or cloud account backend is implemented in this candidate. The publisher must verify actual SDK behavior before making data safety claims.

Users can deny or revoke microphone permissions and continue using non-speech lessons. Users may export a private unencrypted progress code, which may include their name, activity and drafts. They control where it is stored and shared. Clearing app storage deletes local progress; OS backup/restore and copies exported by the user may retain data separately. Contact publisher at the verified privacy address above with questions. Review and update the policy before adding any new data processing.

## References
https://support.google.com/googleplay/android-developer/answer/11926878
https://developer.android.com/guide/practices/page-sizes
https://support.google.com/googleplay/android-developer/answer/14151465
https://support.google.com/googleplay/android-developer/answer/9859348
https://support.google.com/googleplay/android-developer/answer/10144311
