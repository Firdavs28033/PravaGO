#!/usr/bin/env python3
"""Generate the [SYNTHETIC] development content set.

    python3 content/fixtures/synthetic/generate.py

Writes `questions.json` (format pravago-content-import/1) and `assets/*.svg`
next to this script. The output is deterministic, so re-running it produces
identical files.

Everything here is invented for development and UI testing only:
- every question stem, sign name and rule clause starts with "[SYNTHETIC]";
- the "rules" are placeholders, not Uzbek traffic law;
- the sign artwork is generic geometry labelled "SYN", not official signs.
Production and beta pack builds refuse this content (see pack_builder.py).

Uzbek Cyrillic text is produced by rule-based transliteration from Uzbek Latin
(the same helper the backend uses, duplicated here so the script has no
Django dependency).
"""

import hashlib
import json
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ASSETS = HERE / "assets"
M = "[SYNTHETIC] "
LICENSE = "SYNTHETIC-DEV"
SEED = 20261215

sys.path.insert(0, str(HERE.parents[2] / "backend"))
from apps.content.services.text import uz_latn_to_cyrl as cyr  # noqa: E402

# Topic slug -> (uz_latn, ru, colour, category)
TOPICS = [
    ("syn-signs", "Yoʻl belgilari", "Дорожные знаки", "#4F46E5", "b"),
    ("syn-markings", "Yoʻl chiziqlari", "Дорожная разметка", "#0EA5E9", "b"),
    ("syn-signals", "Svetofor ishoralari", "Сигналы светофора", "#EF4444", "b"),
    ("syn-intersections", "Chorrahalar", "Перекрёстки", "#7C3AED", "b"),
    ("syn-overtaking", "Quvib oʻtish", "Обгон", "#F59E0B", "b"),
    ("syn-stopping", "Toʻxtash va turish", "Остановка и стоянка", "#10B981", "b"),
    ("syn-speed", "Harakat tezligi", "Скорость движения", "#DB2777", "b"),
    ("syn-pedestrians", "Piyodalar oʻtish joylari", "Пешеходные переходы", "#059669", "b"),
    ("syn-first-aid", "Birinchi yordam", "Первая помощь", "#DC2626", "b"),
    ("syn-vehicle", "Texnik holat", "Техническое состояние", "#475569", "b"),
    ("syn-moto", "Mototsikl haydash", "Езда на мотоцикле", "#B45309", "a1"),
]

# Parallel word banks (uz_latn, ru). Combinations make each stem distinct.
SUBJECTS = [
    ("Yengil avtomobil haydovchisi", "Водитель легкового автомобиля"),
    ("Yangi haydovchi", "Начинающий водитель"),
    ("Kechki payt haydovchi", "Водитель в вечернее время"),
    ("Yomgʻirli kunda haydovchi", "Водитель в дождливый день"),
    ("Shahar koʻchasidagi haydovchi", "Водитель на городской улице"),
    ("Qishloq yoʻlidagi haydovchi", "Водитель на сельской дороге"),
    ("Yoʻlovchi tashiyotgan haydovchi", "Водитель, перевозящий пассажиров"),
]
SITUATIONS = [
    ("sintetik A vaziyatga duch keldi", "столкнулся с синтетической ситуацией A"),
    ("sintetik B belgisini koʻrdi", "увидел синтетический знак B"),
    ("sintetik C chizigʻiga yaqinlashdi", "приблизился к синтетической линии C"),
    ("sintetik D ishorasini koʻrdi", "увидел синтетический сигнал D"),
    ("sintetik E holatida harakatlanmoqda", "движется в синтетической ситуации E"),
]
ACTIONS = [
    ("Tezlikni kamaytirish", "Снизить скорость"),
    ("Toʻliq toʻxtash", "Полностью остановиться"),
    ("Harakatni davom ettirish", "Продолжить движение"),
    ("Chap boʻlakka oʻtish", "Перестроиться в левую полосу"),
    ("Ovozli ishora berish", "Подать звуковой сигнал"),
    ("Avariya chiroqlarini yoqish", "Включить аварийную сигнализацию"),
    ("Piyodalarni oʻtkazib yuborish", "Пропустить пешеходов"),
    ("Oʻng tomonga burilish", "Повернуть направо"),
]

