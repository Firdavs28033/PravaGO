"""Account lifecycle: guest creation, Telegram sign-in with guest merge, logout,
deletion (7-day grace) and personal-data export."""

from __future__ import annotations

from datetime import timedelta

from django.conf import settings
from django.db import transaction
from django.utils import timezone

from apps.audit import services as audit

from .. import telegram
from ..models import Device, User, UserStatus
from . import phone as phone_svc
from . import tokens


def _device(user: User, device_info: dict) -> Device:
    return Device.objects.create(
        user=user,
        platform=device_info.get("platform", "android"),
        app_version=device_info.get("app_version", "")[:32],
    )


def create_guest(device_info: dict, *, lang: str, request=None) -> tokens.TokenPair:
    with transaction.atomic():
        user = User.objects.create_guest(preferred_lang=lang)
        device = _device(user, device_info)
        pair = tokens.start_session(user, device)
    audit.record("auth.guest_created", actor=user, request=request)
    return pair


def guest_from_refresh(raw: str | None) -> User | None:
    """The guest identity proven by a still-valid guest refresh token."""
    if not raw or not isinstance(raw, str):
        return None
    from ..models import RefreshToken
    from .crypto import sha256_hex

    row = (
        RefreshToken.objects.select_related("user")
        .filter(token_hash=sha256_hex(raw), revoked_at__isnull=True, expires_at__gt=timezone.now())
        .first()
    )
    if row is None or not row.user.is_guest or row.user.status != UserStatus.ACTIVE:
        return None
    return row.user


def sign_in_with_telegram(
    identity: telegram.Identity, device_info: dict, *, lang: str, guest: User | None, request=None
) -> tuple[tokens.TokenPair, User, bool]:
    from apps.learning.services import sync

    with transaction.atomic():
        phone = phone_svc.from_telegram(identity.phone)
        user = User.objects.select_for_update().filter(telegram_sub=identity.sub).first()
        created = user is None
        if created:
            user = User.objects.create_user(
                None,
                None,
                telegram_sub=identity.sub,
                phone_e164=phone,
                display_name=identity.name,
                preferred_lang=lang,
            )
        elif not user.can_sign_in:
            raise tokens.TokenError
        elif phone and phone != user.phone_e164:
            # Telegram vouches for the current number.
            user.phone_e164 = phone
            user.save(update_fields=["phone_e164"])
        merged = 0
        if guest is not None and guest.pk != user.pk:
            merged = sync.reassign_to(guest, user)
            tokens.revoke_all_for_user(guest, "merged")
            Device.objects.filter(user=guest).update(user=user)
            guest.status = UserStatus.DELETED
            guest.is_active = False
            guest.save(update_fields=["status", "is_active"])
        device = _device(user, device_info)
        pair = tokens.start_session(user, device)
    audit.record(
        "auth.login",
        actor=user,
        request=request,
        method="telegram",
        new_account=created,
        merged_guest=str(guest.pk) if guest else None,
        merged_events=merged,
    )
    return pair, user, created


def logout(user: User, device_id, *, request=None) -> None:
    from ..models import RefreshToken

    families = RefreshToken.objects.filter(user=user, device_id=device_id).values("family_id")
    for f in {r["family_id"] for r in families}:
        tokens.revoke_family(f, "logout")
    Device.objects.filter(pk=device_id, user=user).update(revoked_at=timezone.now(), fcm_token="")
    audit.record(
        "auth.logout", actor=user, target_type="device", target_id=device_id, request=request
    )


def request_deletion(user: User, *, request=None) -> User:
    with transaction.atomic():
        user.status = UserStatus.PENDING_DELETION
        user.deletion_requested_at = timezone.now()
        user.save(update_fields=["status", "deletion_requested_at"])
        tokens.revoke_all_for_user(user, "deletion_requested")
        Device.objects.filter(user=user).update(fcm_token="", revoked_at=timezone.now())
    audit.record("account.deletion_requested", actor=user, request=request)
    return user


