# Architecture decision records

One file per decision, numbered, never edited after acceptance (supersede instead).
Copy `0000-template.md` to start a new one.

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](0001-follow-cisco-sdl.md) | Follow Cisco's six SDL phases and seven CSDL practices, scaled down | Accepted |
| [0002](0002-python-and-typescript.md) | Python for the pipeline and API, TypeScript and React for the dashboard | Accepted |
| [0003](0003-one-postgres-database.md) | One PostgreSQL database with pgvector and PostGIS; Postgres as the job queue | Accepted |
| 0004 | RSS and GDELT as core sources; keyed APIs optional; NewsAPI free plan not used | Proposed (to write in M1) |
| [0005](0005-text-retention.md) | Full text kept privately for 30 days, extracts for 90, event records permanently; evaluation articles kept | Accepted |
| 0006 | Online embedding clustering with entity and time checks, not batch topic modelling | Proposed (to write in M6) |
| 0007 | Independence counted by origin after copy, wire, owner and attribution collapse | Proposed (to write in M7) |
| [0008](0008-geonames-lookup.md) | Plain GeoNames lookup in Postgres that prefers Canadian matches | Accepted |
| [0009](0009-extractive-summary.md) | Extractive daily summary only; no LLM API | Accepted |
| [0010](0010-local-docker-compose.md) | Local single-user deployment on Docker Compose; no public hosting in version 1 | Accepted |
| [0011](0011-rename-to-cycan.md) | Rename the project from newswatch to cycan | Accepted |
| [0012](0012-canada-cyber-focus.md) | Focus on Canada and cyber incidents, especially AI-assisted attacks | Accepted |
| [0013](0013-english-and-french.md) | English and French from the start, with small multilingual models | Accepted |
| [0014](0014-archive-links-and-names-file.md) | Text hash, Wayback and archive.today lookups, permanent cyber facts and a private link table (amends 0005) | Accepted |
| [0015](0015-archive-saves-and-link-review.md) | No automatic archive saves, and a quarterly review of person links (amends 0014) | Proposed |
