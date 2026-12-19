"""Identity: learners (guest or Telegram), staff, devices, refresh tokens and
pending Telegram logins.

See docs/DATABASE_SCHEMA.md §3 and docs/SECURITY.md §2. Refresh tokens and
app binding verifiers are stored only as SHA-256 digests.
"""

import uuid

from django.contrib.auth.models import AbstractBaseUser, BaseUserManager, PermissionsMixin
from django.db import models
from django.utils import timezone


class Lang(models.TextChoices):
    UZ_LATN = "uz_latn", "Oʻzbekcha (lotin)"
    UZ_CYRL = "uz_cyrl", "Ўзбекча (кирилл)"
    RU = "ru", "Русский"


class UserStatus(models.TextChoices):
    ACTIVE = "active", "Active"
    LOCKED = "locked", "Locked"
    PENDING_DELETION = "pending_deletion", "Pending deletion"
    DELETED = "deleted", "Deleted"


class UserManager(BaseUserManager):
    use_in_migrations = True

    def create_user(self, username=None, password=None, **extra):
        user = self.model(username=username or None, **extra)
        if password:
            user.set_password(password)
        else:
            user.set_unusable_password()
        user.save(using=self._db)
        return user

    def create_superuser(self, username, password=None, **extra):
        extra.setdefault("is_staff", True)
        extra.setdefault("is_superuser", True)
        return self.create_user(username, password, **extra)

    def create_guest(self, **extra):
        return self.create_user(None, None, is_guest=True, **extra)


class User(AbstractBaseUser, PermissionsMixin):
    """One account. Learners sign in with Telegram (or start as a guest);
    staff sign in to the Django Admin with a username and password."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    username = models.CharField(max_length=150, unique=True, null=True, blank=True)
    # Stable Telegram OIDC subject: the learner's identity key.
    telegram_sub = models.CharField(max_length=64, unique=True, null=True, blank=True)
    # Verified phone shared by Telegram (optional: the user may decline).
    phone_e164 = models.CharField(  # noqa: DJ001 (NULL = no number shared)
        max_length=16, null=True, blank=True, db_index=True
    )
    display_name = models.CharField(max_length=60, blank=True, default="")
    preferred_lang = models.CharField(max_length=8, choices=Lang.choices, default=Lang.UZ_LATN)
    region_code = models.CharField(max_length=8, blank=True, default="")
    is_guest = models.BooleanField(default=False)
    is_staff = models.BooleanField(default=False)
    is_active = models.BooleanField(default=True)
    status = models.CharField(max_length=20, choices=UserStatus.choices, default=UserStatus.ACTIVE)
    deletion_requested_at = models.DateTimeField(null=True, blank=True)
    date_joined = models.DateTimeField(default=timezone.now)

    objects = UserManager()

    USERNAME_FIELD = "username"
    REQUIRED_FIELDS: list[str] = []

    class Meta:
        db_table = "accounts_user"
        constraints = [
            models.CheckConstraint(
                condition=models.Q(status__in=[s.value for s in UserStatus]),
                name="accounts_user_status_valid",
            ),
            # A guest never has a phone or a Telegram identity.
            models.CheckConstraint(
                condition=~(
                    models.Q(is_guest=True)
                    & (models.Q(phone_e164__isnull=False) | models.Q(telegram_sub__isnull=False))
                ),
                name="accounts_user_guest_has_no_identity",
            ),
        ]

    def __str__(self):
        return self.username or f"user-{str(self.id)[:8]}"

    @property
    def can_sign_in(self) -> bool:
        return self.is_active and self.status in (UserStatus.ACTIVE, UserStatus.PENDING_DELETION)


class Platform(models.TextChoices):
    ANDROID = "android", "Android"
    IOS = "ios", "iOS"
    WEB = "web", "Web"


class Device(models.Model):
    """One app installation signed in to an account (tokens are bound to it)."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="devices")
    platform = models.CharField(max_length=10, choices=Platform.choices)
    app_version = models.CharField(max_length=32, blank=True, default="")
    fcm_token = models.CharField(max_length=4096, blank=True, default="")
    fcm_token_updated_at = models.DateTimeField(null=True, blank=True)
    reminders_enabled = models.BooleanField(default=True)
    reminder_hour = models.PositiveSmallIntegerField(default=19)  # local time, Asia/Tashkent
    attestation_status = models.CharField(max_length=16, default="unchecked")
    created_at = models.DateTimeField(auto_now_add=True)
    last_seen_at = models.DateTimeField(default=timezone.now)
    revoked_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "accounts_device"
        constraints = [
            models.CheckConstraint(
                condition=models.Q(reminder_hour__lte=23), name="accounts_device_hour_valid"
            ),
        ]


class RefreshToken(models.Model):
    """Opaque refresh token, stored as SHA-256. Rotated on every use; reuse of a
    rotated token revokes its whole family (docs/SECURITY.md §2)."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="refresh_tokens")
    device = models.ForeignKey(Device, on_delete=models.CASCADE, related_name="refresh_tokens")
    family_id = models.UUIDField(db_index=True)
    token_hash = models.CharField(max_length=64, unique=True)
    created_at = models.DateTimeField(auto_now_add=True)
    expires_at = models.DateTimeField()
    revoked_at = models.DateTimeField(null=True, blank=True)
    revoke_reason = models.CharField(max_length=32, blank=True, default="")
    replaced_by = models.OneToOneField(
        "self", on_delete=models.SET_NULL, null=True, blank=True, related_name="replaces"
    )

    class Meta:
        db_table = "accounts_refresh_token"


class LoginPurpose(models.TextChoices):
    LOGIN = "login", "Login"
    DELETION = "deletion", "Account deletion re-authentication"


class TelegramLoginRequest(models.Model):
    """One started "Log In With Telegram" flow (OIDC authorization code + PKCE).

    The primary key is the OAuth ``state``. The PKCE verifier never leaves the
    server; ``binding_hash`` ties completion to the app instance that started
    the flow, so an app that intercepts the redirect cannot finish it.
    """

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    purpose = models.CharField(max_length=16, choices=LoginPurpose.choices)
    # Set for re-authentication: only this account may complete it.
    user = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    code_verifier = models.CharField(max_length=128)
    nonce = models.CharField(max_length=64)
    binding_hash = models.CharField(max_length=64)
    created_at = models.DateTimeField(auto_now_add=True)
    expires_at = models.DateTimeField()
    consumed_at = models.DateTimeField(null=True, blank=True)
    ip_hash = models.CharField(max_length=64, blank=True, default="")

    class Meta:
        db_table = "accounts_telegram_login_request"
