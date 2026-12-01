"""The explicit worldwide remote filter must not change unfiltered searches."""
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from job_finder.filters import apply_filters
from job_finder.models import JobListing


def listing(location):
    return JobListing(title="QA Engineer", company="Acme", location=location,
                      remote="Remote", posted="2026-09-01",
                      url="https://example.com/job", source="Example")


@pytest.mark.parametrize("location", [None, "", "United States"])
def test_country_specific_job_survives_without_worldwide_selection(location):
    search = {"keywords": ["QA Engineer"], "remote_only": True}
    if location is not None:
        search["location"] = location
    assert apply_filters([listing("United States")], {"search": search})


def test_explicit_worldwide_remote_search_rejects_country_restriction():
    search = {"keywords": ["QA Engineer"], "location": "Worldwide", "remote_only": True}
    diagnostics = {}
    assert not apply_filters([listing("United States")], {"search": search}, diagnostics)
    assert diagnostics["Example"]["location"] == 1


def test_worldwide_keeps_unrestricted_remote_job():
    search = {"keywords": ["QA Engineer"], "location": "Worldwide", "remote_only": True}
    assert apply_filters([listing("Worldwide")], {"search": search})


def test_worldwide_without_remote_filter_keeps_country_specific_job():
    search = {"keywords": ["QA Engineer"], "location": "Worldwide", "remote_only": False}
    assert apply_filters([listing("United States")], {"search": search})
