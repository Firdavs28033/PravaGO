from django.core.management.base import BaseCommand

from apps.accounts.services import accounts, otp


class Command(BaseCommand):
    help = "Delete accounts whose 7-day deletion grace period has ended; purge old OTP challenges."

    def handle(self, *args, **options):
        n = accounts.purge_due_accounts()
        m = otp.purge_expired()
        self.stdout.write(f"purged_accounts={n} purged_otp_challenges={m}")
