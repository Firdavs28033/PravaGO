# Legal texts — DRAFTS

**Status: drafts for legal review. Not published, not in force, not shown in the app.** They were written by engineers from what the code actually does; they are not legal advice.

| Text | Oʻzbekcha | Русский |
|---|---|---|
| Privacy policy | [privacy-policy.uz.md](privacy-policy.uz.md) | [privacy-policy.ru.md](privacy-policy.ru.md) |
| Closed-beta terms | [beta-terms.uz.md](beta-terms.uz.md) | [beta-terms.ru.md](beta-terms.ru.md) |

## Before publishing (Gate G1)
1. Fill every `[…]` placeholder: operator's legal name and address, contact address, hosting country and provider, dates.
2. A lawyer in Uzbekistan reviews both languages against the Law "On Personal Data" (ZRU-547 with its 2026 amendments, see `../LEGAL_REFERENCES.md`) and confirms: the form of consent, database registration, hosting outside Uzbekistan, Telegram's and Google's role, minors.
3. The PO decides the age rule. The drafts say **18+ for the closed beta**, because the law asks for a parent's or guardian's consent for minors and the app has no such flow. Category A1 learners may be younger, so this must be revisited before the public release.
4. Publish at a stable HTTPS address, link it in Profil and on the sign-in screen, and in Google Play.

## Where each statement comes from
| Statement | Code |
|---|---|
| Account fields | `backend/apps/accounts/models.py` (`User`, `Device`) |
| Telegram identity and scopes | `backend/apps/accounts/telegram.py` |
| Answers, exams, plan, saved questions | `backend/apps/learning/models.py`, `services/sync.py` |
| Deletion after 7 days, anonymous record kept | `services/accounts.py::purge_due_accounts`, `ACCOUNT_DELETION_GRACE_DAYS` |
| IP addresses only as keyed hashes in the audit log; log redaction | `backend/apps/audit/models.py`, `config/logging.py` |
| Guest mode sends no learning data; content updates are anonymous requests | `mobile/lib/core/content/content_updater.dart`, `account/data/sync_service.dart` |
| No ads, analytics or AI services | no such dependency in `mobile/pubspec.yaml` |

If the code changes in one of these places, update the texts. AI features, push notifications, analytics, crash reports and payments are **not** covered and need a new version before they are switched on.
