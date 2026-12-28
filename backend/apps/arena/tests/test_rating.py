from apps.arena.services import rating


def test_equal_players_move_symmetrically():
    assert rating.updated(1000, 1000, 1, games=50) == 1010
    assert rating.updated(1000, 1000, 0, games=50) == 990
    assert rating.updated(1000, 1000, 0.5, games=50) == 1000


def test_beating_a_stronger_player_is_worth_more():
    strong = rating.updated(1000, 1400, 1, games=50) - 1000
    weak = rating.updated(1000, 600, 1, games=50) - 1000
    assert (strong, weak) == (18, 2)


def test_draw_with_a_stronger_player_gains():
    assert rating.updated(1000, 1200, 0.5, games=50) > 1000


def test_new_players_move_twice_as_fast():
    assert rating.updated(1000, 1000, 1, games=9) == 1020
    assert rating.updated(1000, 1000, 1, games=10) == 1010


def test_rating_never_falls_below_the_floor():
    assert rating.updated(rating.MIN_RATING, 100, 0, games=50) == rating.MIN_RATING
