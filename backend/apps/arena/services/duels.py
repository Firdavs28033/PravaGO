"""Matchmaking, play and scoring of duels (docs/DUELS.md).

Locking: everything that changes who sits where runs under one advisory lock
(`_matchmaking_lock`), so two searches can never take the same seat. Playing
locks only its own duel row; ratings are updated in user-id order.
"""

from __future__ import annotations

import hashlib
import struct
import uuid
from datetime import datetime, timedelta

from django.conf import settings
from django.db import IntegrityError, connection, transaction
from django.db.models import Q
from django.utils import timezone

from apps.accounts.models import User, UserStatus
from apps.content.models import AnswerOption, ContentPack, QuestionRevision
from apps.content.services.pack_catalog import available_packs
from apps.core.exceptions import ApiError

from ..models import ArenaPlayer, Duel, DuelAnswer, DuelParticipant, DuelQuestion
from . import nicknames, rating

QUESTIONS = 10
CLOCK = timedelta(minutes=5)
COUNTDOWN = timedelta(seconds=4)
# A search counts as alive this long after the phone's last poll.
SEARCH_ALIVE = timedelta(seconds=8)
SEARCH_LIFETIME = timedelta(minutes=10)
# Before this the search looks for a live opponent only.
OPEN_AFTER = timedelta(seconds=8)
OPEN_LIFETIME = timedelta(hours=48)
MAX_OPEN = 5
WINDOW_LIVE = 100
WINDOW_OPEN = 400
WINDOW_PER_SECOND = 30
# Rating farming: rated duels between the same two players per 24 hours.
MAX_PAIR_PER_DAY = 5
# Equal scores closer than this in time are a draw (network noise).
DRAW_MARGIN_MS = 2000
# Nobody reads a question and its options this fast.
FAST_MS = 1200
FAST_ANSWERS = 5

LEADERBOARD_MIN_GAMES = 5
LEADERBOARD_SIZE = 50
HISTORY_SIZE = 20

_LOCK = struct.unpack(">q", hashlib.sha256(b"arena.matchmaking").digest()[:8])[0]


def now() -> datetime:
    """Tests replace this to move the clock."""
    return timezone.now()


def _matchmaking_lock() -> None:
    with connection.cursor() as c:
        c.execute("SELECT pg_advisory_xact_lock(%s)", [_LOCK])


# --- players ---------------------------------------------------------------


def player_for(user: User) -> ArenaPlayer:
    found = ArenaPlayer.objects.filter(user=user).first()
    if found:
        return found
    for _ in range(20):
        try:
            with transaction.atomic():
                return ArenaPlayer.objects.get_or_create(
                    user=user, defaults={"nickname": nicknames.generate()}
                )[0]
        except IntegrityError:
            continue  # nickname taken
    raise ApiError(503, "unavailable")


def change_nickname(user: User) -> ArenaPlayer:
    player = player_for(user)
    for _ in range(20):
        player.nickname = nicknames.generate()
        try:
            with transaction.atomic():
                player.save(update_fields=["nickname"])
            return player
        except IntegrityError:
            continue
    raise ApiError(503, "unavailable")


def _ranked():
    return ArenaPlayer.objects.filter(
        games__gte=LEADERBOARD_MIN_GAMES, user__status=UserStatus.ACTIVE, user__is_active=True
    )


def rank_of(player: ArenaPlayer) -> int | None:
    if player.games < LEADERBOARD_MIN_GAMES:
        return None
    return _ranked().filter(rating__gt=player.rating).count() + 1


# --- matchmaking -----------------------------------------------------------


def usable_pack(channel: str, pack_version: int) -> ContentPack:
    pack = None
    if channel in settings.CONTENT_CHANNELS:
        pack = available_packs(channel).filter(pack_version=pack_version).first()
    if pack is None or _shared_revisions(pack, pack).count() < QUESTIONS:
        raise ApiError(409, "content_not_supported", "This server cannot use that content pack.")
    return pack


def _shared_revisions(a: ContentPack, b: ContentPack):
    q = QuestionRevision.objects.filter(question_type="single_choice", packs=a)
    if a.pk != b.pk:
        q = q.filter(pk__in=b.revisions.values("pk"))
    return q


