from django.core.management.base import BaseCommand

from apps.arena.services import duels


class Command(BaseCommand):
    help = "Finish duels whose clock ran out or that found no opponent (run every few minutes)."

    def handle(self, *args, **options):
        total = 0
        while n := duels.settle_due():
            total += n
        self.stdout.write(f"{total} duels settled")
