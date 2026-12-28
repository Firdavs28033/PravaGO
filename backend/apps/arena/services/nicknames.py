"""Generated nicknames: neutral words, so nothing needs moderation and no
real name is shown to strangers."""

import secrets

ADJECTIVES = (
    "Chaqqon", "Epchil", "Ziyrak", "Dadil", "Tezkor", "Sergak", "Bardam", "Quvnoq",
    "Mohir", "Sokin", "Jasur", "Hushyor", "Topqir", "Chidamli", "Oqil", "Yorqin",
)  # fmt: skip
NOUNS = (
    "Lochin", "Burgut", "Qoplon", "Yulduz", "Chavandoz", "Sayyoh", "Bars", "Tulpor",
    "Shamol", "Kapitan", "Sarbon", "Uchqun", "Laylak", "Sher", "Qaldirgʻoch", "Dovon",
)  # fmt: skip


def generate() -> str:
    number = secrets.randbelow(9000) + 1000
    return f"{secrets.choice(ADJECTIVES)} {secrets.choice(NOUNS)} {number}"