def _current(user: User) -> DuelParticipant | None:
    return (
        DuelParticipant.objects.filter(user=user, finished_at__isnull=True)
        .select_related("duel", "pack")
        .first()
    )


def _tired_opponents(user: User, at: datetime) -> set:
    """Players this user has already met the maximum number of times today."""
    met = DuelParticipant.objects.filter(
        duel__participants__user=user,
        duel__created_at__gte=at - timedelta(days=1),
        duel__status__in=[Duel.Status.ACTIVE, Duel.Status.FINISHED],
    ).exclude(user=user)
    counts: dict = {}
    for uid in met.values_list("user_id", flat=True):
        counts[uid] = counts.get(uid, 0) + 1
    return {uid for uid, n in counts.items() if n >= MAX_PAIR_PER_DAY}


def _find_opponent(user: User, pack: ContentPack, waited: timedelta, at: datetime) -> Duel | None:
    """The best free seat for this player, live searches first."""
    mine = player_for(user).rating
    seconds = waited.total_seconds()
    seats = Q(status=Duel.Status.WAITING, seen_at__gte=at - SEARCH_ALIVE)
    if waited >= OPEN_AFTER:
        seats |= Q(status=Duel.Status.OPEN, expires_at__gt=at)
    tired = _tired_opponents(user, at)
    options = []
    for duel in (
        Duel.objects.select_for_update()
        .filter(seats)
        .exclude(participants__user=user)
        .order_by("created_at")[:200]
    ):
        other = duel.participants.select_related("pack", "user__arena_player").first()
        if other is None or other.user is None or other.user_id in tired:
            continue
        if other.user.status != UserStatus.ACTIVE:
            continue
        gap = abs(other.user.arena_player.rating - mine)
        if duel.status == Duel.Status.WAITING:
            longest = max(seconds, (at - duel.created_at).total_seconds())
            window = WINDOW_LIVE + WINDOW_PER_SECOND * longest
        else:
            window = WINDOW_OPEN + WINDOW_PER_SECOND * seconds
        if gap <= window:
            options.append((duel.status != Duel.Status.WAITING, gap, duel.created_at, duel, other))
    for *_, duel, other in sorted(options, key=lambda o: o[:3]):
        if duel.status == Duel.Status.WAITING:
            if _shared_revisions(pack, other.pack).count() >= QUESTIONS:
                return duel
        elif pack.pk == other.pack_id or (
            pack.revisions.filter(pk__in=duel.questions.values("revision_id")).count() == QUESTIONS
        ):
            return duel
    return None


def _draw_questions(duel: Duel, a: ContentPack, b: ContentPack) -> None:
    picked = _shared_revisions(a, b).order_by("?")[:QUESTIONS]
    DuelQuestion.objects.bulk_create(
        DuelQuestion(duel=duel, position=i, revision=r) for i, r in enumerate(picked)
    )


def _start_clock(p: DuelParticipant, at: datetime) -> None:
    p.starts_at = at + COUNTDOWN
    p.deadline_at = p.starts_at + CLOCK


def _join(duel: Duel, user: User, pack: ContentPack, at: datetime) -> Duel:
    first = duel.participants.select_related("pack").get()
    second = DuelParticipant(duel=duel, seat=2, user=user, pack=pack)
    _start_clock(second, at)
    if duel.status == Duel.Status.WAITING:
        _draw_questions(duel, first.pack, pack)
        _start_clock(first, at)
        first.save(update_fields=["starts_at", "deadline_at"])
        duel.live = True
    second.save()
    duel.status = Duel.Status.ACTIVE
    duel.expires_at = None
    duel.save(update_fields=["status", "live", "expires_at"])
    return duel


