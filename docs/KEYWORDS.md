# Keywords ("Kalit soʻzlar")

Requested by the Product Owner on 2026-12-28: a section with keywords in an easy-to-remember form.

## What it is
- Oʻqish → Kalit soʻzlar: 53 memory cards in 7 topics (speed, distances, stopping, right of way, signals, manoeuvres, age/load/vehicle). A card has a short key ("70 · 60 · 30 · 20"), its meaning, a memory hook and the clause of the Traffic Rules.
- **Yodlash** (memorising): the learner sees the topic, recalls the key, opens the answer and says whether it was remembered. A forgotten card returns at the end of the run. A run contains the cards not memorised yet, or all of them when every card is memorised.
- Works offline. Uzbek Latin, Uzbek Cyrillic and Russian.

## Content
- File: `mobile/assets/keywords/keywords.json`, bundled with the app; an update needs a new app build. The cards are our own text, so they may be in this public repository. Nothing comes from the partner question bank or from competitors.
- Source: the text of resolution 172/2022, edition of 2026-10-30 (`LEGAL_REFERENCES.md` L1). On 2026-12-28 lex.uz listed no later amendment. The appearance of signs 3.27–3.30 (strokes) is not in the text; it is general knowledge of these signs.
- Status: compared with the rules text by AI, **not checked by an instructor**. Uzbek Cyrillic is a transliteration and Russian an AI draft; no person has reviewed them.
- `review` is `rules_text` until a qualified instructor approves the cards, then `instructor`. Builds that must not show unreviewed content (staging, production) hide the section until then (`keywordDeckProvider`).
- When the rules change, check every card that cites the changed clause and update `rules.edition`.

## Data
Ids of memorised cards are kept in the local key-value table (`keywords.known`). They are not synced, and they do not affect readiness or statistics. Profil → "Progressni tozalash" does not clear them: its confirmation lists what it erases, and keywords are not in that list.
