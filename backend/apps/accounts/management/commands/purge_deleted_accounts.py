from django.core.management.base import BaseCommand

from apps.accounts.services import accounts, telegram_login


class Command(BaseCommand):
    help = (
        "Delete accounts whose 7-day deletion grace period has ended; "
        "purge old Telegram login requests."
    )

    def handle(self, *args, **options):
        n = accounts.purge_due_accounts()
        m = telegram_login.purge_expired()
        self.stdout.write(f"purged_accounts={n} purged_telegram_logins={m}")