def search(user: User, pack: ContentPack) -> Duel:
    """Join a waiting opponent or start waiting. A player who is already in a
    duel gets that one back."""
    settle_due()
    with transaction.atomic():
        _matchmaking_lock()
        player_for(user)
        at = now()
        if current := _current(user):
            if current.duel.status != Duel.Status.WAITING:
                return current.duel
            current.duel.delete()  # a stale search: begin again
        if found := _find_opponent(user, pack, timedelta(0), at):
            return _join(found, user, pack, at)
        duel = Duel.objects.create(created_at=at, seen_at=at)
        DuelParticipant.objects.create(duel=duel, seat=1, user=user, pack=pack)
        return duel


def _keep_searching(user: User, duel_id: uuid.UUID) -> Duel:
    """A poll of a searching player: stay visible, look again with a wider
    window. May return another duel, whose seat was free."""
    with transaction.atomic():
        _matchmaking_lock()
        duel = get(user, duel_id)
        if duel.status != Duel.Status.WAITING:
            return duel  # matched in the meantime
        at = now()
        me = duel.participants.select_related("pack").get()
        if found := _find_opponent(user, me.pack, at - duel.created_at, at):
            duel.delete()
            return _join(found, user, me.pack, at)
        duel.seen_at = at
        duel.save(update_fields=["seen_at"])
        return duel


def start_alone(user: User, duel_id: uuid.UUID) -> Duel:
    """Play now; someone takes the second seat within 48 hours."""
    with transaction.atomic():
        _matchmaking_lock()
        duel = get(user, duel_id)
        if duel.status != Duel.Status.WAITING:
            return duel
        waiting = Duel.objects.filter(status=Duel.Status.OPEN, participants__user=user).count()
        if waiting >= MAX_OPEN:
            raise ApiError(409, "too_many_open_duels", "Too many duels wait for an opponent.")
        at = now()
        me = duel.participants.select_related("pack").get()
        _draw_questions(duel, me.pack, me.pack)
        _start_clock(me, at)
        me.save(update_fields=["starts_at", "deadline_at"])
        duel.status = Duel.Status.OPEN
        duel.expires_at = at + OPEN_LIFETIME
        duel.save(update_fields=["status", "expires_at"])
        return duel


# --- playing ---------------------------------------------------------------


def get(user: User, duel_id: uuid.UUID) -> Duel:
    """Only the two players can see a duel; for anyone else it is a 404."""
    duel = Duel.objects.filter(pk=duel_id, participants__user=user).first()
    if duel is None:
        raise ApiError(404, "not_found")
    return duel


def poll(user: User, duel_id: uuid.UUID) -> Duel:
    duel = get(user, duel_id)
    if duel.status == Duel.Status.WAITING:
        return _keep_searching(user, duel_id)
    if duel.status in (Duel.Status.OPEN, Duel.Status.ACTIVE):
        return _settle_if_due(duel_id) or duel
    return duel


def _locked(user: User, duel_id: uuid.UUID) -> tuple[Duel, DuelParticipant]:
    get(user, duel_id)
    duel = Duel.objects.select_for_update().get(pk=duel_id)
    return duel, duel.participants.get(user=user)


def answer(user: User, duel_id: uuid.UUID, position: int, option_id: uuid.UUID) -> Duel:
    with transaction.atomic():
        duel, me = _locked(user, duel_id)
        at = now()
        known = me.answers.filter(position=position).first()
        if known is not None:
            if known.option_id != option_id:
                raise ApiError(409, "already_answered")
            return duel  # a retry after a lost response
        _run_out_clocks(duel, at)
        me.refresh_from_db()
        if me.finished_at is not None:
            _conclude(duel, at)
            return duel
        if me.starts_at is None or at < me.starts_at:
            raise ApiError(409, "not_started")
        if position != me.answered:
            raise ApiError(409, "wrong_position", "Answer the current question.")
        question = duel.questions.get(position=position)
        option = AnswerOption.objects.filter(pk=option_id, revision_id=question.revision_id).first()
        if option is None:
            raise ApiError(400, "validation_error", "The option is not part of the question.")
        total = _ms(at - me.starts_at)
        DuelAnswer.objects.create(
            participant=me,
            position=position,
            option=option,
            is_correct=option.is_correct,
            elapsed_ms=max(0, total - me.time_ms),
            answered_at=at,
        )
        me.answered += 1
        me.correct += option.is_correct
        me.time_ms = total
        if me.answered == QUESTIONS:
            _finish(me, at)
        me.save()
        _conclude(duel, at)
        return duel


