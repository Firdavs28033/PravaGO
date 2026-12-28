"""Duels through the API with real PostgreSQL. The clock is moved by hand."""

import threading
import uuid
from datetime import timedelta
from io import StringIO

import pytest
from django.core.cache import cache
from django.core.management import CommandError, call_command
from django.db import connection
from django.utils import timezone

from apps.accounts.models import User, UserStatus
from apps.accounts.services import accounts
from apps.arena.management.commands import duel_dev_opponent
from apps.arena.models import ArenaPlayer, Duel, DuelAnswer, DuelParticipant
from apps.arena.services import duels
from apps.content.models import AnswerOption, ContentPack, QuestionRevision, SigningKey

URL = "/api/v1/arena"


class Clock:
    def __init__(self):
        self.value = timezone.now()

    def __call__(self):
        return self.value

    def forward(self, seconds: float):
        self.value += timedelta(seconds=seconds)


@pytest.fixture
def clock(monkeypatch):
    c = Clock()
    monkeypatch.setattr(duels, "now", c)
    return c


def make_pack(version: int, revisions) -> ContentPack:
    at = timezone.now()
    key, _ = SigningKey.objects.get_or_create(
        key_id="k1",
        defaults={
            "public_key": "x",
            "key_certificate": "x",
            "status": "active",
            "valid_from": at,
            "valid_until": at + timedelta(days=90),
        },
    )
    pack = ContentPack.objects.create(
        channel="dev",
        pack_version=version,
        schema_version=5,
        sha256="0" * 64,
        size_bytes=1,
        signing_key=key,
        manifest="{}",
        signature="x",
        minimum_app_version="0.1.0",
        issued_at=at,
        expires_at=at + timedelta(days=90),
        storage_key=f"packs/dev/{version}.sqlite",
        contains_synthetic=True,
        status="published",
    )
    pack.revisions.set(revisions)
    return pack


@pytest.fixture
def pack(db, tmp_path):
    from apps.content.services import importer
    from apps.content.tests.conftest import NOW, SVG, make_payload

    (tmp_path / "img-1.svg").write_bytes(SVG)
    author, reviewer = importer.system_users()
    importer.import_data(
        make_payload(n_questions=25),
        author=author,
        reviewer=reviewer,
        media_root=tmp_path,
        publish_synthetic=True,
        today=NOW.date(),
    )
    return make_pack(1, QuestionRevision.objects.all())


class Player:
    def __init__(self, client, pack_version=1):
        self.http = client
        self.pack_version = pack_version
        self.duel = None
        self.user = None

    def _keep(self, r, status=200):
        assert r.status_code == status, r.content
        self.state = r.json()
        self.duel = self.state["id"]
        return self.state

    def search(self):
        body = {"channel": "dev", "pack_version": self.pack_version}
        return self._keep(self.http.post(f"{URL}/duels", body, format="json"))

    def poll(self):
        return self._keep(self.http.get(f"{URL}/duels/{self.duel}"))

    def start(self):
        return self._keep(self.http.post(f"{URL}/duels/{self.duel}/start"))

    def resign(self):
        return self.http.post(f"{URL}/duels/{self.duel}/resign")

    def send(self, position, option_id):
        return self.http.post(
            f"{URL}/duels/{self.duel}/answers",
            {"position": position, "option_id": str(option_id)},
            format="json",
        )

    def option(self, correct=True):
        rev = self.state["question"]["revision_id"]
        return AnswerOption.objects.filter(revision_id=rev, is_correct=correct).first().pk

    def answer(self, correct=True):
        q = self.state["question"]
        return self._keep(self.send(q["position"], self.option(correct)))

    def play(self, clock, right, seconds=5.0):
        """Plays every question; the first ``right`` ones correctly."""
        self.poll()
        for i in range(duels.QUESTIONS):
            clock.forward(seconds)
            self.answer(i < right)
        return self.state

    def lobby(self):
        r = self.http.get(f"{URL}/me")
        assert r.status_code == 200
        return r.json()


