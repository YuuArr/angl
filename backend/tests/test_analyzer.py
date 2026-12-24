import json

import pytest

from app.analyzer import parse_analysis
from app.errors import AnalyzerUnavailableError
from app.prompts import build_prompt

_GOOD = {
    "score": 64,
    "summary": "Bagus, tapi horizon miring.",
    "strengths": ["Warna langit cantik"],
    "suggestions": [{"rule": "horizon", "message": "Luruskan horizon.", "priority": 1}],
    "crop": {"x": 0.0, "y": 0.1, "w": 1.0, "h": 0.8},
}


def test_reads_a_valid_answer():
    a = parse_analysis(json.dumps(_GOOD))

    assert a.score == 64
    assert a.crop is not None and a.crop.h == 0.8


def test_drops_an_impossible_crop_instead_of_failing():
    a = parse_analysis(json.dumps({**_GOOD, "crop": {"x": 0.9, "y": 0, "w": 0.5, "h": 1}}))

    assert a.crop is None
    assert a.score == 64


@pytest.mark.parametrize("text", [None, "", "bukan json", "[1, 2]", json.dumps({"score": 5})])
def test_unusable_answers_raise(text):
    with pytest.raises(AnalyzerUnavailableError):
        parse_analysis(text)


def test_prompt_matches_the_mode():
    assert "pemandangan" in build_prompt("landscape")
    assert "potret" in build_prompt("portrait")
    assert "Bahasa Indonesia" in build_prompt("portrait")


def test_prompt_does_not_treat_weakly_supported_rules_as_requirements():
    for mode in ("landscape", "portrait"):
        prompt = build_prompt(mode)
        assert "jumlah orang ganjil" not in prompt
        assert "objek di tengah" in prompt
        assert "golden ratio" in prompt
