# Question animations

After a learner answers a question, its picture can be replaced by a short animated scene that shows who goes first. Before the answer the original picture is shown. A question without an animation works exactly as before.

## Where things live
| What | Where |
|---|---|
| Scenes, notes, pictures of the vehicles | **Private content**, inside the signed content pack (schema 5). Never in this repository, a PR or CI artifacts |
| Source file for the pack | `animations.json`, format `pravago-animations/1`, kept with the private question bank |
| Reading and checking the file | `backend/apps/content/services/animations.py` |
| Packing | `build_content_pack --animations <animations.json>` (`docs/CONTENT_PACKS.md`) |
| Scene model and parser | `mobile/lib/features/practice/domain/scene.dart` |
| Drawing | `mobile/lib/features/practice/presentation/animation/` |
| Picture or animation | `mobile/lib/features/practice/presentation/widgets/question_visual.dart` |

## Matching
An animation belongs to a permanent question code (`QB-…`), never to a position in a file. `answer_key` is a hash of the Uzbek question text and its right answer: if either changes, the pack leaves the animation out and the command names it, because it could now show something wrong. Animations of questions that are not in the pack are skipped.

The PO's package has 103 animations. All 103 were matched to one question each, by text and picture, and the right answer was compared. 95 belong to the preview set of 1,205 questions. 8 belong to questions that are still held back (`QB-00035`, `00046`, `00056`, `00375`, `00495`, `00545`, `00595`, `00601`); they start to work when those questions enter a pack.

## Behaviour
- Any answer, right or wrong, starts the animation once. Pause, seek, replay, and a switch back to the original picture ("Asl rasm") are available. Scenes with several allowed directions have a chip for each.
- The next question stops and frees the previous scene. The scene pauses when the app is in the background.
- With "Reduced effects" or the system's reduced motion the scene waits for the play button.
- Exam: nothing moves during the exam. The animation is in the answer review after it.
- Watching or replaying never touches the score or the saved attempt.
- A scene that cannot be read, or whose picture is missing, is ignored and the original picture stays.
- Everything is read from the installed pack; no network is used.

## Why not a WebView
The package came with an HTML player. Its drawing was ported to a Flutter `CustomPainter`: no browser engine to start on a 2 GB phone, no script or navigation surface to secure, three languages and the app's own controls. Frames were compared with the original player (488 frames of all 103 scenes at 900×620): at most 0.12 % of the pixels of a frame differ clearly.

Performance: the static background is drawn once into an image, shadows are blurred once, vehicle pictures are decoded at display size (scene at most 1080 px wide), only the canvas repaints while playing.

## Limits
- Dev channel only: a pack with animations is marked `contains_unreviewed`. No instructor has checked the scenes; the Russian and Cyrillic notes are machine drafts.
- The origin of some vehicle and officer pictures must be cleared before a paid release (`CONTENT_POLICY.md`).
- Frame time on a real low-end phone has not been measured.
