# Architecture

The desktop app, CLI, web API, and local connector share the same source adapters,
listing model, role matcher, and export engine.

```mermaid
flowchart TD
    Desktop[Desktop / Tkinter] --> Engine[Python search engine]
    CLI[Command line] --> Engine
    Browser[Browser interface] --> API[Flask API]
    Browser --> Connector[Optional loopback LinkedIn connector]
    API --> Engine
    Connector --> LinkedIn[LinkedIn adapter]
    Engine --> Sources[13 source adapters]
    Sources --> Filters[Normalize, filter, and deduplicate]
    Filters --> Results[Listings and source diagnostics]
    Results --> Excel[Verified Excel export]
    Results --> JSON[JSON search report]
```

## Core modules

| Module | Responsibility |
| --- | --- |
| `scripts/job_finder/aggregator.py` | Concurrent retrieval, source accounting, deduplication |
| `scripts/job_finder/models.py` | Shared listing representation and duplicate keys |
| `scripts/job_finder/profession_matcher.py` | Role and workplace scoring |
| `scripts/job_finder/filters.py` | Search dates, geography, workplace, and company filters |
| `scripts/job_finder/sources/` | Public API, feed, and HTML adapters |
| `scripts/job_finder/linkedin_cache.py` | Process-local cache and concurrent-fetch protection |
| `scripts/job_finder/export.py` | Sanitized Excel generation and row-count verification |
| `scripts/job_finder/report.py` | Per-source diagnostics and export status |
| `scripts/web_server.py` | Input validation, source requests, merge, and downloads |
| `web/linkedin-cache.js` | Filter-specific browser caching and stale-result handling |

## Web request lifecycle

The browser sends a bounded `/api/source` request for each selected platform,
with up to three requests in parallel. Each request completes before returning.
`/api/merge` deduplicates records, and `/api/export` creates a workbook in an
isolated temporary directory. `/api/health` exposes service status and
`/api/config` exposes supported source names and countries.

Serverless searches have tighter per-source limits than desktop/CLI searches.
See [deployment details](../DEPLOYMENT.md) for these limits and cache durations.
Process-local caches are not shared between serverless instances.

## Failures and data lifetime

A failed platform is reported independently; available platforms still complete.
Diagnostics distinguish a successful empty result from failure or partial coverage.
Desktop/CLI exports and reports are written under `output/`, which Git ignores.
Web results stay in browser memory; LinkedIn results can also be cached in browser
local storage with their fetch time. No database is required.

The optional connector binds to loopback and accepts only health checks and
LinkedIn requests from permitted origins. It uses public job endpoints through
the local connection and remains subject to the platform's access limits.
