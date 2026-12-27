# Content packs — how to build and verify

Implements ARCHITECTURE §4.3.1–4.3.2. Code: `backend/apps/content/services/`
(`importer.py`, `pack_builder.py`, `pack_verifier.py`, `signing.py`) and
`mobile/lib/core/content/`.

## Files of a pack
`<channel>/<pack_version>.sqlite` (read-only content DB, `PRAGMA user_version` = schema version),
`.manifest.json` (canonical JSON: sorted keys, no whitespace, UTF-8) and `.sig`
(base64 Ed25519 signature of the manifest bytes).

## Trust chain
Root key (offline) → signs a key certificate for a pack-signing key → that key
signs the manifest → the manifest carries the pack's SHA-256. The app embeds
root public keys per flavour (`AppConfig.contentRootKeys`). Only the dev root
exists; staging and production trust nothing until the offline key ceremony.

## Checks on the device (same order in Python and Dart)
certificate → certificate valid at `issued_at` → key not revoked → signature →
SHA-256 → channel → synthetic allowed → schema → unreviewed allowed → minimum app version → pack not
revoked → `pack_version` ≥ highest accepted (rollback floor in secure storage).
An expired pack stays usable offline and shows a banner. The installed pack is
re-verified on every launch. Both verifiers must agree on
`mobile/test/fixtures/pack_vectors.json` (regenerate with
`python manage.py make_pack_vectors --out ../mobile/test/fixtures/pack_vectors.json`).

## Contents (schema 5)
Schema 5 adds `animations` (scene and note in three languages, per question revision) and `animation_sprites` (their PNG pictures); see `docs/QUESTION_ANIMATIONS.md`. Both tables may be empty. The app and both verifiers accept schema 4 and 5, so the bundled dev pack 4 stays valid. **An app built before schema 5 refuses a schema 5 pack: update the app first.**

Schema 4 adds `questions.review`: `instructor` (approved by a reviewer in the CMS), `rules_text` (only compared with the text of the traffic rules) or `none`. The app shows it in the "Savol manbasi" sheet. The manifest gains `contains_unreviewed`.

Schema 3 adds `sources` (shown in the app as "Savol manbasi"), the rule document title in `rule_refs`, and the FTS5 table `search`. Titles and bodies are indexed as one Latin key made by `search_key()` from all three scripts; Dart `searchKey()` must give the same key (`python manage.py make_search_vectors` writes `mobile/test/fixtures/search_vectors.json`).

## Publishing an update without an app release
1. Build and sign the pack on the signing machine (below).
2. Copy the three files to the server under `CONTENT_PACK_ROOT/<channel>/`.
3. On a server that did not build it: `python manage.py register_content_pack <manifest.json> --root-key ID=PUBLIC_KEY`. It runs the full verification first.
4. The app asks at most once a day (start, resume) or from Profil. Packs up to 8 MB are downloaded silently, larger ones after a question, more than 64 MB never. A verified pack waits in `content/staged/` and is used from the next app start; if the app had no content it is used at once.

Staging and production still embed no root key, so they accept no pack until the key ceremony.

## Rebuilding the dev pack
Pack versions must keep increasing (devices refuse rollbacks). Current dev pack: version 4 (schema 4), root `root-dev-3`, key `cpk-dev-4` (the private half of `root-dev-2` was lost with its container). Version 5 is used by the private preview below, so the next bundled dev pack is 6 or higher.
Dev keys are throw-away and live in the git-ignored `.keys/dev/`. If they are
lost, create new ones and update the dev root key in `app_config.dart`.

```bash
cd backend
python ../content/fixtures/synthetic/generate.py           # deterministic fixtures
createdb pravago_pack                                       # scratch DB
export DATABASE_URL=postgres://…/pravago_pack DJANGO_SETTINGS_MODULE=config.settings.dev
python manage.py migrate
python manage.py content_keys --out ../.keys/dev --root-key-id root-dev-3 --key-id cpk-dev-N --valid-days 730 \
  --root-key-file ../.keys/dev/root-dev-3.key   # omit to create a new root
python manage.py import_content ../content/fixtures/synthetic/questions.json --publish-synthetic
python manage.py build_content_pack --channel dev --pack-version <next> --key-id cpk-dev-N \
  --key-file ../.keys/dev/cpk-dev-N.key --out /tmp/packs \
  --media-root ../content/fixtures/synthetic --expires-days 365
git rm ../mobile/assets/content/dev/*.*   # replace the old pack
cp /tmp/packs/dev/<next>.* ../mobile/assets/content/dev/   # then update AppConfig.bundledPackPath
```

The dev pack is bundled only in the dev flavour (`flavors: [dev]` in
`pubspec.yaml`); CI fails if the prod APK contains `assets/content/`.

## Private preview of real questions
`build_content_pack --channel dev --preview …` packs real questions **before** an instructor has reviewed them, so the PO can see them in the dev app. It does not publish anything and does not replace the review workflow.

- Included: the newest revision of every non-synthetic question whose `rules_check` is `confirmed`, and the tickets whose questions are all included. Machine-draft translations and missing alt text are accepted; an empty text, a broken answer key or an invalid licence stops the build.
- Dev channel only: enforced by the builder, a database constraint, both verifiers (`unreviewed_not_allowed`) and `AppConfig.allowsUnreviewedContent`.
- The app shows a permanent note: compared with the traffic rules, not checked by an instructor.
- **The repository and its CI artifacts are public. Never commit a preview pack, bundle it in an APK built by CI, or attach it to a PR.** Deliver it through a private server: `register_content_pack` on the PO's test server, then Profil → "Yangilanishni tekshirish" in the dev app.
- Importing the drafts again into an empty database gives the questions new ids, so progress made with an earlier preview is not carried over.

- `--animations <animations.json>` adds the animated explanations. Dev channel only; the pack is then marked `contains_unreviewed`. The command prints how many questions are animated and which animations were left out because the question changed.
- To keep the question ids (and the learner's progress), restore the database of the previous preview instead of importing again.

## Rules
- Production/beta builds refuse synthetic content (builder, DB constraint, verifier).
- Staging, beta and production refuse questions without an instructor review (same three places).
- Private keys are never stored in the database or Git.
- `pack_version` is strictly increasing per channel.
- gitleaks flags the manifest's `key_certificate` (public data) as a generic API key. After
  rebuilding the dev pack, verify the finding and add its fingerprint to `.gitleaksignore`.
