"""Exam configs: seeded from verified sources, one per category, consistent."""

import pytest
from django.db import IntegrityError, transaction

from apps.content.models import ExamConfig

pytestmark = pytest.mark.django_db


def test_seeded_configs_match_legal_references():
    b = ExamConfig.objects.get(license_category="B", status="active")
    a1 = ExamConfig.objects.get(license_category="A1", status="active")
    assert (b.question_count, b.time_limit_sec, b.min_correct, b.max_incorrect) == (20, 1500, 18, 2)
    assert (a1.question_count, a1.time_limit_sec, a1.min_correct, a1.max_incorrect) == (
        20,
        1500,
        16,
        4,
    )
    for c in (b, a1):
        assert c.unanswered_counts_as_incorrect and c.free_answer_order
        assert "408" in c.legal_reference


def test_only_b_and_a1_are_configured():
    assert set(ExamConfig.objects.values_list("license_category", flat=True)) == {"B", "A1"}


def test_one_active_config_per_category():
    b = ExamConfig.objects.get(license_category="B")
    with pytest.raises(IntegrityError), transaction.atomic():
        ExamConfig.objects.create(
            code="theory_b",
            version=2,
            license_category="B",
            question_count=20,
            time_limit_sec=1500,
            min_correct=18,
            max_incorrect=2,
            legal_reference=b.legal_reference,
            effective_from=b.effective_from,
            status="active",
        )


def test_max_incorrect_must_match_question_count_minus_min_correct():
    with pytest.raises(IntegrityError), transaction.atomic():
        ExamConfig.objects.create(
            code="theory_x",
            version=1,
            license_category="X",
            question_count=20,
            time_limit_sec=1500,
            min_correct=18,
            max_incorrect=3,
            legal_reference="test",
            effective_from="2026-01-01",
        )
