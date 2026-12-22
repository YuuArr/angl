import pytest
from pydantic import ValidationError

from app.schemas import Analysis, Crop


def test_crop_must_stay_inside_the_photo():
    with pytest.raises(ValidationError):
        Crop(x=0.5, y=0.0, w=0.7, h=1.0)


def test_crop_must_not_be_tiny():
    with pytest.raises(ValidationError):
        Crop(x=0.0, y=0.0, w=0.05, h=0.05)


def test_score_is_limited_to_0_100():
    with pytest.raises(ValidationError):
        Analysis(score=140, summary="x", strengths=[], suggestions=[], crop=None)


def test_unknown_rule_is_mapped_to_other():
    a = Analysis.model_validate(
        {
            "score": 50,
            "summary": "x",
            "strengths": [],
            "suggestions": [{"rule": "magic", "message": "y", "priority": 2}],
            "crop": None,
        }
    )

    assert a.suggestions[0].rule == "other"


def test_at_most_five_suggestions_are_kept_sorted_by_priority():
    a = Analysis.model_validate(
        {
            "score": 50,
            "summary": "x",
            "strengths": [],
            "suggestions": [
                {"rule": "lighting", "message": str(i), "priority": 3 - (i % 3)}
                for i in range(8)
            ],
            "crop": None,
        }
    )

    assert len(a.suggestions) == 5
    assert [s.priority for s in a.suggestions] == sorted(s.priority for s in a.suggestions)