def resign(user: User, duel_id: uuid.UUID) -> Duel | None:
    """Leave. A search is cancelled (None). Against an opponent it is a loss.
    Alone it only stops the run: the score so far waits for an opponent, so a
    bad run cannot be thrown away."""
    with transaction.atomic():
        _matchmaking_lock()
        duel, me = _locked(user, duel_id)
        at = now()
        if duel.status == Duel.Status.WAITING:
            duel.delete()
            return None
        _run_out_clocks(duel, at)
        me.refresh_from_db()
        if me.finished_at is None:
            me.resigned = duel.status == Duel.Status.ACTIVE
            _finish(me, at, whole_clock=True)
            me.save()
        _conclude(duel, at)
        return duel


def _ms(d: timedelta) -> int:
    return max(0, int(d.total_seconds() * 1000))


def _finish(p: DuelParticipant, at: datetime, *, whole_clock: bool = False) -> None:
    p.finished_at = at
    if whole_clock:
        p.time_ms = _ms(CLOCK)
    fast = p.answers.filter(elapsed_ms__lt=FAST_MS, is_correct=True).count()
    p.suspicious = fast >= FAST_ANSWERS


def _run_out_clocks(duel: Duel, at: datetime) -> None:
    for p in duel.participants.filter(finished_at__isnull=True, deadline_at__lte=at):
        _finish(p, p.deadline_at, whole_clock=True)
        p.save()


def _conclude(duel: Duel, at: datetime) -> None:
    """Finish the duel if it is decided. The duel row is locked."""
    if duel.status not in (Duel.Status.OPEN, Duel.Status.ACTIVE):
        return
    players = list(duel.participants.all())
    if len(players) == 1:
        only = players[0]
        nothing_played = only.finished_at is not None and only.answered == 0
        if nothing_played or (only.finished_at is not None and duel.expires_at <= at):
            duel.status = Duel.Status.EXPIRED
            duel.finished_at = at
            duel.save(update_fields=["status", "finished_at"])
        return
    a, b = players
    if not (a.resigned or b.resigned) and (a.finished_at is None or b.finished_at is None):
        return
    for p in (a, b):
        if p.finished_at is None:  # the opponent resigned
            _finish(p, at)
    score_a = _score(a, b)
    names = {1.0: DuelParticipant.Result.WIN, 0.5: DuelParticipant.Result.DRAW}
    a.result = names.get(score_a, DuelParticipant.Result.LOSS)
    b.result = names.get(1 - score_a, DuelParticipant.Result.LOSS)
    reason = ""
    if a.answered == 0 and b.answered == 0:
        reason = "not_played"
    elif a.suspicious or b.suspicious:
        reason = "suspicious"
    if not reason:
        _apply_ratings(a, b, score_a)
    a.save()
    b.save()
    duel.status = Duel.Status.FINISHED
    duel.finished_at = at
    duel.rated = not reason
    duel.unrated_reason = reason
    duel.save(update_fields=["status", "finished_at", "rated", "unrated_reason"])


def _score(a: DuelParticipant, b: DuelParticipant) -> float:
    """1 = a won, 0.5 = draw, 0 = b won. Correct answers first, then time."""
    if a.resigned != b.resigned:
        return 0.0 if a.resigned else 1.0
    if a.correct != b.correct:
        return 1.0 if a.correct > b.correct else 0.0
    if a.correct == 0 or abs(a.time_ms - b.time_ms) < DRAW_MARGIN_MS:
        return 0.5
    return 1.0 if a.time_ms < b.time_ms else 0.0


def _apply_ratings(a: DuelParticipant, b: DuelParticipant, score_a: float) -> None:
    locked = {
        p.user_id: p
        for p in ArenaPlayer.objects.select_for_update()
        .filter(user_id__in=[a.user_id, b.user_id])
        .order_by("user_id")
    }
    pa, pb = locked[a.user_id], locked[b.user_id]
    before = (pa.rating, pb.rating)
    for part, player, other, score in (
        (a, pa, before[1], score_a),
        (b, pb, before[0], 1 - score_a),
    ):
        part.rating_before = player.rating
        player.rating = rating.updated(player.rating, other, score, player.games)
        part.rating_after = player.rating
        player.peak_rating = max(player.peak_rating, player.rating)
        player.games += 1
        player.wins += score == 1
        player.draws += score == 0.5
        player.losses += score == 0
        player.save()


