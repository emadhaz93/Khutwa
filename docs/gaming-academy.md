# Khutwa Gaming Academy — approved product direction

Decision: build curriculum-linked thinking games before a comprehensive visual redesign. Keep offline learning intact; cloud accounts are an independent integration requiring a deployed server and security validation.

## Game roadmap

| Game | Learning goal | Interaction | Level / content | Status |
|---|---|---|---|---|
| Word bridge | Recall meaning | Match German and Arabic | A1–C2 lexicon | Implemented |
| German ear | Listening recognition | Hear a word, choose its meaning | A1–C2 lexicon, device TTS | Implemented |
| Word memory | Paired retrieval | Reveal concealed cards and match pairs | A1–C2 lexicon | Implemented in 0.20 |
| Sentence engineer | Word order | Assemble shuffled curriculum tokens | Levels with suitable order exercises | Implemented in 0.20 |
| Fill the gap | Vocabulary and grammar | Complete an unambiguous sentence | A1–C2, reviewed prompts | Next |
| Missing letters | Spelling | Complete or assemble a word from letters | Begin A1–A2; extend by validated vocabulary | Next |
| Word sorter | Semantic and grammatical categorization | Group words by explicit verified categories | A1–C2 | Next |
| Speed challenge | Retrieval fluency | Optional timed practice with untimed accessible alternative | Eligible practiced material | Planned |
| Interactive stories | Practical comprehension | Choices affect consequences and ending | Six authored stories A1–C2 | Implemented in 0.19 |
| Dialogue builder | Conversation sequencing | Arrange turns into a coherent exchange | Authored and validated exchanges | Planned |

## Learning integration

- Use selected target language and level; the initial full implementation is German with Arabic explanations.
- Prioritize due reviews, recently studied material, and mistakes when a suitable exercise exists. Otherwise choose curriculum material from the active level and clearly identify it.
- Do not claim improved memory or proficiency without evidence. Treat practice as reinforcement, not certified placement.
- Provide contextual feedback from the authored lesson. Do not pretend that Lina generates AI responses.
- Offer accessible untimed play, reduced-motion support, audio alternatives, and no penalties for taking breaks.
- Record game results separately from curriculum mastery and spaced repetition unless an explicitly validated learning rule is implemented. Award mastery XP only for meaningful completion without repeat farming.
- Include progress export and restore compatibility; later connect to authenticated cloud backup only after real server validation.
- Test content validity, scoring, persistence, navigation, offline behavior, and Android installation. Preserve the last passing APK before subsequent builds.
- After the main learning systems stabilize, unify the home, games, map, stories, lesson experience and profile in a comprehensive design pass.

## Build baseline

0.19 story release: run 48802401415, successful.
0.20 game-lab preview: run 48803642093, successful. Includes all 0.19 stories plus the two new games. The game-lab branch is the latest validated development baseline; the original main branch is untouched.
