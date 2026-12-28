"""Elo rating. Pure functions; see docs/DUELS.md §4."""

from __future__ import annotations

PROVISIONAL_GAMES = 10
K_PROVISIONAL = 40
K_REGULAR = 20
MIN_RATING = 100


def expected(rating: int, opponent: int) -> float:
    """Expected score (0..1) against that opponent."""
    return 1 / (1 + 10 ** ((opponent - rating) / 400))


def updated(rating: int, opponent: int, score: float, games: int) -> int:
    """New rating after scoring 1 (win), 0.5 (draw) or 0 (loss).

    ``games`` = rated duels before this one: a new player's rating moves
    faster so that it finds the right level soon.
    """
    k = K_PROVISIONAL if games < PROVISIONAL_GAMES else K_REGULAR
    return max(MIN_RATING, rating + round(k * (score - expected(rating, opponent))))