# --- overdue duels ---------------------------------------------------------


def _due(at: datetime):
    return Duel.objects.filter(
        Q(
            status__in=[Duel.Status.OPEN, Duel.Status.ACTIVE],
            participants__finished_at__isnull=True,
            participants__deadline_at__lte=at,
        )
        | Q(status=Duel.Status.OPEN, expires_at__lte=at)
    )


def _settle_if_due(duel_id: uuid.UUID) -> Duel | None:
    at = now()
    if not _due(at).filter(pk=duel_id).exists():
        return None
    with transaction.atomic():
        duel = Duel.objects.select_for_update().get(pk=duel_id)
        _run_out_clocks(duel, at)
        _conclude(duel, at)
        return duel


def settle_due(limit: int = 50) -> int:
    """Finish duels whose clock ran out while nobody was looking. Called by
    searches, the lobby and `manage.py settle_duels`."""
    at = now()
    ids = list(_due(at).values_list("pk", flat=True).distinct()[:limit])
    for pk in ids:
        _settle_if_due(pk)
    Duel.objects.filter(status=Duel.Status.WAITING, seen_at__lt=at - SEARCH_LIFETIME).delete()
    return len(ids)


# --- views of the data -----------------------------------------------------


def _public(p: DuelParticipant) -> dict:
    player = getattr(p.user, "arena_player", None) if p.user_id else None
    current = player.rating if player else None
    return {
        "nickname": player.nickname if player else None,
        "rating": p.rating_before if p.rating_before is not None else current,
    }


def state(user: User, duel: Duel) -> dict:
    """Everything the phone may know now. Durations instead of timestamps:
    the phone's own clock may be wrong."""
    at = now()
    players = list(duel.participants.select_related("user__arena_player"))
    me = next(p for p in players if p.user_id == user.pk)
    other = next((p for p in players if p is not me), None)
    out = {
        "id": str(duel.id),
        "status": duel.status,
        "live": duel.live,
        "question_count": QUESTIONS,
        "clock_ms": _ms(CLOCK),
        "waited_ms": _ms(at - duel.created_at),
        "me": {
            **_public(me),
            "answered": me.answered,
            "correct": me.correct,
            "time_ms": me.time_ms,
            "finished": me.finished_at is not None,
            "resigned": me.resigned,
        },
        "opponent": None,
        "question": None,
        "result": None,
        "review": [],
    }
    if me.starts_at is not None and me.finished_at is None:
        out["starts_in_ms"] = _ms(me.starts_at - at)
        out["remaining_ms"] = min(_ms(me.deadline_at - at), _ms(CLOCK))
        q = duel.questions.filter(position=me.answered).first()
        if q is not None:
            out["question"] = {"position": q.position, "revision_id": str(q.revision_id)}
    if other is not None:
        over = duel.status == Duel.Status.FINISHED
        # Before my own run is over, a finished opponent's score would tell me
        # how much risk to take; live scores are part of the game for both.
        visible = over or duel.live
        out["opponent"] = {
            **_public(other),
            "answered": other.answered if visible else None,
            "correct": other.correct if visible else None,
            "time_ms": other.time_ms if over else None,
            "finished": other.finished_at is not None,
            "resigned": other.resigned,
        }
    if duel.status == Duel.Status.FINISHED:
        out["result"] = _result(duel, me)
    if me.finished_at is not None:
        given = {a.position: a for a in me.answers.all()}
        out["review"] = [
            {
                "revision_id": str(q.revision_id),
                "option_id": str(given[q.position].option_id) if q.position in given else None,
                "is_correct": q.position in given and given[q.position].is_correct,
            }
            for q in duel.questions.all()
        ]
    return out


