from django.core.management.base import BaseCommand

from apps.notifications import services


class Command(BaseCommand):
    help = "Send this hour's study reminders (run hourly from cron/systemd timer)."

    def add_arguments(self, parser):
        parser.add_argument("--dry-run", action="store_true")

    def handle(self, *args, dry_run=False, **options):
        pushes = services.due_reminders()
        sent = 0 if dry_run else services.get_sender().send(pushes)
        self.stdout.write(f"due={len(pushes)} sent={sent} dry_run={dry_run}")
