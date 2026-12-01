# Contributing

Bug reports, source adapter improvements, and focused pull requests are welcome.
For substantial features, open an issue describing the problem and proposed behavior first.

## Development setup

Use Python 3.11 or newer and Node.js 22 for browser tests. The desktop interface
also needs Tkinter, which is included with the standard Windows Python installer.
On Ubuntu, install `python3-tk` if it is missing.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements-dev.txt
```

On macOS/Linux, activate with `source .venv/bin/activate`.

## Checks before a pull request

```powershell
python -m pytest scripts/tests -q
python scripts/check_secrets.py
node --check web/app.js
node --check web/config.js
node --check web/linkedin-cache.js
node --test scripts/tests/test_linkedin_browser_cache.mjs
```

The regression suite uses fixtures and mocked network responses. Public-board
availability is checked separately with `python scripts/probe_sources.py`; that
command uses the network and writes a report under `output/`.

## Source integrations

- Return `JobListing` records and preserve original listing URLs and source names.
- Register source labels and defaults in `scripts/job_finder/source_catalog.py`.
- Bound pagination and requests, respect retry waits, and report partial coverage.
- Keep failures isolated so other sources can finish.
- Add offline fixtures for parsing and meaningful regression tests for filtering.
- Document what the adapter can retrieve and where coverage is limited.

Keep changes focused. Never commit credentials, exported job data, local logs,
virtual environments, or packaged executables. API keys and deployment credentials
belong outside Git. The web interface uses the Flask API without a Firebase SDK key.
