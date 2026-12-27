"""Search normalisation for Uzbek (both scripts) and Russian.

Learners type "yol", "yo'l", "yoʻl" or "йўл" for the same word. Uzbek text of
either script is reduced to one apostrophe-free Latin form; Russian is only
case- and ё-folded. Matching then uses word-beginning stems, because Uzbek
adds suffixes ("chorraha" → "chorrahalarda").
"""

from __future__ import annotations

import re
import unicodedata

_CYR2LAT = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "yo", "ж": "j",
    "з": "z", "и": "i", "й": "y", "к": "k", "л": "l", "м": "m", "н": "n", "о": "o",
    "п": "p", "р": "r", "с": "s", "т": "t", "у": "u", "ф": "f", "х": "x", "ц": "ts",
    "ч": "ch", "ш": "sh", "щ": "sh", "ъ": "", "ы": "i", "ь": "", "э": "e", "ю": "yu",
    "я": "ya", "ў": "o", "қ": "q", "ғ": "g", "ҳ": "h",
}  # fmt: skip
_APOSTROPHES = re.compile(r"[ʻʼ'`‘’´]")
_WORD = re.compile(r"[^\W_]+")

_STOP_UZ = """
va bu shu uchun bilan ham yoki qanday qaysi nima nega kerak mumkin edi emas agar bor
yoq qancha qachon necha men sen siz biz ular uning esa deb har bir nimaga iltimos aytib
bering ayting tushuntiring qilish kerakmi mumkinmi qilaman boladi buladi haqida savol
javob togri notogri kim kimga kimlar qiladi qilsa majburiy majburmi shart synthetic
"""
_STOP_RU = """
это как что где когда почему или для при если они его она мне вас нас надо нужно можно
ли быть есть был какой какая какие сколько пожалуйста скажите объясните про чем кто так
только вопрос ответ верный неверный кому какую каком нужен нужна должен должна обязан
synthetic
"""
STOPWORDS = {"uz": frozenset(_STOP_UZ.split()), "ru": frozenset(_STOP_RU.split())}


def lang_group(lang: str) -> str:
    return "ru" if lang == "ru" else "uz"


def search_form(text: str, lang: str) -> str:
    text = unicodedata.normalize("NFC", text).lower()
    text = _APOSTROPHES.sub("", text)
    if lang_group(lang) == "ru":
        return text.replace("ё", "е")
    return "".join(_CYR2LAT.get(ch, ch) for ch in text)


def words(form: str) -> list[str]:
    return _WORD.findall(form)


def stem(word: str) -> str:
    if len(word) <= 6:
        return word[:4]
    return word[:5] if len(word) <= 8 else word[:6]


def query_stems(query: str, lang: str) -> list[str]:
    """Distinct content-word stems of a query, in order (at most 16)."""
    stop = STOPWORDS[lang_group(lang)]
    out: dict[str, None] = {}
    for w in words(search_form(query, lang)):
        if w in stop or (len(w) < 3 and not w.isdigit()):
            continue
        out.setdefault(stem(w))
    return list(out)[:16]