@pytest.fixture
def make_player(make_learner):
    def _make(rating=None, pack_version=1):
        client, _ = make_learner()
        user = User.objects.order_by("-date_joined").first()
        p = Player(client, pack_version)
        p.user = user
        player = duels.player_for(user)
        if rating is not None:
            player.rating = rating
            player.save()
        return p

    return _make


@pytest.fixture
def match(pack, clock, make_player):
    """Two players in a live duel, countdown over."""
    a, b = make_player(), make_player()
    assert a.search()["status"] == "waiting"
    assert b.search()["status"] == "active"
    clock.forward(4)
    a.poll()
    b.poll()
    return a, b


# --- matchmaking -----------------------------------------------------------


def test_two_searching_players_meet_and_get_the_same_questions(pack, clock, make_player):
    a, b = make_player(), make_player()
    first = a.search()
    assert first["status"] == "waiting" and first["opponent"] is None and first["question"] is None
    second = b.search()
    assert second["id"] == first["id"] and second["live"] is True
    assert second["starts_in_ms"] == 4000 and second["remaining_ms"] == 300_000
    seen = a.poll()
    assert seen["status"] == "active"
    assert seen["question"] == second["question"]
    assert seen["opponent"]["nickname"] == b.lobby()["nickname"]
    revisions = Duel.objects.get().questions.values_list("revision_id", flat=True)
    assert len(set(revisions)) == duels.QUESTIONS


def test_a_closed_app_is_not_matched(pack, clock, make_player):
    a, b = make_player(), make_player()
    a.search()
    clock.forward(9)
    assert b.search()["status"] == "waiting"


def test_ratings_far_apart_meet_only_after_waiting(pack, clock, make_player):
    a, b = make_player(1000), make_player(1350)
    a.search()
    assert b.search()["status"] == "waiting"
    for _ in range(3):
        clock.forward(3)
        a.poll()
        if a.state["status"] == "active":
            break
        b.poll()
    assert a.state["status"] == "active"  # window 100 + 30 * 9 s
    assert b.poll()["status"] == "active"
    # Whoever was found keeps their id; the other search was dropped.
    assert Duel.objects.count() == 1


def test_closest_rating_wins(pack, clock, make_player):
    far, near, me = make_player(1090), make_player(980), make_player(1000)
    far.search()
    clock.forward(1)
    # 110 apart: `near` cannot take `far`'s seat yet.
    Duel.objects.update(created_at=clock())
    near.search()
    me.search()
    assert me.duel == near.duel


def test_searching_again_returns_the_duel_in_progress(match):
    a, _ = match
    running = a.duel
    assert a.search()["id"] == running
    assert a.lobby()["current_duel"] == running


def test_unknown_or_too_small_pack_is_refused(pack, make_player):
    a = make_player(pack_version=99)
    r = a.http.post(f"{URL}/duels", {"channel": "dev", "pack_version": 99}, format="json")
    assert (r.status_code, r.json()["code"]) == (409, "content_not_supported")
    make_pack(2, QuestionRevision.objects.all()[:9])
    r = a.http.post(f"{URL}/duels", {"channel": "dev", "pack_version": 2}, format="json")
    assert r.status_code == 409


def test_different_packs_play_only_shared_questions(pack, clock, make_player):
    shared = set(QuestionRevision.objects.values_list("pk", flat=True)[:12])
    make_pack(2, QuestionRevision.objects.filter(pk__in=shared))
    a, b = make_player(), make_player(pack_version=2)
    a.search()
    assert b.search()["status"] == "active"
    drawn = set(Duel.objects.get().questions.values_list("revision_id", flat=True))
    assert drawn <= shared


def test_packs_without_enough_shared_questions_do_not_meet(pack, clock, make_player):
    ids = list(QuestionRevision.objects.values_list("pk", flat=True))
    make_pack(2, QuestionRevision.objects.filter(pk__in=ids[:12]))
    make_pack(3, QuestionRevision.objects.filter(pk__in=ids[12:]))
    a, b = make_player(pack_version=2), make_player(pack_version=3)
    a.search()
    assert b.search()["status"] == "waiting"


