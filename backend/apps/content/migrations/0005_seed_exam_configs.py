"""Seed the two PO-approved exam configs (docs/LEGAL_REFERENCES.md, D-03).

Source: Cabinet of Ministers Resolution No. 408 of 31.05.2018, Annex 21,
items 24, 27, 28, 29, 31 (edition of 01.04.2026). Approved by the PO on
2026-12-11. No other category is configured.
"""

import datetime as dt

from django.db import migrations

LEGAL = "VM 408/2018, Annex 21, items 24, 27, 28, 29, 31 (ed. 01.04.2026)"

CONFIGS = [
    {"code": "theory_b", "license_category": "B", "min_correct": 18, "max_incorrect": 2},
    {"code": "theory_a1", "license_category": "A1", "min_correct": 16, "max_incorrect": 4},
]


def seed(apps, schema_editor):
    ExamConfig = apps.get_model("content", "ExamConfig")
    for c in CONFIGS:
        ExamConfig.objects.update_or_create(
            code=c["code"],
            version=1,
            defaults={
                **c,
                "question_count": 20,
                "time_limit_sec": 1500,
                "unanswered_counts_as_incorrect": True,
                "free_answer_order": True,
                "confirm_answer": False,  # optional per learner (item 29)
                "options_min": 2,
                "options_max": 5,
                "blueprint": None,  # no sourced topic blueprint yet
                "legal_reference": LEGAL,
                "effective_from": dt.date(2026, 4, 1),
                "status": "active",
            },
        )


def unseed(apps, schema_editor):
    apps.get_model("content", "ExamConfig").objects.filter(
        code__in=[c["code"] for c in CONFIGS], version=1
    ).delete()


class Migration(migrations.Migration):
    dependencies = [("content", "0004_exam_config")]
    operations = [migrations.RunPython(seed, unseed)]