SIGN_GROUPS = [
    ("warning", "Ogohlantiruvchi", "Предупреждающий", "triangle", "#EF4444"),
    ("priority", "Imtiyoz", "Приоритета", "diamond", "#F59E0B"),
    ("prohibitory", "Taqiqlovchi", "Запрещающий", "circle", "#EF4444"),
    ("mandatory", "Buyuruvchi", "Предписывающий", "disc", "#0EA5E9"),
    ("information", "Axborot", "Информационный", "square", "#4F46E5"),
    ("service", "Servis", "Сервиса", "rect", "#10B981"),
]


def _svg(body: str, w: int = 120, h: int = 120) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
        f'viewBox="0 0 {w} {h}">{body}</svg>\n'
    )


def sign_svg(shape: str, colour: str, label: str) -> str:
    text = (
        f'<text x="60" y="{72 if shape == "triangle" else 66}" font-family="Inter, sans-serif" '
        f'font-size="20" font-weight="700" text-anchor="middle" fill="#0F172A">{label}</text>'
    )
    if shape == "triangle":
        body = (
            f'<path d="M60 8 L114 108 H6 Z" fill="#FFFFFF" stroke="{colour}" '
            f'stroke-width="10" stroke-linejoin="round"/>'
        )
    elif shape == "diamond":
        body = (
            f'<path d="M60 6 L114 60 L60 114 L6 60 Z" fill="#FFFFFF" stroke="#0F172A" '
            f'stroke-width="3"/><path d="M60 22 L98 60 L60 98 L22 60 Z" fill="{colour}"/>'
        )
    elif shape == "circle":
        body = (
            f'<circle cx="60" cy="60" r="52" fill="#FFFFFF" stroke="{colour}" stroke-width="12"/>'
        )
    elif shape == "disc":
        body = f'<circle cx="60" cy="60" r="56" fill="{colour}"/>'
        text = text.replace('fill="#0F172A"', 'fill="#FFFFFF"')
    elif shape == "square":
        body = f'<rect x="8" y="8" width="104" height="104" rx="12" fill="{colour}"/>'
        text = text.replace('fill="#0F172A"', 'fill="#FFFFFF"')
    else:
        body = (
            f'<rect x="8" y="8" width="104" height="104" rx="12" fill="{colour}"/>'
            '<rect x="22" y="22" width="76" height="76" rx="8" fill="#FFFFFF"/>'
        )
    return _svg(body + text)


def scene_svg(colour: str, variant: int) -> str:
    """Abstract top-down road scene for a topic (original, synthetic art)."""
    rng = random.Random(f"{colour}-{variant}")  # noqa: S311 - deterministic art
    lanes = "".join(
        f'<rect x="{x}" y="96" width="24" height="6" rx="3" fill="#FFFFFF"/>'
        for x in range(10, 320, 40)
    )
    cars = "".join(
        f'<rect x="{rng.randint(20, 270)}" y="{y}" width="44" height="24" rx="8" fill="{c}"/>'
        for y, c in ((64, colour), (112, "#334155"))
    )
    marker = (
        f'<circle cx="{rng.randint(40, 280)}" cy="40" r="16" fill="{colour}" opacity="0.85"/>'
        '<text x="300" y="186" font-family="Inter, sans-serif" font-size="14" '
        'text-anchor="end" fill="#64748B">SYN</text>'
    )
    body = (
        '<rect width="320" height="200" rx="16" fill="#E2E8F0"/>'
        '<rect y="52" width="320" height="96" fill="#475569"/>' + lanes + cars + marker
    )
    return _svg(body, 320, 200)


def write_asset(name: str, svg: str, media: list, alt_latn: str, alt_ru: str) -> str:
    data = svg.encode()
    (ASSETS / name).write_bytes(data)
    key = f"syn/{name}"
    media.append(
        {
            "key": key,
            "kind": "svg",
            "file": f"assets/{name}",
            "sha256": hashlib.sha256(data).hexdigest(),
            "bytes": len(data),
            "license": LICENSE,
            "alt": {"uz_latn": M + alt_latn, "uz_cyrl": cyr(M + alt_latn), "ru": M + alt_ru},
        }
    )
    return key


