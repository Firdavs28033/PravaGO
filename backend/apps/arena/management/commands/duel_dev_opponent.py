"""A computer opponent for trying duels alone on one phone. Development only:
players must never be matched with a machine they take for a person."""

import random
import time

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from apps.accounts.models import User
from apps.arena.models import ArenaPlayer, Duel, DuelParticipant
from apps.arena.services import duels

USERNAME = "dev-duel-opponent"
NICKNAME = "Sinov raqibi (dev)"


def opponent() -> User:
    user, _ = User.objects.get_or_create(username=USERNAME)
    ArenaPlayer.objects.get_or_create(user=user, defaults={"nickname": NICKNAME})
    return user


def step(user: User, accuracy: float, delay: float) -> bool:
    """One look at the arena: join a searching player or answer a question."""
    me = DuelParticipant.objects.filter(user=user, finished_at__isnull=True).first()
    if me is None:
        seen = duels.now() - duels.SEARCH_ALIVE
        waiting = Duel.objects.filter(status=Duel.Status.WAITING, seen_at__gte=seen).first()
        if waiting is None:
            return False
        pack = waiting.participants.select_related("pack").get().pack
        with transaction.atomic():
            joined = duels.search(user, pack)
            if joined.status == Duel.Status.WAITING:
                joined.delete()
                return False
        return True
    since = (duels.now() - me.starts_at).total_seconds() * 1000 - me.time_ms
    if since < delay * 1000 * random.uniform(0.6, 1.4):  # noqa: S311
        return False
    question = me.duel.questions.get(position=me.answered)
    options = list(question.revision.options.all())
    right = random.random() < accuracy  # noqa: S311
    option = next((o for o in options if o.is_correct == right), options[0])
    duels.answer(user, me.duel_id, me.answered, option.pk)
    return True


class Command(BaseCommand):
    help = "Development only: a computer opponent that joins whoever is searching."

    def add_arguments(self, parser):
        parser.add_argument("--accuracy", type=float, default=0.7)
        parser.add_argument("--delay", type=float, default=8, help="Seconds per question")

    def handle(self, *args, **o):
        if not settings.DEBUG:
            raise CommandError("duel_dev_opponent runs with the development settings only.")
        user = opponent()
        self.stdout.write("Waiting for a player; stop with Ctrl+C.")
        while True:
            step(user, o["accuracy"], o["delay"])
            time.sleep(0.5)
