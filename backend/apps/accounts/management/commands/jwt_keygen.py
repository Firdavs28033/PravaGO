from django.core.management.base import BaseCommand

from apps.accounts.services.jwt_keys import generate_private_pem_b64


class Command(BaseCommand):
    help = (
        "Print a new Ed25519 JWT signing key (base64 PEM) for JWT_PRIVATE_KEY_B64. "
        "Put it straight into the secret manager; never commit it."
    )

    def handle(self, *args, **options):
        self.stdout.write(generate_private_pem_b64())
