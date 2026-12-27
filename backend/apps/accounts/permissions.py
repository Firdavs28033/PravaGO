"""Role checks. Roles: anonymous, guest (device identity), learner (phone
account), staff. Every API view declares one of these explicitly; the URL
audit test fails on a view that relies on the default."""

from rest_framework.permissions import BasePermission

from .models import UserStatus


class IsGuestOrLearner(BasePermission):
    """Any app identity with a valid access token."""

    def has_permission(self, request, view):
        u = request.user
        return bool(u and getattr(u, "is_authenticated", False))


class IsActiveGuestOrLearner(BasePermission):
    """Like IsGuestOrLearner, but not while the account awaits deletion."""

    def has_permission(self, request, view):
        u = request.user
        return bool(u and getattr(u, "is_authenticated", False) and u.status == UserStatus.ACTIVE)


class IsLearner(BasePermission):
    """A phone-verified account (not a guest) that is not pending deletion."""

    def has_permission(self, request, view):
        u = request.user
        return bool(
            u
            and getattr(u, "is_authenticated", False)
            and not u.is_guest
            and u.status == UserStatus.ACTIVE
        )


class IsLearnerAnyStatus(BasePermission):
    """Learner whose account may be pending deletion (profile, cancel, export)."""

    def has_permission(self, request, view):
        u = request.user
        return bool(u and getattr(u, "is_authenticated", False) and not u.is_guest)
