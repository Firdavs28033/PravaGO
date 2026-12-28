# Rated duels

PO request 2026-12-28: a competitive, rated duel mode that works like online chess (find an opponent of a similar strength, play, the rating goes up or down). Only the mechanics are comparable; design, names and wording are our own. The PO asked for it ahead of Phase 7, where the Arena module was planned.

## 1. Rules
- Two learners get the same 10 questions in the same order and 5 minutes each. Each goes at their own pace.
- More correct answers win. With equal scores the faster player wins; less than 2 seconds apart, or both without a correct answer, is a draw.
- Unanswered questions count as not correct. Resigning against an opponent loses at once.
- Needs a Telegram account and a connection. The whole section, bots included, opens after signing in from Profil (`PRD.md` D-13). In builds without guest limits (dev) a guest still sees the sign-in page and can play a bot.
- Duel answers do not enter practice statistics, mistakes or the readiness estimate: answers given against the clock would distort them. After the duel every question can be reviewed with its explanation.

## 2. Finding an opponent
1. **Live.** Both are searching now: they start together after a 4 second countdown and see each other's score. The rating window starts at ±100 and grows by 30 per second of waiting.
2. **Someone else's open duel** (after 8 seconds of searching): another learner already played these questions alone. Their score stays hidden until the second player has finished. Window ±400, also growing.
3. **Play now** (offered after 12 seconds): the learner plays alone, and the seat stays free for 48 hours. If nobody takes it, the rating does not change. At most 5 such duels wait at a time.

This keeps the mode usable with few learners. Every opponent found by the search is a real person: there are no hidden computer players.

### 2.1 Bots
PO request 2026-12-28: a learner without an opponent can play a bot. "Bot bilan oʻynash" is in the lobby, on the sign-in and no-connection pages, and on the search screen next to "play now". A real opponent who turns up while the bot's level is being chosen comes first.

- The opponent is always shown as "Bot" with its level and a robot icon.
- Played entirely on the phone (`mobile/lib/features/arena/domain/bot_duel.dart`): no server or connection. The guest limits decide who may open it (§1). Same rules and clock as §1, with questions of the learner's category from the installed pack.
- **Never rated** and not kept in the history: the phone runs the duel, so its result cannot be trusted for a rating, and an easy bot would let anyone collect points.
- The bot's answers and times are drawn before the start, so the learner's play does not influence them. When the learner finishes first, the result comes at once.

| Level | Right answers | Time per question |
|---|---|---|
| Oson | 55 % | 14–26 s |
| Oʻrta | 75 % | 9–18 s |
| Qiyin | 92 % | 5–11 s |

The levels are our estimates, not measured from learners; they are the constants of `DuelBotLevel`.

A search counts as alive for 8 seconds after the last poll, so a closed app is never matched. The same two players can meet at most 5 times in 24 hours.

## 3. Questions
Drawn by the server at random from the questions that **both** phones have (`ContentPack.revisions`), so different pack versions can still meet if they share at least 10 questions. The phone shows them from its own signed pack. The pack must be registered on the server (`register_content_pack`), otherwise the app says that the question set does not fit the server.

## 4. Rating
Elo, start 1000, floor 100. `K` = 40 for the first 10 rated duels (shown as a preliminary rating), then 20. Table of the top 50 for players with at least 5 rated duels; equal ratings share a rank.

A finished duel is not rated when nobody answered, or when either player gave 5 or more correct answers in under 1.2 seconds each.

## 5. API
See `API_SPECIFICATION.md` §2.10. The app polls every 1.5 seconds while something can change. WebSockets were not needed: 40 small requests a minute per playing learner is far below the rate limit and needs no extra process. Revisit if the number of simultaneous duels makes polling expensive (not load-tested yet).

State for one player: `status` (`waiting`, `open`, `active`, `finished`, `expired`), `live`, `me`, `opponent` (scores are `null` while hidden), `question` (position and revision to answer now), `starts_in_ms` and `remaining_ms` (durations, so a wrong phone clock does no harm), `result`, `review`. While searching, a poll may return **another** duel's id: the app follows it.

## 6. Fair play
- The server picks questions, checks answers, runs the clock and moves ratings. The app sends only the tapped option.
- One answer per question; repeating the same one is harmless, changing it is refused.
- Leaving a solo run keeps its score, so a bad run cannot be thrown away. A learner can still leave after seeing only the first question.
- **Limit:** the right answers are in the phone's offline pack, so a modified app could look them up. The speed check catches only careless cheating. App attestation (Play Integrity, Phase 10) should come before any prizes are tied to the rating.

## 7. Privacy
Other players see only a generated nickname ("Chaqqon Lochin 4821"), the rating and the score, never the Telegram name or number. Nicknames cannot be typed, so there is nothing to moderate; a learner can draw another one. Account erasure removes the player, their answers and their open duels; opponents keep their own result against an unnamed player. The personal-data export includes duels.

## 8. Operation
- `python manage.py settle_duels` every 5 minutes (cron): finishes duels nobody is looking at. Lobby, search and table do the same for overdue duels, so a missed run is harmless.
- `python manage.py duel_dev_opponent [--accuracy 0.7] [--delay 8]`: a computer opponent to try duels with one phone. Refuses to run outside the development settings; its nickname says that it is a test opponent.
