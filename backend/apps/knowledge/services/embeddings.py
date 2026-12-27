"""Embedding providers for retrieval.

The default runs inside the API process, costs nothing and sends no text to
anyone. It is a *lexical* embedding (hashed character n-grams): it handles
typos, suffixes and scripts, but does not know synonyms. A neural
multilingual model can be added behind the same interface; the embedder id is
part of the knowledge-base fingerprint, so switching forces a rebuild.
"""

from __future__ import annotations

import hashlib
import math
from typing import Protocol

from ..models import EMBEDDING_DIM
from . import text as T


class Embedder(Protocol):
    id: str

    def embed(self, text: str, lang: str) -> list[float]: ...


class HashedNgramEmbedder:
    id = "hashed-ngram-v1"

    @staticmethod
    def _bucket(feature: str) -> tuple[int, float]:
        h = int.from_bytes(hashlib.blake2b(feature.encode(), digest_size=8).digest(), "big")
        return h % EMBEDDING_DIM, 1.0 if (h >> 40) & 1 else -1.0

    def embed(self, text: str, lang: str) -> list[float]:
        vec = [0.0] * EMBEDDING_DIM
        stop = T.STOPWORDS[T.lang_group(lang)]
        for w in T.words(T.search_form(text, lang)):
            if w in stop:
                continue
            padded = f"^{w}$"
            grams = [(f"w:{T.stem(w)}", 2.0)]
            grams += [
                (padded[i : i + n], 1.0 / math.sqrt(len(padded)))
                for n in (3, 4)
                for i in range(len(padded) - n + 1)
            ]
            for g, weight in grams:
                i, sign = self._bucket(g)
                vec[i] += sign * weight
        norm = math.sqrt(sum(v * v for v in vec))
        if norm == 0:
            vec[0] = 1.0  # cosine distance is undefined for a zero vector
            return vec
        return [v / norm for v in vec]


def get_embedder() -> Embedder:
    return HashedNgramEmbedder()