def test_same_pair_is_limited_per_day(pack, clock, make_player):
    a, b = make_player(), make_player()
    for _ in range(duels.MAX_PAIR_PER_DAY):
        a.search()
        assert b.search()["status"] == "active"
        assert a.resign().status_code == 200
    a.search()
    assert b.search()["status"] == "waiting"


@pytest.mark.django_db(transaction=True)
def test_simultaneous_searches_never_share_a_seat(pack, make_player):
    players = [make_player() for _ in range(6)]
    errors = []

    def run(p):
        try:
            duels.search(p.user, pack)
        except Exception as e:  # reported below
            errors.append(e)
        finally:
            connection.close()

    threads = [threading.Thread(target=run, args=(p,)) for p in players]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    assert not errors
    assert Duel.objects.filter(status="active").count() == 3
    assert DuelParticipant.objects.count() == 6


# --- play and scoring ------------------------------------------------------


def test_more_correct_answers_win_and_ratings_move(match, clock):
    a, b = match
    for _ in range(duels.QUESTIONS):
        clock.forward(5)
        a.answer(True)
        b.answer(False)
    assert a.state["status"] == "active"  # b had not finished at that moment
    s = a.poll()
    assert s["status"] == "finished"
    assert s["result"] == {
        "outcome": "win",
        "rated": True,
        "unrated_reason": "",
        "rating_before": 1000,
        "rating_after": 1020,
    }
    assert b.poll()["result"]["rating_after"] == 980
    assert len(s["review"]) == duels.QUESTIONS and all(r["is_correct"] for r in s["review"])
    me = a.lobby()
    assert (me["rating"], me["wins"], me["games"], me["provisional"]) == (1020, 1, 1, True)


def test_equal_scores_are_decided_by_time(match, clock):
    a, b = match
    a.play(clock, right=7, seconds=5)
    b.play(clock, right=7, seconds=6)
    assert b.state["result"]["outcome"] == "loss"
    assert a.poll()["result"]["outcome"] == "win"


def test_equal_scores_and_time_are_a_draw(match, clock):
    a, b = match
    for _ in range(duels.QUESTIONS):
        clock.forward(5)
        a.answer(True)
        b.answer(True)
    assert a.poll()["result"]["outcome"] == "draw"
    assert a.state["result"]["rating_after"] == 1000
    assert b.lobby()["draws"] == 1


def test_live_scores_are_visible_to_the_opponent(match, clock):
    a, b = match
    clock.forward(5)
    a.answer(True)
    assert (b.poll()["opponent"]["answered"], b.state["opponent"]["correct"]) == (1, 1)


def test_running_out_of_time_ends_the_run_with_the_score_so_far(match, clock):
    a, b = match
    clock.forward(5)
    a.answer(True)
    clock.forward(300)
    s = b.poll()
    assert s["status"] == "finished" and s["result"]["outcome"] == "loss"
    assert a.poll()["me"]["time_ms"] == 300_000
    # A late answer changes nothing.
    q = Duel.objects.get().questions.get(position=1)
    option = AnswerOption.objects.filter(revision=q.revision, is_correct=True).get()
    r = a.send(1, option.pk)
    assert r.status_code == 200 and r.json()["me"]["correct"] == 1


def test_nobody_played_is_not_rated(match, clock):
    a, _ = match
    clock.forward(301)
    s = a.poll()
    assert s["result"]["rated"] is False and s["result"]["unrated_reason"] == "not_played"
    assert a.lobby()["games"] == 0


def test_resigning_loses_at_once(match, clock):
    a, b = match
    clock.forward(5)
    a.answer(True)
    assert a.resign().json()["result"]["outcome"] == "loss"
    s = b.poll()
    assert s["result"]["outcome"] == "win" and s["opponent"]["resigned"] is True


def test_impossibly_fast_answers_are_not_rated(match, clock):
    a, b = match
    a.play(clock, right=10, seconds=0.5)
    b.play(clock, right=3)
    assert b.state["result"]["unrated_reason"] == "suspicious"
    assert a.lobby()["rating"] == b.lobby()["rating"] == 1000