def cancel_deletion(user: User, *, request=None) -> User:
    if user.status == UserStatus.PENDING_DELETION:
        user.status = UserStatus.ACTIVE
        user.deletion_requested_at = None
        user.save(update_fields=["status", "deletion_requested_at"])
        audit.record("account.deletion_cancelled", actor=user, request=request)
    return user


def deletion_due_at(user: User):
    if user.deletion_requested_at is None:
        return None
    return user.deletion_requested_at + timedelta(days=settings.ACCOUNT_DELETION_GRACE_DAYS)


def purge_due_accounts(now=None) -> int:
    """Hard-delete learning data and anonymize accounts past the grace period
    (docs/SECURITY.md §6). The user row stays as an anonymous tombstone so
    audit events keep a stable pseudonymous id."""
    now = now or timezone.now()
    cutoff = now - timedelta(days=settings.ACCOUNT_DELETION_GRACE_DAYS)
    due = User.objects.filter(status=UserStatus.PENDING_DELETION, deletion_requested_at__lte=cutoff)
    count = 0
    for user in due:
        with transaction.atomic():
            from apps.ai_tutor.services import review as ai_review
            from apps.learning.models import SyncCursor, SyncEvent

            SyncEvent.objects.filter(user=user).delete()  # cascades attempts, sessions, settings
            SyncCursor.objects.filter(user=user).delete()
            ai_review.delete_user_data(user)
            user.devices.all().delete()  # cascades refresh tokens
            user.phone_e164 = None
            user.telegram_sub = None
            user.display_name = ""
            user.region_code = ""
            user.username = None
            user.is_active = False
            user.status = UserStatus.DELETED
            user.set_unusable_password()
            user.save()
        audit.record("account.deleted", actor=user.pk)
        count += 1
    return count


def export_data(user: User) -> dict:
    from apps.ai_tutor.services import review as ai_review
    from apps.learning.models import Attempt, ExamSessionRecord, UserSetting

    def iso(dt):
        return dt.isoformat().replace("+00:00", "Z") if dt else None

    return {
        "format": "pravago-export/1",
        "generated_at": iso(timezone.now()),
        "account": {
            "id": str(user.id),
            "phone": user.phone_e164,
            "telegram_linked": bool(user.telegram_sub),
            "display_name": user.display_name,
            "preferred_lang": user.preferred_lang,
            "region_code": user.region_code,
            "created_at": iso(user.date_joined),
            "status": user.status,
        },
        "devices": [
            {
                "id": str(d.id),
                "platform": d.platform,
                "app_version": d.app_version,
                "created_at": iso(d.created_at),
                "last_seen_at": iso(d.last_seen_at),
                "push_registered": bool(d.fcm_token),
            }
            for d in user.devices.order_by("created_at")
        ],
        "attempts": [
            {
                "client_event_id": str(a.event.client_event_id),
                "session_id": str(a.session_id),
                "mode": a.mode,
                "question_id": str(a.question_id),
                "revision_id": str(a.revision_id),
                "selected_option_id": str(a.selected_option_id) if a.selected_option_id else None,
                "is_correct": a.is_correct,
                "response_ms": a.response_ms,
                "answered_at": iso(a.answered_at),
            }
            for a in Attempt.objects.filter(user=user)
            .select_related("event")
            .order_by("answered_at")
        ],
        "exam_sessions": [
            {
                "id": str(e.id),
                "config": f"{e.config_code} v{e.config_version}",
                "correct": e.correct,
                "incorrect": e.incorrect,
                "unanswered": e.unanswered,
                "passed": e.passed,
                "started_at": iso(e.started_at),
                "finished_at": iso(e.finished_at),
            }
            for e in ExamSessionRecord.objects.filter(user=user).order_by("started_at")
        ],
        "settings": [
            {"key": s.key, "value": s.value, "deleted": s.deleted, "updated_at": iso(s.updated_at)}
            for s in UserSetting.objects.filter(user=user).order_by("key")
        ],
        **ai_review.export_user_data(user),
    }