def tri(latn: str, ru: str) -> dict:
    return {"uz_latn": latn, "uz_cyrl": cyr(latn), "ru": ru}


def main() -> None:
    ASSETS.mkdir(exist_ok=True)
    for old in ASSETS.glob("*.svg"):
        old.unlink()
    rng = random.Random(SEED)  # noqa: S311 - deterministic fixtures
    media: list[dict] = []

    clauses = []
    for i, (_slug, latn, ru, _c, _cat) in enumerate(TOPICS, start=1):
        for lang, text in (
            ("uz_latn", f"{M}{latn} boʻyicha namunaviy qoida {i}.1 (haqiqiy qonun emas)."),
            ("uz_cyrl", cyr(f"{M}{latn} boʻyicha namunaviy qoida {i}.1 (haqiqiy qonun emas).")),
            ("ru", f"{M}Условное правило {i}.1 по теме «{ru}» (не настоящий закон)."),
        ):
            clauses.append({"ref": f"{i}.1", "lang": lang, "text": text})

    scenes = {}
    for slug, latn, ru, colour, _cat in TOPICS:
        for v in range(2):
            scenes[(slug, v)] = write_asset(
                f"scene-{slug}-{v + 1}.svg",
                scene_svg(colour, v),
                media,
                f"{latn}: yoʻl sahnasi {v + 1}",
                f"{ru}: дорожная сцена {v + 1}",
            )

    questions = []
    by_topic: dict[str, list[str]] = {}
    per_topic = 20
    for t_index, (slug, latn, ru, _colour, _cat) in enumerate(TOPICS, start=1):
        combos = [(s, si) for s in range(len(SUBJECTS)) for si in range(len(SITUATIONS))]
        rng.shuffle(combos)
        for n in range(1, per_topic + 1):
            code = f"SYN-{t_index:02d}-{n:03d}"
            s_i, si_i = combos[n - 1]
            subj, sit = SUBJECTS[s_i], SITUATIONS[si_i]
            stem_latn = f"{M}{latn}, mashq {n}: {subj[0]} {sit[0]}. Qaysi harakat toʻgʻri?"
            stem_ru = f"{M}{ru}, упражнение {n}: {subj[1]} {sit[1]}. Какое действие верное?"
            n_opts = 2 + (n % 4)  # 2..5 options, as in the approved exam format
            picks = rng.sample(range(len(ACTIONS)), n_opts)
            correct_at = rng.randrange(n_opts)
            options = []
            for pos, a in enumerate(picks):
                opt = {"correct": pos == correct_at, "text": tri(*ACTIONS[a])}
                if pos != correct_at:
                    opt["why_incorrect"] = tri(
                        f"{M}Bu variant sintetik qoidaga mos kelmaydi.",
                        f"{M}Этот вариант не соответствует условному правилу.",
                    )
                options.append(opt)
            right = ACTIONS[picks[correct_at]]
            expl_latn = (
                f"{M}Namunaviy qoida {t_index}.1 ga koʻra bu vaziyatda "
                f"«{right[0]}» toʻgʻri deb belgilangan. Bu izoh faqat sinov uchun."
            )
            expl_ru = (
                f"{M}По условному правилу {t_index}.1 в этой ситуации верным считается "
                f"«{right[1]}». Пояснение только для тестирования."
            )
            q = {
                "code": code,
                "topic": slug,
                "difficulty": 1 + (n % 5),
                "rule_refs": [
                    {"document": "SYNTHETIC-RULES", "version": "dev-1", "clause": f"{t_index}.1"}
                ],
                "media": [scenes[(slug, n % 2)]] if n % 3 == 0 else [],
                "translations": {
                    "uz_latn": {
                        "stem": stem_latn,
                        "explanation": expl_latn,
                        "status": "human_reviewed",
                    },
                    "uz_cyrl": {
                        "stem": cyr(stem_latn),
                        "explanation": cyr(expl_latn),
                        "status": "human_reviewed",
                    },
                    "ru": {"stem": stem_ru, "explanation": expl_ru, "status": "human_reviewed"},
                },
                "options": options,
            }
            questions.append(q)
            by_topic.setdefault(slug, []).append(code)

    # Tickets: 10 B tickets of 20 questions (2 per B topic), 1 A1 ticket.
    b_topics = [t[0] for t in TOPICS if t[4] == "b"]
    tickets = []
    for k in range(10):
        codes = []
        for slug in b_topics:
            codes += [by_topic[slug][2 * k], by_topic[slug][2 * k + 1]]
        tickets.append(
            {
                "code": f"SYN-B-{k + 1:02d}",
                "name": tri(f"{M}Bilet {k + 1}", f"{M}Билет {k + 1}"),
                "kind": "exam_ticket",
                "category": "B",
                "questions": codes,
            }
        )
    a1_codes = by_topic["syn-moto"][:10] + [by_topic[s][19] for s in b_topics]
    tickets.append(
        {
            "code": "SYN-A1-01",
            "name": {
                "uz_latn": f"{M}A1 bilet 1",
                "uz_cyrl": f"{M}A1 билет 1",
                "ru": f"{M}Билет A1 № 1",
            },
            "kind": "exam_ticket",
            "category": "A1",
            "questions": a1_codes,
        }
    )

    signs = []
    for g_i, (group, g_latn, g_ru, shape, colour) in enumerate(SIGN_GROUPS, start=1):
        for k in range(1, 5):
            code = f"SYN-{g_i}.{k}"
            label = f"S{g_i}.{k}"
            key = write_asset(
                f"sign-{g_i}-{k}.svg",
                sign_svg(shape, colour, label),
                media,
                f"{g_latn} belgi namunasi {g_i}.{k}",
                f"Образец знака: {g_ru.lower()} {g_i}.{k}",
            )
            signs.append(
                {
                    "code": code,
                    "group": group,
                    "name": tri(
                        f"{M}{g_latn} belgi {g_i}.{k}",
                        f"{M}{g_ru} знак {g_i}.{k}",
                    ),
                    "description": tri(
                        f"{M}Bu belgi ishlab chiqish uchun chizilgan namuna. "
                        f"Haqiqiy belgilar va ularning maʼnosi tasdiqlangan manbadan olinadi.",
                        f"{M}Этот знак нарисован как образец для разработки. "
                        f"Настоящие знаки и их значения берутся из утверждённого источника.",
                    ),
                    "media": key,
                }
            )

    data = {
        "format": "pravago-content-import/1",
        "licenses": [
            {
                "code": LICENSE,
                "allows_commercial_use": True,
                "allows_modification": True,
                "note": "In-house synthetic development data; never shipped to production.",
            }
        ],
        "categories": [
            {
                "slug": "b",
                "name": {"uz_latn": "B toifa", "uz_cyrl": "B тоифа", "ru": "Категория B"},
                "sort_order": 1,
            },
            {
                "slug": "a1",
                "name": {"uz_latn": "A1 toifa", "uz_cyrl": "A1 тоифа", "ru": "Категория A1"},
                "sort_order": 2,
            },
        ],
        "topics": [
            {
                "slug": slug,
                "category": cat,
                "name": tri(latn, ru),
                "exam_weight": 0.1 if cat == "b" else 0,
                "sort_order": i,
            }
            for i, (slug, latn, ru, _c, cat) in enumerate(TOPICS, start=1)
        ],
        "rule_documents": [
            {
                "code": "SYNTHETIC-RULES",
                "title": "[SYNTHETIC] Placeholder rules for development",
                "versions": [
                    {
                        "label": "dev-1",
                        "effective_from": "2026-01-01",
                        "status": "active",
                        "clauses": clauses,
                    }
                ],
            }
        ],
        "source": {"kind": "synthetic", "name": "PravaGO synthetic fixtures", "license": LICENSE},
        "media": media,
        "questions": questions,
        "signs": signs,
        "tickets": tickets,
    }
    out = HERE / "questions.json"
    out.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(
        f"{len(questions)} questions, {len(TOPICS)} topics, {len(tickets)} tickets, "
        f"{len(signs)} signs, {len(media)} SVG assets -> {out.relative_to(HERE.parents[2])}"
    )


if __name__ == "__main__":
    main()