def test_answers_are_checked(match, clock):
    a, _ = match
    clock.forward(5)
    right, wrong = a.option(True), a.option(False)
    assert a.send(1, right).json()["code"] == "wrong_position"
    assert a.send(0, uuid.uuid4()).status_code == 400
    assert a.send(0, right).status_code == 200
    again = a.send(0, right)  # lost response: same answer, same state
    assert again.status_code == 200 and again.json()["me"]["answered"] == 1
    assert a.send(0, wrong).json()["code"] == "already_answered"
    assert DuelAnswer.objects.count() == 1


def test_no_answers_before_the_countdown_ends(pack, clock, make_player):
    a, b = make_player(), make_player()
    a.search()
    b.search()
    r = b.send(0, b.option())
    assert (r.status_code, r.json()["code"]) == (409, "not_started")


def test_client_scores_are_refused(match):
    a, _ = match
    body = {"position": 0, "option_id": str(a.option()), "is_correct": True}
    r = a.http.post(f"{URL}/duels/{a.duel}/answers", body, format="json")
    assert r.status_code == 400


def test_strangers_cannot_see_or_touch_a_duel(match, make_player):
    a, _ = match
    c = make_player()
    c.duel = a.duel
    assert c.http.get(f"{URL}/duels/{a.duel}").status_code == 404
    assert c.send(0, a.option()).status_code == 404
    assert c.resign().status_code == 404
    assert c.http.post(f"{URL}/duels/{a.duel}/start").status_code == 404


# --- duels without a live opponent ------------------------------------------


@pytest.fixture
def left_open(pack, clock, make_player):
    """`a` played alone and got 6 right; the seat is still free."""
    a = make_player()
    a.search()
    assert a.start()["status"] == "open"
    clock.forward(4)
    a.play(clock, right=6)
    assert a.state["me"]["finished"] and a.state["result"] is None
    return a


def test_open_duel_is_finished_by_a_later_opponent(left_open, clock, make_player):
    a = left_open
    clock.forward(3600)
    b = make_player()
    assert b.search()["status"] == "waiting"  # looks for a live opponent first
    clock.forward(8)
    s = b.poll()
    assert s["id"] == a.duel and s["live"] is False
    assert s["opponent"]["finished"] is True
    assert s["opponent"]["correct"] is None  # hidden until b is done
    clock.forward(4)
    b.play(clock, right=8)
    assert b.state["result"]["outcome"] == "win" and b.state["opponent"]["correct"] == 6
    assert a.poll()["result"]["outcome"] == "loss"
    assert a.lobby()["losses"] == 1


def test_a_player_never_meets_their_own_open_duel(left_open, clock):
    a = left_open
    old = a.duel
    a.search()
    clock.forward(8)
    assert a.poll()["status"] == "waiting" and a.duel != old


def test_open_duel_expires_without_rating_change(left_open, clock):
    a = left_open
    clock.forward(48 * 3600)
    out = StringIO()
    call_command("settle_duels", stdout=out)
    assert "1 duels" in out.getvalue()
    assert a.poll()["status"] == "expired"
    assert a.lobby()["games"] == 0


def test_a_bad_solo_run_cannot_be_thrown_away(pack, clock, make_player):
    a, b = make_player(), make_player()
    a.search()
    a.start()
    clock.forward(9)
    a.poll()
    a.answer(False)
    assert a.resign().json()["status"] == "open"
    b.search()
    clock.forward(8)
    b.poll()
    clock.forward(4)
    b.play(clock, right=5)
    assert a.poll()["result"]["outcome"] == "loss"


def test_solo_run_without_answers_is_dropped(pack, clock, make_player):
    a = make_player()
    a.search()
    a.start()
    assert a.resign().json()["status"] == "expired"
    assert a.http.get(f"{URL}/duels").json()["duels"] == []


def test_open_duels_are_limited(pack, clock, make_player, monkeypatch):
    monkeypatch.setattr(duels, "MAX_OPEN", 1)
    a = make_player()
    a.search()
    a.start()
    clock.forward(4)
    a.play(clock, right=1)
    a.search()
    r = a.http.post(f"{URL}/duels/{a.duel}/start")
    assert (r.status_code, r.json()["code"]) == (409, "too_many_open_duels")


