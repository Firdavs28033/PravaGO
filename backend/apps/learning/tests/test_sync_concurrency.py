"""Real concurrent batches from two devices against PostgreSQL."""

import threading

import pytest
from django.db import connection

from apps.learning.models import Attempt, SyncEvent
from conftest import attempt_event, authed, otp_login, post_sync


@pytest.mark.django_db(transaction=True)
def test_concurrent_overlapping_batches_ingest_each_event_once(content):
    from rest_framework.test import APIClient

    d1 = authed(otp_login(APIClient(), "+998977100000"))
    d2 = authed(otp_login(APIClient(), "+998977100000"))
    shared = [attempt_event(q) for q in content]
    own1 = [attempt_event(content[0], correct=False) for _ in range(20)]
    own2 = [attempt_event(content[1], correct=False) for _ in range(20)]
    results, errors = {}, []
    start = threading.Barrier(2)

    def run(name, client, events):
        try:
            start.wait()
            results[name] = post_sync(client, events).json()
        except Exception as exc:  # pragma: no cover - reported below
            errors.append(exc)
        finally:
            connection.close()

    t1 = threading.Thread(target=run, args=("d1", d1, shared + own1))
    t2 = threading.Thread(target=run, args=("d2", d2, own2 + shared))
    t1.start()
    t2.start()
    t1.join()
    t2.join()
    assert errors == []
    total = 3 + 20 + 20
    assert SyncEvent.objects.count() == Attempt.objects.count() == total
    accepted = results["d1"]["accepted"] + results["d2"]["accepted"]
    dups = results["d1"]["duplicates"] + results["d2"]["duplicates"]
    assert accepted == total and dups == 3
    seqs = sorted(SyncEvent.objects.values_list("user_seq", flat=True))
    assert seqs == list(range(1, total + 1))  # gap-free per-user cursor