def _result(duel: Duel, me: DuelParticipant) -> dict:
    return {
        "outcome": me.result,
        "rated": duel.rated,
        "unrated_reason": duel.unrated_reason,
        "rating_before": me.rating_before,
        "rating_after": me.rating_after,
    }


def lobby(user: User) -> dict:
    settle_due()
    player = player_for(user)
    current = _current(user)
    return {
        "nickname": player.nickname,
        "rating": player.rating,
        "peak_rating": player.peak_rating,
        "provisional": player.games < rating.PROVISIONAL_GAMES,
        "games": player.games,
        "wins": player.wins,
        "draws": player.draws,
        "losses": player.losses,
        "rank": rank_of(player),
        "current_duel": (
            str(current.duel_id) if current and current.duel.status != Duel.Status.WAITING else None
        ),
    }


def history(user: User) -> list[dict]:
    mine = (
        DuelParticipant.objects.filter(user=user, finished_at__isnull=False)
        .exclude(duel__status=Duel.Status.EXPIRED, answered=0)
        .select_related("duel")
        .prefetch_related("duel__participants__user__arena_player")
        .order_by("-duel__created_at")[:HISTORY_SIZE]
    )
    out = []
    for me in mine:
        duel = me.duel
        other = next((p for p in duel.participants.all() if p.pk != me.pk), None)
        over = duel.status == Duel.Status.FINISHED
        out.append(
            {
                "id": str(duel.id),
                "status": duel.status,
                "created_at": duel.created_at,
                "opponent": _public(other) if other else None,
                "correct": me.correct,
                "opponent_correct": other.correct if other and over else None,
                "result": _result(duel, me) if over else None,
            }
        )
    return out


def leaderboard(user: User) -> dict:
    settle_due()
    player = player_for(user)
    top = _ranked().order_by("-rating", "-games", "user_id")[:LEADERBOARD_SIZE]
    rows, rank = [], 0
    for i, p in enumerate(top, start=1):
        if not rows or p.rating != rows[-1]["rating"]:
            rank = i  # equal ratings share a rank
        rows.append(
            {
                "rank": rank,
                "nickname": p.nickname,
                "rating": p.rating,
                "games": p.games,
                "is_me": p.pk == user.pk,
            }
        )
    return {
        "players": rows,
        "me": {"rank": rank_of(player), "rating": player.rating, "games": player.games},
        "min_games": LEADERBOARD_MIN_GAMES,
    }


# --- account lifecycle -----------------------------------------------------


def erase(user: User) -> None:
    """Account erasure: the player and their answers go; the opponents keep
    their own results against an unnamed player."""
    for pk in list(_due(now()).filter(participants__user=user).values_list("pk", flat=True)):
        _settle_if_due(pk)
    Duel.objects.filter(participants__user=user).exclude(participants__seat=2).delete()
    DuelAnswer.objects.filter(participant__user=user).delete()
    DuelParticipant.objects.filter(user=user).update(user=None)
    ArenaPlayer.objects.filter(user=user).delete()


def export(user: User) -> dict:
    player = ArenaPlayer.objects.filter(user=user).first()
    return {
        "player": None
        if player is None
        else {
            "nickname": player.nickname,
            "rating": player.rating,
            "peak_rating": player.peak_rating,
            "wins": player.wins,
            "draws": player.draws,
            "losses": player.losses,
        },
        "duels": [
            {
                "id": str(p.duel_id),
                "created_at": p.duel.created_at.isoformat().replace("+00:00", "Z"),
                "correct": p.correct,
                "answered": p.answered,
                "time_ms": p.time_ms,
                "result": p.result or None,
                "rating_before": p.rating_before,
                "rating_after": p.rating_after,
                "answers": [
                    {
                        "position": a.position,
                        "option_id": str(a.option_id),
                        "is_correct": a.is_correct,
                        "elapsed_ms": a.elapsed_ms,
                    }
                    for a in p.answers.all()
                ],
            }
            for p in DuelParticipant.objects.filter(user=user)
            .select_related("duel")
            .prefetch_related("answers")
            .order_by("duel__created_at")
        ],
    }