def test_cancel_search(pack, make_player):
    a = make_player()
    a.search()
    assert a.resign().status_code == 204
    assert not Duel.objects.exists()


# --- lobby, leaderboard, account --------------------------------------------


def test_nickname_is_generated_and_never_the_telegram_name(pack, make_player):
    a = make_player()
    before = a.lobby()["nickname"]
    assert "Test Learner" not in before
    r = a.http.post(f"{URL}/me/nickname")
    assert r.status_code == 200 and r.json()["nickname"] != before


def test_leaderboard(pack, make_player):
    a, b, c, d = make_player(1300), make_player(1100), make_player(1300), make_player(1500)
    for p in (a, b, c):
        ArenaPlayer.objects.filter(user=p.user).update(games=5, wins=5)
    gone = make_player(1900)
    ArenaPlayer.objects.filter(user=gone.user).update(games=5, wins=5)
    User.objects.filter(pk=gone.user.pk).update(status=UserStatus.PENDING_DELETION)
    r = b.http.get(f"{URL}/leaderboard").json()
    assert [(p["rank"], p["rating"], p["is_me"]) for p in r["players"]] == [
        (1, 1300, False),
        (1, 1300, False),
        (3, 1100, True),
    ]
    assert r["me"]["rank"] == b.lobby()["rank"] == 3
    assert d.lobby()["rank"] is None  # too few duels


def test_history_shows_both_sides(match, clock):
    a, b = match
    a.play(clock, right=9)
    row = a.http.get(f"{URL}/duels").json()["duels"][0]
    assert row["result"] is None and row["opponent_correct"] is None  # b still plays
    b.play(clock, right=2)
    row = a.http.get(f"{URL}/duels").json()["duels"][0]
    assert (row["correct"], row["opponent_correct"]) == (9, 2)
    assert row["result"]["outcome"] == "win"


def test_erased_account_leaves_the_opponents_history(match, clock):
    a, b = match
    a.play(clock, right=9)
    b.play(clock, right=2)
    b.search()
    b.start()
    accounts.request_deletion(b.user)
    accounts.purge_due_accounts(now=timezone.now() + timedelta(days=8))
    assert not ArenaPlayer.objects.filter(user=b.user).exists()
    assert not DuelParticipant.objects.filter(user=b.user).exists()
    assert Duel.objects.count() == 1
    row = a.http.get(f"{URL}/duels").json()["duels"][0]
    assert row["opponent"]["nickname"] is None and row["result"]["outcome"] == "win"
    assert a.poll()["result"]["outcome"] == "win"


def test_export_contains_duels(match, clock):
    a, _ = match
    a.play(clock, right=9)
    arena = a.http.get("/api/v1/me/export").json()["arena"]
    assert arena["player"]["rating"] == 1000
    assert len(arena["duels"][0]["answers"]) == duels.QUESTIONS


def test_search_is_rate_limited(pack, make_player, settings):
    settings.RATE_LIMITS = {**settings.RATE_LIMITS, "duel_search": "2/min"}
    cache.clear()
    a = make_player()
    a.search()
    a.search()
    r = a.http.post(f"{URL}/duels", {"channel": "dev", "pack_version": 1}, format="json")
    assert r.status_code == 429


# --- development opponent ---------------------------------------------------


def test_dev_opponent_plays_a_whole_duel(pack, clock, make_player):
    a = make_player()
    bot = duel_dev_opponent.opponent()
    assert duel_dev_opponent.step(bot, 1.0, 1) is False  # nobody is searching
    a.search()
    assert duel_dev_opponent.step(bot, 1.0, 1) is True
    assert a.poll()["opponent"]["nickname"] == duel_dev_opponent.NICKNAME
    clock.forward(4)
    for _ in range(duels.QUESTIONS):
        clock.forward(5)
        assert duel_dev_opponent.step(bot, 1.0, 1) is True
    assert a.poll()["opponent"]["correct"] == duels.QUESTIONS


def test_dev_opponent_is_refused_outside_development():
    with pytest.raises(CommandError, match="development"):
        call_command("duel_dev_opponent")
