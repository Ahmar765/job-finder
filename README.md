<p align="center">
  <img src="docs/assets/banner.svg" alt="Job Finder ? multi-source job search" width="100%">
</p>

<p align="center">
  <a href="https://github.com/Ahmar765/job-finder/actions/workflows/ci.yml"><img src="https://github.com/Ahmar765/job-finder/actions/workflows/ci.yml/badge.svg" alt="Automated checks"></a>
  <img src="https://img.shields.io/badge/Python-3.11%2B-3776AB?logo=python&logoColor=white" alt="Python 3.11 or newer">
  <img src="https://img.shields.io/badge/Sources-13-168C76" alt="13 supported sources">
  <img src="https://img.shields.io/badge/Export-Excel-217346?logo=googlesheets&logoColor=white" alt="Excel export">
</p>

# Job Finder

Search 13 job sources from one place, filter by role and workplace, and export
matching listings to a verified Excel workbook. Use the Windows desktop app,
the browser interface, or the command line. Source failures and partial results
are reported so you can see what each search actually covered.

[Quick start](#quick-start) ? [Platforms](#supported-platforms) ?
[Configuration](#configuration) ? [Architecture](docs/ARCHITECTURE.md) ?
[Deployment](DEPLOYMENT.md) ? [Contributing](CONTRIBUTING.md)

## What it does

- **Searches concurrently:** checks up to eight sources at once by default, with per-source progress and diagnostics.
- **Matches role variants:** recognizes QA, full-stack, and AI engineering title families while checking workplace requirements.
- **Applies useful filters:** posting dates, remote or hybrid work, country, and optional company/location preferences.
- **Combines results:** removes duplicate title/company pairs while preserving source attribution and original listing links.
- **Exports reliable workbooks:** sanitizes fetched text, verifies the saved row count, and preserves the previous export if saving fails.
- **Handles interrupted access:** bounded retries, rate-limit reporting, LinkedIn caches, and an optional local Windows connector.

The search adapters use public APIs, RSS feeds, and public pages. No job-board
login or paid search API key is required. Access and coverage depend on each source.

## Quick start

### Windows desktop

Install **Python 3.11 or newer** with Tkinter and add Python to your PATH.
Then clone the repository:

```powershell
git clone https://github.com/Ahmar765/job-finder.git
cd job-finder
```

Run `setup.bat` once, then run `start.bat`. Choose a role, location, date range,
and platforms before searching. The bundled configuration contains a saved date
window, so update it to the period you want to search.

### Local browser interface

From the repository root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements-web.txt
python scripts/web_server.py
```

Open **http://127.0.0.1:8765**. On macOS/Linux, activate the environment with
`source .venv/bin/activate`. Only the desktop interface needs Tkinter.

### Command line

With the environment active, edit `config/settings.yaml`, then run:

```powershell
python scripts/fetch_jobs.py
```

To check every supported source for a single run:

```powershell
python scripts/fetch_jobs.py --all-sources
```

On Windows, `fetch_jobs.bat` runs the saved configuration. Add `--open` to the
Python command to open the resulting workbook automatically on Windows.

## Supported platforms

| Source | Retrieval | Coverage |
| --- | --- | --- |
| LinkedIn Jobs | Public guest search and details | Role/location queries with bounded pagination |
| Remote OK | Public JSON API | Current feed |
| Remotive | Public JSON API | Current feed |
| Jobicy | Public JSON API | Role tag and geography search |
| Himalayas | Public JSON search API | Role/country queries with bounded pagination |
| We Work Remotely | Public RSS | Recent feed |
| Startup.jobs | Public RSS | Recent listings, including a remote feed |
| Wellfound | Embedded public listing data | Public landing page |
| Wellfound Remote Jobs | Embedded public listing data | Remote landing page; deduplicated with Wellfound |
| Y Combinator | Public listing cards | Public jobs page; dates may be missing |
| Arc | Embedded public listing data | Public remote jobs page |
| AI Jobs | Public listing cards | Public aijobs.ai jobs page; dates may be missing |
| Hacker News: Who Is Hiring? | Official HN Firebase API | Bounded recent threads and top-level comments |

See [source behavior and detailed limits](docs/SOURCES.md). HTML adapters can
break when public layouts change; landing-page adapters do not cover a platform's
entire database. Selecting every platform does not guarantee every job is retrieved.

## Configuration

`config/settings.yaml` is shared by desktop and CLI searches. Important settings:

| Setting | Purpose |
| --- | --- |
| `search.keywords` | Requested role names |
| `search.location` | Country or `Worldwide` |
| `search.start_date` / `search.end_date` | Inclusive posting-date window (`YYYY-MM-DD`) |
| `search.remote_only` / `search.include_hybrid` | Workplace preferences |
| `search.include_undated` | Include records whose posting date is unavailable |
| `search.exclude_pakistan` / `search.us_company_only` | Optional geography/company restrictions |
| `sources.<name>.enabled` | Include or skip a platform |
| `performance.source_workers` | Concurrent source workers (default 8) |
| `output.directory` / `output.filename` | Export destination |

With **Worldwide + Remote only**, listings that explicitly restrict remote work
to a country/region are filtered out. Listings without a stated restriction may
remain eligible; missing location information does not prove global eligibility.
Verify application requirements on the original listing.

The checked-in settings are a saved search, including optional exclusion filters.
Review these preferences before your first run. Web searches use the form values
and tighter platform limits described in [DEPLOYMENT.md](DEPLOYMENT.md).

## Results and diagnostics

Desktop and CLI searches write results under `output/`:

- An Excel workbook containing matched listings and original URLs.
- `latest_search_report.json`, including each platform's status (`ok`, `partial`, `failed`, or `disabled`), timing, counts, filter decisions, and export verification.

If Excel has the target file open, the application saves a timestamped filename
and reports that exact path. A successful search with zero matches still writes
a diagnostics report. Web searches display source status and provide an Excel download.

## Optional LinkedIn connector

When LinkedIn blocks cloud requests, run `start_linkedin_connector.bat` on the
same computer as your browser and select **Check connector** in the web app.
The connector listens on `127.0.0.1:8765` and supports LinkedIn searches only.
Close it or press Ctrl+C to stop it. The regular local web server and connector
cannot use port 8765 at the same time.

To package the standalone Windows connector, run `build_linkedin_connector.bat`.
Build dependencies are listed in `requirements-connector-build.txt`; generated
executables and ZIP archives are excluded from Git. Local requests remain subject
to LinkedIn rate limits. See [connector setup](DEPLOYMENT.md#free-local-linkedin-connector).

## Development

```powershell
python -m pip install -r requirements-dev.txt
python -m pytest scripts/tests -q
python scripts/check_secrets.py
node --check web/app.js
node --check web/config.js
node --check web/linkedin-cache.js
node --test scripts/tests/test_linkedin_browser_cache.mjs
```

GitHub Actions runs the offline Python suite on Windows and Linux with Python
3.11?3.13, plus browser JavaScript checks on Node.js 22.
To make a bounded live source check, run `python scripts/probe_sources.py`.
It writes `output/latest_source_check.json` and returns a nonzero exit code when
a source fails. Live checks depend on network availability and platform access.

```text
job-finder/
??? .github/                 # CI, issue forms, pull request template
??? config/settings.yaml     # Saved desktop/CLI search preferences
??? docs/                    # Architecture, source details, banner
??? scripts/
?   ??? job_finder/          # Adapters, matching, filtering, reports, export
?   ??? tests/               # Offline Python and browser-cache regression tests
?   ??? gui.py               # Tkinter desktop interface
?   ??? fetch_jobs.py        # CLI entry point
?   ??? web_server.py        # Flask API and local web entry point
?   ??? linkedin_connector.py
??? web/                     # Browser interface
??? app.py                   # WSGI entry point
??? Dockerfile               # Container deployment
??? DEPLOYMENT.md            # Hosting and connector instructions
```

Read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a change and
[SECURITY.md](SECURITY.md) for private vulnerability reporting.

## Deployment

The repository includes Firebase Hosting, Vercel, Docker, and Render configuration.
Existing hostnames describe the current installation; configure your own projects
and permitted origins before deploying a separate copy. The frontend needs no Google API key.
See [DEPLOYMENT.md](DEPLOYMENT.md) for setup, limits, and verification.

Maintained by [Ahmar765](https://github.com/Ahmar765).
