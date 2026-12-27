# PravaGO — Legal References

Status: **Phase 0, v0.2.** Sources were supplied by the Product Owner and **independently read on lex.uz on 2026-12-11** (National Database of Legislation, Uzbek Latin edition). Re-verify before every content release and at least monthly; amendments are frequent.

> Legislation is public law and may be cited and explained. **It is not a licence to copy any examination question bank.** The theory exam questions are approved by the Ministry of Internal Affairs (L2, item 20¹) and are not used by PravaGO unless a written licence exists (see `CONTENT_POLICY.md`).

## L1. Traffic rules (Yoʻl harakati qoidalari)

| Field | Value |
|---|---|
| Act | Resolution of the Cabinet of Ministers of the Republic of Uzbekistan No. 172 of 12.04.2022 "Yoʻl harakati qoidalarini tasdiqlash toʻgʻrisida"; the Rules are **Annex 1** |
| URL | https://lex.uz/docs/-5953883 |
| Entry into force | Resolution: 13.04.2022; new Rules applied from 01.05.2022 (item 2 of the resolution) |
| Initial publication | Qonunchilik maʼlumotlari milliy bazasi, 13.04.2022, No. 09/22/172/0298 |
| Amendments listed on lex.uz (as of 2026-12-11) | 21.07.2022 (09/22/393/0654); 05.04.2023 (09/23/140/0191); 22.08.2023 (09/23/406/0625); 17.07.2024 (09/24/429/0517); 11.10.2024 (09/24/658/0807); 05.12.2024 (09/24/805/1001); 05.12.2024 (09/24/806/1002); 15.04.2025 (09/25/224/0338); 24.07.2025 (09/25/458/0648); 22.10.2025 (09/25/662/0964); 29.11.2025 (09/25/750/1112); 01.04.2026 (09/26/125/0297); **30.10.2026 (09/26/596/1084) — latest seen** |
| Use in PravaGO | Knowledge base document `YHQ`; `knowledge_rule_document_version.version_label = "172/2022 as amended 30.10.2026"`. Every clause stored with its chapter/item number. |

## L2. Theory examination regulations

| Field | Value |
|---|---|
| Act | Resolution of the Cabinet of Ministers No. 408 of 31.05.2018 (on licensing of non-state driver training services), **Annex 21**: "Regulation on the procedure for conducting theory and practical examinations for a national driving licence by business entities — legal entities" (Nizom) |
| URL | https://lex.uz/uz/docs/-3765833 |
| Relevant part | Chapter 3, §1 "Nazariy imtihonni oʻtkazish tartibi", items 20–34 |
| Edition of item 31 | As amended by Resolution No. 125 of 30.03.2026 (Qonunchilik maʼlumotlari milliy bazasi, 01.04.2026, No. 09/26/125/0297) |

Facts taken from the text (Annex 21):

| Item | Content (paraphrased) | Product impact |
|---|---|---|
| 20¹ | Theory exam questions are approved by the Ministry of Internal Affairs. | We do not copy the official bank (CONTENT_POLICY). |
| 21, 24 | Test form; **20** electronic (animated) questions; each has **2–5** answer options, exactly **1** correct. | Simulator default; content validation 2–5 options, 1 correct. |
| 25 | Exam may be taken in **Uzbek, Russian, or Karakalpak** (in Karakalpakstan). | Karakalpak is not in our scope yet → open decision. |
| 27 | **25 minutes**; exam stops automatically when time expires. | `time_limit_sec = 1500`. |
| 28 | Candidate chooses the order of answering. | Simulator allows free navigation between questions. |
| 29 | Answer is confirmed by pressing the key a second time. | Optional "confirm answer" setting in simulator. |
| 30 | At the end, results per question and time spent are shown. | Results screen. |
| 31 | Pass if **≥ 18** correct within the time (**≥ 16 for category "A1"**); otherwise fail. | Unanswered questions count as not correct. Hence B: max 2 incorrect/unanswered; A1: max 4. |
| 31¹ | For persons whose driving right was revoked, after the penalty period: **50** questions, **45 min**, pass with **≥ 46** correct. | Separate, not-in-MVP "re-examination" config (open decision). |

**Stopping at the mistake limit** (items 20–34 re-read on lex.uz on 2026-12-28): the text has no rule that ends the exam after a number of mistakes. Read literally, it points the other way: the result is shown once all questions are answered or the time is up (item 30); the other stops are time (item 27) and prohibited help (item 32). The Product Owner reports that the real exam software stops at the third mistake, and the simulator follows this at their request. The outcome is the same as under item 31, because a pass is no longer possible at that point.

## L3. Amending act

| Field | Value |
|---|---|
| Act | Resolution of the Cabinet of Ministers No. 125 of 30.03.2026 "Yoʻl harakati qoidalarini buzganlik holatlari boʻyicha tegishli maʼmuriy choralar koʻrish tartibini takomillashtirish toʻgʻrisida" |
| URL | https://lex.uz/docs/-8107338 |
| Entry into force | 01.04.2026 |
| Relevance | Amends L2 (items 31, 31¹) and L1 (amendment of 01.04.2026). |

## Exam configurations derived (versioned, see `DATABASE_SCHEMA.md` `learning_exam_config`)

| Config code | Category | question_count | time_limit_sec | min_correct | max_incorrect (incl. unanswered) | Legal basis | Status |
|---|---|---|---|---|---|---|---|
| `theory_b_v1` | B | 20 | 1500 | 18 | 2 | L2 items 24, 27, 31 (ed. 01.04.2026) | **Approved by PO 2026-12-11; verified** |
| `theory_a1_v1` | A1 | 20 | 1500 | 16 | 4 | L2 items 24, 27, 31 (ed. 01.04.2026) | **Approved by PO 2026-12-11; verified** |
| — | A, C, D, BE, … | — | — | — | — | L2 item 31 sets 18 for every category except A1 | **Not configured.** PO instruction: do not apply one category's parameters to another. Each needs its own approved config before it is enabled. |
| — | re-examination (31¹) | 50 | 2700 | 46 | 4 | L2 item 31¹ | Not in MVP |

## Personal data (to verify with counsel)
- Law of the Republic of Uzbekistan "On Personal Data" (No. ZRU-547 of 02.07.2019) and its localization requirement — legal verification is pending (D-06).
- **Changed in March 2026** (Law ZRU-1125 of 26.03.2026, as reported by [beone-uz.com](https://beone-uz.com/new-requirements-for-localization-and-transfer-of-personal-data-in-uzbekistan); unofficial English text at [lex.uz](https://lex.uz/en/docs/4831939), read by machine summary on 2026-12-27): only biometric data, genetic data and data of telecom operators' users must be stored in Uzbekistan. Other personal data may be stored abroad if the country is on the Cabinet of Ministers' list, or under approved standard clauses, or under approved international standards. The list has 49 countries and territories according to [gazeta.uz](https://www.gazeta.uz/ru/2026/08/04/personal-data/) (4 Aug 2026), Germany, Finland and the Netherlands among them.
- **Effect on D-06:** hosting outside Uzbekistan may be allowed for PravaGO's data. Counsel must confirm before a server is bought; further transfer rules were reported as being drafted in [November 2026](https://www.spot.uz/ru/2026/11/25/personal-data) (not read).
- Minors: consent is given in writing (electronic form included) by a parent or guardian (Art. 21, same source). Database registration (Art. 20) has exemptions; counsel to confirm for PravaGO.
