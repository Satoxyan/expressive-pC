"""Provider priority: duet word-by-word > word-by-word > line-by-line.

Run: python3 -m unittest discover -s tests/lyrics -p 'test_*.py'
"""

from __future__ import annotations

import sys
import time
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "lyrics"))

import lyrics  # noqa: E402


def line(words=False, duet=False):
    entry = {"time": 0.0, "text": "sing", "words": []}
    if words:
        entry["words"] = [{"t": 0.0, "w": "sing"}]
    if duet:
        entry["align"] = "end"
    return entry


class ResultRankTest(unittest.TestCase):
    def test_no_lines(self):
        self.assertEqual(lyrics._result_rank([]), 0)
        self.assertEqual(lyrics._result_rank(None), 0)

    def test_line_by_line(self):
        self.assertEqual(lyrics._result_rank([line()]), lyrics.RANK_LINE)

    def test_word_by_word(self):
        self.assertEqual(lyrics._result_rank([line(words=True)]), lyrics.RANK_WORD)

    def test_duet_word_by_word(self):
        self.assertEqual(lyrics._result_rank([line(words=True, duet=True)]),
                         lyrics.RANK_DUET_WORD)


class LookupPriorityTest(unittest.TestCase):
    """_lookup_best against fake providers, no network."""

    def setUp(self):
        self.real_providers = lyrics.PROVIDERS
        self.real_timed = lyrics._run_timed
        self.real_timeout = lyrics.PROVIDER_TIMEOUT

    def tearDown(self):
        lyrics.PROVIDERS = self.real_providers
        lyrics._run_timed = self.real_timed
        lyrics.PROVIDER_TIMEOUT = self.real_timeout

    def install(self, providers, timeout=1.0):
        lyrics.PROVIDERS = providers
        lyrics.PROVIDER_TIMEOUT = timeout
        lyrics._run_timed = lambda fn, title, artist, duration, budget=0: fn()

    @staticmethod
    def answer(lines, delay=0.0):
        def provider():
            time.sleep(delay)
            return lines
        return provider

    @staticmethod
    def timeout(delay=0.2):
        def provider():
            time.sleep(delay)
            return None
        return provider

    def test_word_by_word_beats_faster_line_by_line(self):
        # The old chain stopped at the first answer, so the line provider
        # would have won just for being first in the list.
        self.install({
            "slowline": self.answer([line()], 0.15),
            "fastword": self.answer([line(words=True)], 0.02),
        })
        name, lines, unanswered = lyrics._lookup_best(
            "t", "a", 0, ["slowline", "fastword"])
        self.assertEqual(name, "fastword")
        self.assertTrue(lines)
        self.assertFalse(unanswered)

    def test_duet_word_by_word_wins_even_when_last(self):
        self.install({
            "line": self.answer([line()], 0.01),
            "word": self.answer([line(words=True)], 0.05),
            "duet": self.answer([line(words=True, duet=True)], 0.15),
        })
        name, _, _ = lyrics._lookup_best("t", "a", 0, ["line", "word", "duet"])
        self.assertEqual(name, "duet")

    def test_tie_keeps_chain_order(self):
        self.install({
            "first": self.answer([line(words=True)], 0.10),
            "second": self.answer([line(words=True)], 0.02),
        })
        name, _, _ = lyrics._lookup_best("t", "a", 0, ["first", "second"])
        self.assertEqual(name, "first")

    def test_pinned_provider_wins_over_a_better_one(self):
        self.install({
            "picked": self.answer([line()], 0.10),
            "duet": self.answer([line(words=True, duet=True)], 0.02),
        })
        name, _, _ = lyrics._lookup_best(
            "t", "a", 0, ["duet"], pinned="picked")
        self.assertEqual(name, "picked")

    def test_pinned_provider_without_lyrics_falls_back(self):
        self.install({
            "picked": self.answer([], 0.02),
            "duet": self.answer([line(words=True, duet=True)], 0.10),
        })
        name, _, _ = lyrics._lookup_best(
            "t", "a", 0, ["duet"], pinned="picked")
        self.assertEqual(name, "duet")

    def test_timeout_does_not_hide_a_real_answer(self):
        self.install({
            "dead": self.timeout(0.20),
            "line": self.answer([line()], 0.02),
        })
        name, lines, unanswered = lyrics._lookup_best("t", "a", 0, ["dead", "line"])
        self.assertEqual(name, "line")
        self.assertTrue(lines)
        self.assertFalse(unanswered)

    def test_nobody_answered_but_someone_timed_out_is_retryable(self):
        self.install({
            "dead": self.timeout(0.02),
            "empty": self.answer([], 0.02),
        })
        name, lines, unanswered = lyrics._lookup_best(
            "t", "a", 0, ["dead", "empty"])
        self.assertIsNone(name)
        self.assertIsNone(lines)
        self.assertTrue(unanswered)


if __name__ == "__main__":
    unittest.main()
