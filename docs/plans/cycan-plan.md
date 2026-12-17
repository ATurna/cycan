# Cycan: Canadian and cyber news event detection, engineering plan

Version 0.2 · 2026-12-16 · Source of truth for this repo's plan

## Summary

Cycan is a self-hosted dashboard focused on Canada and on cyber incidents, especially attacks reported as AI-assisted. It pulls English and French news from RSS feeds and news APIs, groups articles into events across both languages, and raises an alert when several **independent** outlets start reporting the same developing event. That corroboration signal is the core of the product; topic tags, entities, places and daily summaries all feed it.

- **Recommended stack:** Python 3.12 pipeline and FastAPI service, PostgreSQL with pgvector and PostGIS, a React and TypeScript dashboard, all run with Docker Compose.
- **Process:** the plan follows the six phases of Cisco's published Secure Development Lifecycle (Plan, Develop, Validate, Launch, Operate, Monitor) and its CSDL practices, scaled down. Where Cisco does not publish how it does something, the plan says the practice is inferred.
- **Status:** version 0.2 records the decisions of 2026-12-16 (ADR-0005, 0008, 0009, 0011, 0012, 0013). Lines marked **Default** are still picks to confirm; the remaining choices are listed under Open questions.

### Lifecycle and gates

```mermaid
flowchart TD
    P["Plan<br/>Threat modeling and security requirements<br/><i>Requirements FR/NFR/SR, threat model v0, ADRs, source registry</i>"]
    D["Develop<br/>Secure modules and static analysis<br/><i>Branch + plan file per milestone; Semgrep, Bandit, ruff, mypy; CodeGuard rules</i>"]
    V["Validate<br/>Security vulnerability testing<br/><i>Parser fuzzing, ZAP baseline scan, evaluation on eval/v1</i>"]
    L["Launch<br/>Security readiness criteria<br/><i>Release checklist, CycloneDX SBOM, README, evaluation report</i>"]
    O["Operate<br/>Security and operational management<br/><i>Health page, backups, key rotation, monthly dependency updates</i>"]
    M["Monitor<br/>Continuous monitoring and updates<br/><i>Metrics, drift watch, audit alerts</i>"]
    P -->|"G1 Design review: SRs and threats agreed"| D
    D -->|"G2 Merge: CI green, no high findings"| V
    V -->|"G3 Quality: metrics meet targets"| L
    L -->|"G4 Release: your sign-off"| O
    O --> M
    M -->|"findings feed back"| P
```

Phase names and their labels are Cisco's, from its [value chain security overview](https://www.cisco.com/c/dam/en_us/about/doing_business/trust-center/docs/cisco-value-chain-security-overview.pdf). Cisco does not publish its gate criteria, so the four gates are this plan's own, modelled on Cisco's statement that CSDL compliance is a stop-ship requirement.

## Purpose and intelligence requirements

The system exists to answer one question quickly: **what is starting to happen in Canada and in cyberspace, where, and how sure are we?** Canadian events and cyber incidents anywhere come first; other world news is kept only as context. An open-source intelligence (OSINT) analyst should be able to open the dashboard each morning and see new events ranked by how many independent sources confirm them.

**Users (Default):**

| User | Need | Example |
| --- | --- | --- |
| Analyst (primary) | Spot emerging events early and judge how well they are confirmed | A ransomware attack on a Canadian hospital reported by one local French outlet, then by three national outlets in both languages within two hours |
| Reviewer | See sound engineering, testing and security practice | Reads the repo, the decision records and the evaluation report |
| Briefing reader | A short daily product they can read in five minutes | The 07:00 daily summary |

**Priority intelligence requirements (PIRs).** In intelligence practice, collection is driven by a short list of standing questions. The system is built to answer these:

1. Which events in Canada, and which cyber incidents anywhere, appeared in the last 24 hours, and which are still growing?
2. How many independent sources report each event, in which languages, and when did each first report it?
3. Where is each event happening (province or country, region, coordinates), and does it affect Canada?
4. Which people, organizations, places, threat actors, malware and vulnerabilities keep recurring across events this week?
5. What changed since yesterday's summary?
6. Which cyber incidents are reported as AI-assisted, which AI tools are named, and who makes that claim?

Each feature in this plan traces back to at least one PIR, and the evaluation plan measures how well each PIR is answered. PIR framing comes from general intelligence practice, not from Cisco.

## Scope and non-goals

Version 1 is a single-user system that runs on your own machine, reads only public news, and stores article metadata and short extracts rather than republishing full text.

**In scope for version 1:**

- Canada and cyber incidents, with AI-assisted attacks tracked as their own flag (ADR-0012)
- Ingest 50 to 150 RSS feeds plus GDELT and one keyed news API
- English and French articles from the start; language detected per article (ADR-0013). Articles in other languages are stored with their detected language but not enriched or clustered
- The six features you listed, with the corroboration detector as the centrepiece
- A web dashboard: event list, event detail, map, entity view, daily summary
- Evaluation against a small hand-labelled dataset

**Non-goals for version 1:**

- Social media (X, Telegram, Reddit). Different terms, different trust model; a later phase at most.
- Truth judgement. The system measures **independent reporting**, not whether a claim is true. The UI says so. The same holds for "AI-assisted": the system records that a source says so, not that it is.
- Any LLM API, and any LLM-written text (ADR-0009).
- Machine translation. Articles and summary sentences are shown in their original language.
- Threat intelligence beyond news: no indicator feeds, malware samples, leak sites or dark web sources.
- Multi-user accounts, roles or a public deployment.
- Paid data sources. Free tiers only, unless you decide otherwise.
- Cycan uses publicly available sources only. Nonpublic data and systems are out of scope.

## Requirements

Every requirement has an ID so tests, commits and decision records can point at it. Targets are first guesses to confirm after the first two weeks of real data.

**Functional requirements**

| ID | Requirement | PIR |
| --- | --- | --- |
| FR-1 | Poll each RSS feed on its own schedule (default 15 min), honouring ETag and Last-Modified headers | 1 |
| FR-2 | Pull GDELT and one keyed news API on schedules that stay inside their published limits | 1 |
| FR-3 | Normalise every item to one article record; drop exact and near-duplicate copies | 2 |
| FR-4 | Tag each article with one or more subject categories from a fixed list, including cyber subcategories, and flag articles that report an attack as AI-assisted | 1, 6 |
| FR-5 | Extract people, organizations and places in English and French; resolve places to coordinates, preferring Canadian matches | 3, 4 |
| FR-6 | Link the same real-world entity across articles under one ID | 4 |
| FR-7 | Group articles about the same event into one cluster, whether English or French, updated as new articles arrive | 1, 2 |
| FR-8 | Score each cluster for independent corroboration and alert when it crosses a threshold | 2 |
| FR-9 | Produce an extractive daily summary with citations to source articles | 5 |
| FR-10 | Dashboard: event list, event detail with source timeline, map, entity view, summary | all |
| FR-11 | Extract cyber entities: threat actors, malware, CVE identifiers and AI tools | 4, 6 |
| FR-12 | Detect the language of each article and route it to the matching models | 1, 2 |
| FR-13 | Save a SHA-256 of the normalised text and the extractor version at ingest; a day later, for event articles only, find a Wayback copy (requesting a save is off by default, ADR-0015), look up an archive.today backup link for free sources, and show a mismatch as "differs" (ADR-0014) | 2 |
| FR-14 | Keep paywalled articles as headline, summary, link and Wayback link, without bypassing the paywall; count them toward the alert; label "Paywalled, only source"; make a government or free source primary when one joins (ADR-0014) | 1, 2 |
| FR-15 | Keep CVEs, malware, threat-actor groups, categories and dates on events permanently; show no person's name there (ADR-0014) | 4, 6 |
| FR-16 | Build a private local table that links people to the organizations, threat actors and groups they are mentioned with: person, event ID, group, source article link; filled by entity extraction from ingested articles only (ADR-0014) | 4 |

**Non-functional requirements**

| ID | Requirement | Target (Default) |
| --- | --- | --- |
| NFR-1 | Time from an article being published to it appearing in a cluster | under 20 min at the 95th percentile |
| NFR-2 | Throughput on one machine, CPU only | 5,000 articles per day |
| NFR-3 | Clustering quality on the labelled set | B-cubed F1 of at least 0.80 |
| NFR-4 | Corroboration alert quality on the labelled set | precision at least 0.80, recall at least 0.70 |
| NFR-5 | Reproducible runs | one command starts everything; pinned dependencies; seeded models |
| NFR-6 | Source etiquette | never exceed a source's published limit; identify with a generic user agent |
| NFR-7 | Storage | 90 days of articles under 20 GB, including 30 days of full text |
| NFR-8 | Peak memory of the whole stack, so it fits a modest machine | under 5 GB, measured in M5 and M6 |

Security requirements are in the Security section, as Cisco's lifecycle treats them as their own baseline.

## Data sources

RSS feeds and GDELT carry version 1 for free; keyed APIs fill gaps, but their free tiers are small and most forbid production or commercial use. Limits below were read from each provider's page on 2026-12-14 and should be rechecked before you build against them.

| Source | What it gives | Free-tier limits | Terms to respect | Role |
| --- | --- | --- | --- | --- |
| Publisher RSS and Atom feeds | Headline, link, summary, time, sometimes full text | Set by each site | Each site's terms and robots.txt; store extracts, link to the original | Primary, near real time |
| [GDELT DOC 2.0 API](https://blog.gdeltproject.org/gdelt-doc-2-0-api-debuts/) | Full-text search of world news, 65 languages machine-translated, JSON output | Rolling 3-month window; up to 250 articles per query | [Free for any use, but cite GDELT and link to it](https://www.gdeltproject.org/about.html) | Breadth; queries limited with the `sourcecountry` and `sourcelang` operators to Canadian outlets, and to English and French cyber coverage |
| [The Guardian Open Platform](https://docs.airbyte.com/integrations/sources/the-guardian-api.md) | Guardian articles with tags and full body | 1 call per second, 500 per day | Developer key terms; non-commercial | Labelled training text (Guardian tags map to top-level categories). English only, so French relies on multilingual embeddings |
| [GNews](https://gnews.io) | Search across many outlets | 100 requests per day, 10 articles each | Non-commercial on free plan | Optional extra coverage |
| [NewsAPI.org](https://newsapi.org/pricing) | Search across many outlets | 100 requests per day, 24-hour delay | Developer plan is for development only, not staging or production "including internally" | Not recommended: the delay defeats early detection |
| Wayback Machine | Archived copies of event articles; saves one on request, off by default (ADR-0015) | Check in M2 | Terms, robots.txt and rate limits, checked in M2 | Backup link and text comparison (ADR-0014) |
| archive.today | Existing copies only | No official API found | Terms and robots.txt, checked in M2; skipped if they forbid lookups | Unverified backup link for free sources (ADR-0014) |

**Source registry.** Every source gets a row in a hand-kept registry: outlet name, domain, owner group, country, language, type (wire, national, local, trade, vendor, aggregator, government), and how much it republishes wire copy. The corroboration detector depends on this registry, so it is versioned in git and reviewed like code. M1 starts with the agreed 29 feeds from 18 owners. CSE and its Canadian Centre for Cyber Security share one owner ID, so they never count as two independent sources. Whether a feed responds is recorded separately from whether it is approved for collection, and only approved feeds are collected. **Default:** grow later toward about 60 sources in the mix below.

| Group | Share | Candidates to check in M1 (none confirmed yet) |
| --- | --- | --- |
| Canadian, English | about 22 | CBC News, Global News, CTV News, The Globe and Mail, National Post, Toronto Star, regional dailies in each province and the North |
| Canadian, French | about 16 | Radio-Canada, La Presse, Le Devoir, TVA Nouvelles, Le Journal de Montréal, regional dailies, francophone outlets outside Quebec |
| Cyber trade press | about 8 | BleepingComputer, The Record, SecurityWeek, The Hacker News, Krebs on Security |
| Government advisories | about 5 | Canadian Centre for Cyber Security, CISA, RCMP, Office of the Privacy Commissioner of Canada |
| Security vendor research | about 4 | Picked in M1; each one is an interested party, so it is typed `vendor` |
| Wires and international | about 5 | The Canadian Press, La Presse Canadienne, Reuters, Associated Press, AFP, where a public feed exists |

Each candidate needs your approval, a working feed, and its terms, robots.txt and owner checked at the source before it enters `sources/registry.yaml`. The Cyber Centre lists [English RSS feeds](https://www.cyber.gc.ca/en/rss-feeds) for its advisories and news; a French version is expected but not confirmed.

**Collection etiquette.** One polite fetcher with per-host rate limits, conditional GET, back-off on errors, and a generic user agent that names the project but not you. No paywall bypass and no scraping of sites whose terms forbid it.

## Architecture

The system is a staged pipeline around one PostgreSQL database: collectors write raw items, workers enrich and cluster them, and a read-only API serves the dashboard. Each stage is a separate process with one job, so you can test, restart and replace it on its own.

```mermaid
flowchart TD
    subgraph internet["Internet (untrusted)"]
        RSS["RSS and Atom feeds"]
        GDELT["GDELT DOC 2.0"]
        APIS["Keyed news APIs (optional)"]
    end
    subgraph machine["Your machine (localhost only, Docker Compose)"]
        COL["Collector<br/>rate limits, conditional GET, safe XML,<br/>private-address block, size caps"]
        DEDUP["Normalise and dedup<br/>language detection,<br/>copy families: MinHash, wire, owner"]
        ENRICH["Enrich (English and French)<br/>entities, cyber entities, places, categories"]
        CLUSTER["Cluster<br/>online, cross-language, last 72 hours"]
        CORR["Corroborate<br/>count origins, score, alerts"]
        PG[("PostgreSQL 16<br/>pgvector + PostGIS + GeoNames + job queue")]
        API["API (FastAPI, read-only role)"]
        SUM["Daily summary job"]
    end
    subgraph browser["Browser on localhost"]
        UI["Dashboard (React)"]
    end
    RSS --> COL
    GDELT --> COL
    APIS --> COL
    COL --> DEDUP --> ENRICH --> CLUSTER --> CORR
    DEDUP <--> PG
    ENRICH <--> PG
    PG --> API --> UI
    SUM <--> PG
```

Everything from the internet passes the collector's checks before it is stored; the browser only ever talks to the read-only API.

**Design rules (Default):**

- **Postgres is the queue.** Work items sit in a jobs table and workers claim them with `SELECT … FOR UPDATE SKIP LOCKED`. No Redis or Kafka until a measured need appears.
- **Raw is kept for 30 days, derived is rebuildable.** Raw feed payloads and full article text are stored once in a private table; every derived table (entities, clusters, scores) can be rebuilt from them by re-running the pipeline with a model version tag. After 30 days the full text is deleted and older rows keep the results of the model that made them. After 90 days only event-level records remain, permanently and without article text: sources, links, hashes, archive links, CVEs, malware, threat-actor groups, categories and dates. Articles in the evaluation set keep their full text, so new models are always scored on the same data (ADR-0005).
- **Untrusted input stays in its lane.** Fetched HTML and text never reach a shell, a template without escaping, or an LLM prompt without being marked as data (version 1 has no LLM prompts).
- **The API is read-only to the dashboard.** Only workers write. The dashboard has no route that changes pipeline state except acknowledging alerts. Possible translations are reviewed with a local command that runs under the worker role, not through the API.

## Processing approach by feature

Each feature starts with the simplest method that can be measured, and moves up only when the evaluation shows it falls short. All models run locally on CPU; no article text leaves your machine.

| Feature | Version 1 method (Default) | Upgrade if it falls short | Tools | Measured by |
| --- | --- | --- | --- | --- |
| Language detection | Small offline detector on title and extract, limited to English, French and other; fall back to the source's registry language when the text is too short | Larger detector | Chosen in M2, with your approval before install | Accuracy on the labelled articles |
| Text extraction | Use feed text; fetch the page only when the feed has a summary alone and the source's terms allow it. Entities, copy detection and credits read the full body; embeddings read the title and 1,000-character extract | Per-site extraction rules | [trafilatura](https://github.com/adbar/trafilatura) (Apache 2.0) | Spot-check 50 pages per month |
| Categorise by subject | Multilingual embeddings plus a logistic regression trained on Guardian section tags mapped to the top-level categories, applied to both languages; English and French keyword rules for cyber subcategories and the AI-assisted flag | Hand-labelled French and cyber training articles | scikit-learn, sentence-transformers | Macro F1 on 300 labelled articles, reported per language |
| Named entities | Pretrained English and French NER for people, organizations, places | Multilingual zero-shot NER | spaCy [en_core_web_md](https://huggingface.co/spacy/en_core_web_md) (MIT) and [fr_core_news_md](https://huggingface.co/spacy/fr_core_news_md) (LGPL-LR); upgrade: [GLiNER multi v2.1](https://huggingface.co/urchade/gliner_multi-v2.1) (Apache 2.0, 1.16 GB) | Entity F1 on 100 articles, reported per language |
| Cyber entities | CVE identifiers by pattern; threat actors and malware from MITRE ATT&CK names and aliases; AI tools from a hand-kept list in git. Ambiguous names (common words such as "Play") count only with cyber context nearby | GLiNER on cyber-tagged articles, to catch names not on any list | spaCy matcher, [MITRE ATT&CK](https://attack.mitre.org/resources/legal-and-branding/terms-of-use/) (free with its copyright notice) | F1 per type on the 100 entity articles |
| Geographic references | Look up place names in a GeoNames table in Postgres (English and French names). Rank by explicit cue first ("London, Ont.", "Paris, France"), then Canadian match, then population; store a confidence score; pick the article's main location | Event-level location voting across all articles in a cluster | [GeoNames](https://download.geonames.org/export/dump/readme.txt) (CC BY 4.0): all Canadian places, world cities over 500 people, English and French alternate names | Accuracy within 161 km on 100 articles |
| Recurring entities | Normalise names, keep an alias table, merge candidates by name similarity plus shared context | Link to Wikidata IDs | rapidfuzz, embeddings | Pairwise merge precision and recall |
| Cluster same-event articles | Online clustering: embed each article, compare with clusters active in the last 72 hours, join if similarity and shared entities pass thresholds, else start a new cluster; nightly merge pass. Same-language and cross-language pairs have separate thresholds | Larger embedding model (bge-m3, 2.27 GB) or a cross-encoder for borderline pairs | sentence-transformers with [multilingual-e5-small](https://huggingface.co/intfloat/multilingual-e5-small) (MIT, 471 MB, 384 dimensions, 512 tokens), pgvector | B-cubed F1 (NFR-3), also reported for bilingual events |
| Daily summary | Extractive: top events by corroboration score and growth, each with lead sentences quoted in their original language and a source list; Canadian and cyber events first | Better sentence selection; no LLM (ADR-0009) | Template | Human rating against a checklist |

**Category list (Default).** Top level: politics and government, public safety and justice, defence and security, cyber, economy and business, health, environment and disasters, technology and science, infrastructure and transport, society and culture, international, sport. Under cyber: ransomware, data breach, vulnerability, state-linked activity, fraud and phishing, deepfakes and disinformation, critical infrastructure, enforcement and policy.

**AI-assisted flag.** Set when an article says attackers used AI (for example generated phishing, voice cloning, deepfakes, AI-written malware or automated intrusion), with the matching sentence stored as evidence. It does not cover attacks *on* AI systems or defenders using AI; those are the main false positives to test.

**Why online clustering and not a batch topic model.** News arrives continuously and an event must be detected while it is still small. A topic model such as BERTopic is useful for weekly theme reports, but it groups by subject ("elections") rather than by event ("the 14 December vote recount in county X"). **Default:** BERTopic stays out of version 1.

**Model versioning.** Every derived row records the model and threshold version that produced it, so a change can be evaluated against the previous one on the same raw data before it goes live.

## Independent-source corroboration detector

The detector counts **independent origins**, not articles: thirty newspapers printing the same Associated Press story are one origin, and so are two outlets owned by the same group running the same piece. An event is flagged as corroborated when enough origins report it on their own within a short window.

**Step 1: collapse copies into families.** Articles are grouped before anything is counted.

1. **Exact copies:** same canonical URL (tracking parameters stripped) or same hash of the normalised body.
2. **Near copies:** MinHash signatures over 5-word shingles with locality-sensitive hashing; Jaccard similarity of 0.8 or more puts two articles in one copy family. Tool: datasketch.
3. **Wire copy:** a credit or dateline pattern (for example "(AP)", "Reuters", "The Canadian Press", "La Presse Canadienne", "With files from", "Avec des informations de"), or high overlap with an article from a wire source in the registry, marks the article as that wire's origin.
4. **Same owner:** outlets with the same owner group in the source registry count as one origin for that event. CBC and Radio-Canada are one owner.
5. **Attribution:** an article whose key sentences say "according to Reuters" or "Reuters reported" is derivative of that origin, not new confirmation. French phrases ("selon", "a rapporté") are covered too. The same rule applies when several outlets repeat one government advisory or one security vendor's report: the advisory or report is the origin. This guards against circular reporting.
6. **Possible translation:** MinHash cannot match a French article to the English text it was translated from. A cross-language pair with very high embedding similarity and the same names and figures gets the reason code `possible_translation` and is not counted until you review it.

**Step 2: score each event.** Within a cluster, each origin contributes its source weight once, and more if it adds new detail that earlier origins did not have (new named entities, new numbers, new quotes). This rewards outlets doing their own reporting.

```latex
S(e,t) = \sum_{o \in O_e(t)} w_{type}(o) \cdot (1 + \lambda \cdot novelty(o))
```

Here O is the set of independent origins reporting event e up to time t, w is a weight by source type (wire 1.0, national 1.0, government 1.0, local 0.8, trade 0.8, vendor 0.5, aggregator 0), novelty is the share of the origin's entities and figures not seen earlier in the cluster, and lambda is 0.5. All values are Defaults to tune on the labelled set.

**Step 3: track the event's state.** States move forward as evidence arrives and fall back to Fading when no new origin appears for 24 hours.

1. **Single source:** one origin.
2. **Emerging:** two origins, or one origin plus fast growth in copies.
3. **Corroborated:** three or more independent origins from at least two owner groups within 6 hours of the first report. This transition raises the alert.
4. **Established:** eight or more origins, or reporting in two or more countries.

**What the analyst sees.** Each event shows a source timeline: who reported first, which later articles were copies, wire or attribution, and why each counted or did not. An analyst must be able to check the system's reasoning, so every independence decision is stored with its reason code.

**Known limits.** Independence is estimated, not proven: outlets can share an unnamed source, and ownership data goes stale. Cyber incidents often rest on one advisory, vendor report or victim statement, so many real ones will stay at Single source or Emerging; that is the honest answer, not a failure. Uncounted possible translations can also delay an alert until reviewed. The registry and the reason codes make those errors visible and correctable.

## Data model

Seventeen tables in PostgreSQL carry version 1. Raw rows are never edited, only expired; derived tables carry a `model_version` column so they can be rebuilt and compared.

| Table | Key columns | Notes |
| --- | --- | --- |
| `source` | id, name, domain, owner\_group, country, language, type, wire\_dependence, active | The source registry; seeded from a YAML file in git |
| `feed` | id, source\_id, url, kind (rss, gdelt, api), poll\_interval, etag, last\_modified, last\_status | One source can have several feeds |
| `raw_item` | id, feed\_id, fetched\_at, payload (jsonb), payload\_sha256, body\_text, eval\_hold (bool) | Private, never served by the API. Payload and full text deleted after 30 days unless `eval_hold` marks an evaluation article |
| `article` | id, raw\_item\_id, source\_id, canonical\_url, title, published\_at, first\_seen\_at, lang, lang\_confidence, extract (first \~1,000 characters), body\_sha256, minhash, embedding (384-dimension vector), categories (text\[\]), ai\_assisted (bool), ai\_evidence, extractor\_version, paywalled (bool) | Extract only; full text lives in `raw_item`. `body_sha256` is the hash of the normalised text. After 90 days the row is stripped to source, link, times, hash, extractor version and paywall flag, which the event timeline needs |
| `copy_family` | id, origin\_article\_id, kind (exact, near, wire, owner, attribution) | Groups copies under the article that first carried the story |
| `entity` | id, kind, canonical\_name, wikidata\_id, aliases (text\[\]), external\_id | Kinds: person, organization, place, threat\_actor, malware, cve, ai\_tool. Aliases hold English and French names; `external_id` holds a CVE or ATT&CK ID |
| `mention` | article\_id, entity\_id, span\_start, span\_end, confidence, model\_version | Links articles to entities |
| `place` | id, geonames\_id, name, country\_code, admin1, geom (PostGIS point) | Resolved locations |
| `geoname` | geonames\_id, name, alt\_names (en, fr), country\_code, admin1, feature\_code, population, geom | Reference data loaded from GeoNames; not derived from articles |
| `event` | id, state, first\_seen\_at, last\_seen\_at, centroid (vector), main\_place\_id, score, model\_version | One row per cluster; kept permanently |
| `event_article` | event\_id, article\_id, origin\_id, counted (bool), reason\_code, reviewed\_at, joined\_at | Why each article did or did not count toward independence; kept permanently |
| `event_fact` | event\_id, kind (cve, malware, threat\_actor, category, date), value | Kept permanently; never holds a person's name |
| `person_link` | person\_name, event\_id, group\_name, article\_url | Private: closed to the API role, outside the 90-day cleanup, reviewed every quarter (ADR-0015). Exactly these four fields (PV-2) |
| `archive_copy` | article\_id, service (wayback, archive\_today), url, captured\_at, status (pending, found, requested, unavailable), comparison (same, differs, not\_compared), checked\_at | Links kept permanently; text of the copy is never stored |
| `alert` | id, event\_id, raised\_at, from\_state, to\_state, acknowledged\_at | Raised on state change to Corroborated |
| `daily_summary` | date, body\_md, event\_ids, model\_version, generated\_at | Stored output; links back to events. `body_md` quotes articles, so it is deleted after 90 days |
| `job` | id, kind, payload, status, attempts, run\_after, locked\_by | The work queue |

The last three, `alert`, `daily_summary` and `job`, serve operations. After 90 days, people's names are kept only in `person_link` (ADR-0014), and wherever an article link contains one. Schema changes go through Alembic migrations, reviewed like code.

## Tech stack

Python runs the pipeline because the NLP and geoparsing tools live there; TypeScript runs the dashboard because it adds type safety in the browser. One database does storage, vectors, geography and the job queue, which keeps the moving parts few.

| Layer | Choice (Default) | Why | Alternative considered |
| --- | --- | --- | --- |
| Language, pipeline and API | Python 3.12, FastAPI, Pydantic | Best NLP ecosystem; typed request and response models | Node: weaker NLP libraries |
| Package management | uv with a lockfile | Fast, reproducible installs; hashes pinned | pip-tools |
| Database | PostgreSQL 16 with pgvector and PostGIS | Vectors, geography and relational data in one place; easy to back up | Separate vector store: one more service to secure |
| Queue and scheduling | Postgres jobs table plus a small scheduler process | No extra service; enough for 5,000 articles a day | Celery with Redis, later if load needs it |
| Geocoding | GeoNames tables in Postgres | No extra service; fits a modest machine | Mordecai 3 with Elasticsearch: more accurate in context, too heavy |
| Language models | multilingual-e5-small and two spaCy pipelines, all local | About 560 MB of model files in total; covers English and French | bge-m3 and GLiNER: 3.4 GB of model files |
| Dashboard | React, TypeScript, Vite, MapLibre GL for the map | Typed, widely used tools; open-source map with no key | Server-rendered pages: harder to make interactive |
| Runtime | Docker Compose on Linux | One command up and down; same on any machine | Bare services: harder to reproduce |
| Quality and security tooling | ruff, mypy, pytest, Playwright, Semgrep, Bandit, pip-audit, npm audit, gitleaks, Syft for the SBOM | Covers lint, types, tests, static analysis, dependency and secret checks | Commercial scanners: not needed |
| CI | GitHub Actions on a private repo | Runs every gate on every push | Local hooks only: easy to skip |

The target is a modest machine, so memory is the main constraint (NFR-8). File sizes are not memory use: M5 and M6 measure the real peak, and enrichment runs in batches so models need not all be loaded at once.

## Security, threat model and legal

Security work follows the seven practices Cisco lists on its [CSDL process page](https://www3-realm.cisco.com/web/about/security/cspo/csdl/process.html), each turned into a concrete artifact in the repo. The biggest risk in this system is hostile content arriving through the feeds, so most controls sit at the ingestion boundary.

| Cisco CSDL practice | What Cisco says it does | This project's artifact |
| --- | --- | --- |
| Product Security Requirements (Product Security Baseline) | Internal baseline plus market requirements every product must meet | `docs/security/baseline.md`: the SR list below, each with a test or check |
| Third-Party Security | Tracks third-party software centrally and alerts teams to known vulnerabilities | Lockfiles, a CycloneDX SBOM from Syft on every release, pip-audit, npm audit and a container image scan in CI, Dependabot alerts and updates |
| Secure Design | Secure design principles and threat modelling | `docs/security/threat-model.md` with a data-flow diagram and STRIDE table, reviewed at each milestone |
| Secure Coding | Training, safe libraries, guidelines, checks in review | Project CodeGuard rules; review checklist in the PR template |
| Secure Coding Standards | Documented, enforceable rules applied across the project | `docs/standards/coding.md`, enforced by ruff, mypy strict and ESLint |
| Secure Analysis | Static analysis; high-priority findings must be fixed | Semgrep and Bandit in CI; any high finding blocks merge |
| Vulnerability Testing | Robustness testing, attack tools, web application scanning | Fuzz the feed parser with malformed RSS, XML and HTML; OWASP ZAP baseline scan of the dashboard before each release |

[Project CodeGuard](https://github.com/cosai-oasis/project-codeguard) is Cisco's open security ruleset, now maintained by the Coalition for Secure AI. This project follows version 2.0.0.

**Security requirements (baseline)**

| ID | Requirement |
| --- | --- |
| SR-1 | Parse XML with entity expansion disabled (defusedxml) to block XML bombs and external entity attacks |
| SR-2 | Fetch only http and https URLs; block private, loopback and link-local addresses to prevent server-side request forgery |
| SR-3 | Cap response size (5 MB), redirects (5) and time (20 s) per fetch |
| SR-4 | Escape all article text in the dashboard; strict Content Security Policy; never render feed HTML |
| SR-5 | Mark article text as untrusted data in any LLM prompt; the summary may only cite article IDs from the cluster, checked after generation. No LLM is used in version 1 (ADR-0009); this stays as a guard |
| SR-6 | API keys only in an untracked `.env` file; gitleaks in CI; no secrets in logs |
| SR-7 | Services bind to localhost; the database is not exposed outside Docker |
| SR-8 | Database roles: workers write, API reads, no superuser at runtime |
| SR-9 | Every dependency pinned with hashes; no install from unpinned sources |

**Threat model summary (STRIDE)**

| Threat | Example | Control |
| --- | --- | --- |
| Spoofing | A fake site imitates a trusted outlet's feed | Feeds come only from the registry; domain must match the source |
| Tampering | Planted copies inflate an event's source count | Copy families, owner groups and the registry decide independence, not article counts; possible translations are not counted until reviewed |
| Repudiation | Unclear why an alert fired | Every independence decision stored with a reason code |
| Information disclosure | API keys leak through git or logs | SR-6, SR-7 |
| Denial of service | A huge or endless feed stalls workers | SR-3, per-host rate limits, job time-outs |
| Elevation of privilege | Malicious article text steers an LLM or injects script into the page | SR-4, SR-5 |

**Data handling and legal (not legal advice).**

- **Copyright:** show only headlines, links and short extracts, and link to the original in every view and in summaries. Full text is kept privately for 30 days for processing, then deleted; only evaluation articles keep it longer. It is never displayed, exported or committed to git (ADR-0005).
- **Terms of service:** follow each API's terms (GDELT, GeoNames and MITRE ATT&CK attribution; NewsAPI and GNews free plans are not for commercial use) and each site's robots.txt.
- **People in the news:** private individuals named in articles are personal information. Keep 90 days of articles, then delete headlines, extracts, embeddings, mentions, evidence sentences and summary text. Event-level records are kept permanently with no article text: the event, its sources and links, timeline, corroboration score, reason codes, CVEs, malware, threat-actor groups, categories and dates. A private local table also keeps which people were mentioned with which organizations, threat actors and groups, with the source link and no status, charge or role, because a co-mention does not show involvement (ADR-0014). Privacy requirements PV-1 to PV-5 are in the security baseline. Evaluation articles are the exception and are kept whole.
- **Victims and suspects:** cyber incident reports name victims and attribute attacks. The dashboard shows attribution as a source's claim, with the source named.

## Testing and evaluation

Code correctness is proven by tests; model quality is proven by a replay of real, labelled news. Both run in CI, and a drop in either blocks a merge.

**Test layers**

| Layer | What it covers | Tools |
| --- | --- | --- |
| Unit | Parsers, URL canonicalisation, MinHash, scoring formula, state transitions | pytest |
| Property-based | Parsers never crash on random or malformed input; scores never fall when an independent origin is added | Hypothesis |
| Source contract | Each adapter against recorded real responses, so tests never call live APIs | Recorded fixtures (VCR-style) |
| Integration | Full pipeline against a throwaway Postgres in a container | pytest with Testcontainers |
| End-to-end | Dashboard flows: open event, read source timeline, acknowledge alert | Playwright |
| Evaluation | Model and threshold quality on the labelled set (below) | A `make eval` script that writes a report |

**Replay harness.** The pipeline can replay stored raw items in their original time order at high speed. This tests the online behaviour (when an event would have been flagged) rather than batch results, and makes every evaluation repeatable.

**Labelled dataset plan (Default)**

1. Collect two weeks of real data with the milestone 2 pipeline (roughly 10,000 to 20,000 articles).
2. Pick 60 events of mixed size and subject, plus 40 one-off stories as distractors. At least 20 of the 60 events have both English and French articles, and (Default) at least 20 are cyber incidents. If two weeks of data hold too few, collect longer rather than lower the quota.
3. For each event, label which articles belong to it, and for each article whether it is an independent origin, a copy, wire, same-owner or attribution, with the time you judge the event became corroborated.
4. Label 300 articles for subject category and the AI-assisted flag, and 100 for entities, cyber entities and places. At least a third of each set is French.
5. Relabel a random 10% a week later and report the agreement rate.
6. Freeze the set as `eval/v1`, never tune on its test half (70/30 split by event), and add new sets rather than editing old ones. Its articles keep their full text in the private table; git holds only labels, article IDs and hashes.

**Metrics**

| Feature | Metric | Version 1 target |
| --- | --- | --- |
| Clustering | B-cubed precision, recall, F1 | F1 at least 0.80 overall; bilingual events reported separately, target set after the first run |
| Corroboration alerts | Precision and recall of the Corroborated state against labels | 0.80 and 0.70 |
| Early warning | Median lead time between the alert and the event's tenth article | Positive; report the number |
| Independence decisions | Accuracy of origin labels | At least 0.85 |
| Language detection | Accuracy on English and French articles | At least 0.98 |
| Categories | Macro F1, overall and per language | At least 0.70 overall |
| AI-assisted flag | Precision and recall | Report the numbers; likely too few examples for a firm target |
| Entities and places | Entity F1, overall and per language; place accuracy within 161 km | 0.75 and 0.80 |
| Cyber entities | F1 per type (threat actor, malware, CVE, AI tool) | CVE at least 0.95; others reported, target set after the first run |
| Daily summary | Checklist score: every sentence quoted from a cited article, no event outside the clusters, top 5 events present | 100% citation, no invented events |

If a target turns out unrealistic after the first real evaluation, change it in a decision record rather than quietly.

## Observability

The system watches itself with structured logs, a handful of metrics and a health page, so a silent feed or a stalled worker shows up within one polling cycle. This maps to Cisco's Operate and Monitor phases.

- **Logs:** JSON logs with a request or job ID on every line; no article text or secrets in logs.
- **Metrics (Prometheus format, Default):** articles ingested per source per hour, feed errors, queue depth and age of the oldest job, time from publish to cluster (NFR-1), events per state, alerts per day.
- **Health page in the dashboard:** each feed's last success and error, sources gone quiet for 24 hours, model versions in use.
- **Data quality checks:** daily job that flags sources whose volume falls 80% below their 14-day average, articles with no date, and clusters over 500 articles (likely a merge error).
- **Drift watch:** monthly re-run of the evaluation on a fresh small labelled sample to catch quality falling as news changes.

A Grafana board is optional; the health page alone meets version 1.

## Milestones

Ten milestones, each on its own branch, with a written plan file first and a definition of done that a test or a report proves. No dates are set.

| # | Milestone | Definition of done | SDL phase |
| --- | --- | --- | --- |
| M0 | Repo, standards and baseline | Python package named `cycan`; repo with coding standard, security baseline, threat model v0, PR template, CI running lint, types, tests, Semgrep, Bandit, gitleaks, pip-audit; `docker compose up` starts an empty stack | Plan |
| M1 | Source registry and RSS collector | 29 feeds from 18 owners in the registry YAML, each with language, owner and terms checked, and with feed response recorded separately from approval; the collector proven by an English and French replay test in CI, then by a live trial on four approved feeds before the full list is enabled; no requests to feeds that are not approved and enabled; French text (accents, character sets) round-trips correctly; collector polls with conditional GET and rate limits; automated tests for SR-1 to SR-3 pass before the collector merges; feed parser fuzzed. No UI work ([plan](m1-collector.md)) | Develop |
| M2 | Article store and dedup | Articles normalised; language detected per article; 30-day and 90-day deletion tested, including the evaluation hold and the permanent event records; exact and near copies grouped; 48 hours of live collection with zero crashes; replay harness works; text hash and extractor version saved; archive lookups, paywall handling, permanent event facts and the private link table built (FR-13 to FR-16, ADR-0014) and tested with made-up events until M5 to M7 supply real ones; automatic archive saves off by default pending review, and person links kept permanently with a quarterly review (ADR-0015); cleanup tested with lookups failing | Develop |
| M3 | GDELT and one keyed API | Both adapters with recorded-response tests; limits enforced; GDELT queries cover Canadian outlets and English and French cyber coverage; attribution shown for GDELT | Develop |
| M4 | Labelled dataset v1 | `eval/v1` frozen with 60 events (at least 20 bilingual), category and entity labels at least a third French; agreement rate reported | Validate |
| M5 | Entities, cyber entities, places, categories | English and French NER, CVE pattern, ATT&CK and AI tool lists, GeoNames lookup with Canadian preference, classifier with cyber subcategories and the AI-assisted flag, all with model versions stored; metrics reported per language against targets; peak memory measured (NFR-8). Split it if it grows | Develop, Validate |
| M6 | Event clustering | Online clustering with nightly merge; English and French articles on the same event join one cluster; B-cubed F1 reported overall and for bilingual events; peak memory measured; regression test fails CI if F1 drops more than 0.02 | Develop, Validate |
| M7 | Corroboration detector | Copy, wire, owner and attribution rules in both languages; possible translations flagged and reviewable; scoring; state machine; reason codes stored; alert precision and recall reported | Develop, Validate |
| M8 | Dashboard and API | Event list, detail with source timeline, map, entity view, health page; Playwright tests; ZAP baseline scan clean of high findings | Develop, Validate |
| M9 | Daily summary and release 1.0 | 07:00 extractive summary with citations; SBOM published; release checklist signed off; README with demo and evaluation report | Launch |

**Working rules for every milestone:**

- Plan file in `docs/plans/` first, updated at the end.
- One branch per milestone, merged by the maintainer through a pull request with a written description.
- A milestone is done only when its definition of done is shown by a test, a CI run or a report, not by a claim.

## Risks

The two risks most likely to sink the project are weak independence data and labelling fatigue; both are handled early (M1 registry, M4 dataset) so they show up before the hard modelling work.

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Ownership and wire data in the registry is wrong or stale | High | False corroboration alerts | Registry in git with sources noted per row; reason codes make wrong calls visible; quarterly review |
| Labelling 60 events alone takes longer than expected | High | No trustworthy metrics | Start with 30 events; label inside the dashboard with keyboard shortcuts |
| A free API changes its terms or limits | Medium | Lost coverage | RSS and GDELT carry the core; adapters isolated behind one interface |
| Models too heavy for a modest machine | Medium | Slow or killed pipeline | Small models only (ADR-0013); NFR-8 measured in M5 and M6; batch NLP every 5 minutes instead of per article |
| French quality lags English | High | Missed or split events, weak French entities | Every metric reported per language; GLiNER, bge-m3 and French training labels are the named upgrades |
| Plain place lookup picks the wrong place (London, Ont. or London, UK) | High | Events misplaced on the map | Explicit cues beat the Canadian preference; confidence stored; tests for known ambiguous names |
| Translated wire copy counted as a second source | Medium | False corroboration alerts | `possible_translation` flag, not counted until reviewed |
| New threat actor or malware names missing from the lists | High | Missed cyber entities | Refresh ATT&CK each release; GLiNER if scores fall short |
| Few AI-assisted incidents, loosely claimed | High | Flag cannot be scored well | Store the evidence sentence; report counts; no firm target |
| Clustering merges separate events or splits one | Medium | Wrong counts | Entity and time checks before joining; nightly merge pass; regression gate in CI |
| Prompt injection through article text into the summary | Medium | Misleading briefing | Extractive summary only, no LLM (ADR-0009); SR-5 kept as a guard |
| Scope creep into social media or a public service | Medium | Unfinished project | Non-goals list; any scope change needs a decision record |
| An archive is down, blocks lookups or holds an altered copy | High | Missing backup link or a false "differs" | Lookups optional and retried; original link always shown first; archive.today never used as evidence (ADR-0014) |
| Copyright or terms complaint | Low | Takedown | Only extracts and links shown; full text private and deleted after 30 days; attribution; private deployment |

## Decision records

Each key decision gets a short architecture decision record (ADR) in `docs/adr/`: context, options, decision, consequences. All start as Proposed until you accept them.

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](../adr/0001-follow-cisco-sdl.md) | Follow Cisco's six SDL phases and seven CSDL practices, scaled down | Accepted |
| [0002](../adr/0002-python-and-typescript.md) | Python for the pipeline and API, TypeScript and React for the dashboard | Accepted |
| [0003](../adr/0003-one-postgres-database.md) | One PostgreSQL database with pgvector and PostGIS; Postgres as the job queue | Accepted |
| 0004 | RSS and GDELT as core sources; keyed APIs optional; NewsAPI free plan not used | Proposed |
| [0005](../adr/0005-text-retention.md) | Full text kept privately for 30 days, extracts for 90, event records permanently; evaluation articles kept | Accepted |
| 0006 | Online embedding clustering with entity and time checks, not batch topic modelling | Proposed |
| 0007 | Independence counted by origin after copy, wire, owner and attribution collapse | Proposed |
| [0008](../adr/0008-geonames-lookup.md) | Plain GeoNames lookup in Postgres that prefers Canadian matches | Accepted |
| [0009](../adr/0009-extractive-summary.md) | Extractive daily summary only; no LLM API | Accepted |
| [0010](../adr/0010-local-docker-compose.md) | Local single-user deployment on Docker Compose; no public hosting in version 1 | Accepted |
| [0011](../adr/0011-rename-to-cycan.md) | Rename the project from newswatch to cycan | Accepted |
| [0012](../adr/0012-canada-cyber-focus.md) | Focus on Canada and cyber incidents, especially AI-assisted attacks | Accepted |
| [0013](../adr/0013-english-and-french.md) | English and French from the start, with small multilingual models | Accepted |
| [0014](../adr/0014-archive-links-and-names-file.md) | Text hash, archive lookups, permanent cyber facts and a private link table (amends 0005) | Accepted |
| [0015](../adr/0015-archive-saves-and-link-review.md) | No automatic archive saves, and a quarterly review of person links (amends 0014) | Proposed |

## Open questions

These are the choices that are yours; each has a Default in the plan so work can start, ordered by how much they change the build.

- [x] **Focus:** Canada and cyber incidents, especially AI-assisted attacks (ADR-0012).
- [x] **Summary writer:** extractive only, no LLM API (ADR-0009).
- [x] **Languages:** English and French from the start (ADR-0013).
- [x] **Machine:** a modest machine, so plain GeoNames lookup (ADR-0008).
- [x] **Full text:** kept privately for 30 days, extracts and mentions for 90, event records permanently; evaluation articles kept (ADR-0005). Cyber facts kept on events and people's links to groups in a private table (ADR-0014).
- [ ] **Alerts:** dashboard only, or also a push to your phone or email when an event becomes Corroborated?
- [x] **Git workflow:** the maintainer merges once CI is green; branch protection comes with the public repository (ADR-0001).
- [x] **Visibility:** public repository.
- [ ] **Budget:** free sources only, or is a paid news API worth it later?

## Sources

Pages read on 2026-12-14 (some through stored copies); language model, GeoNames, MITRE and Cyber Centre pages read on 2026-12-16. Cisco's CSDL process page is an older Cisco page; its seven practices match how Cisco still describes the lifecycle, but Cisco does not publish its internal gate criteria, so the gates in this plan are inferred.

**Cisco and secure development**

- [Cisco CSDL process: seven practices](https://www3-realm.cisco.com/web/about/security/cspo/csdl/process.html)
- [Cisco value chain security overview: six SDL phases](https://www.cisco.com/c/dam/en_us/about/doing_business/trust-center/docs/cisco-value-chain-security-overview.pdf)
- [Cisco Trust Center built-in security overview: Product Security Baseline, 200+ requirements](https://www.cisco.com/c/dam/en_us/about/doing_business/trust-center/docs/trust-center-built-in-security-overview.pdf)
- [Cisco blog, 2014: CSDL compliance made a stop-ship requirement in 2013](https://blogs.cisco.com/security/building-in-security-from-the-ground-up-with-the-cisco-secure-development-lifecycle)
- [Cisco blog, October 2026: Always-On Assurance, release gates and Project CodeGuard](https://blogs.cisco.com/security/always-on-assurance)
- [Cisco Secure Software Attestation FAQ: NIST SSDF and SBOM requests](https://www.cisco.com/c/en/us/about/trust-center/transparency/ssdf-faq.html)
- [Project CodeGuard ruleset](https://github.com/cosai-oasis/project-codeguard)
- [NIST Secure Software Development Framework, SP 800-218 v1.1](https://csrc.nist.gov/projects/SSDF)

**Data sources**

- [GDELT DOC 2.0 API](https://blog.gdeltproject.org/gdelt-doc-2-0-api-debuts/) and [GDELT terms of use](https://www.gdeltproject.org/about.html)
- [NewsAPI.org pricing](https://newsapi.org/pricing)
- [GNews plans](https://gnews.io)
- [Guardian API limits (Airbyte connector docs)](https://docs.airbyte.com/integrations/sources/the-guardian-api.md)

**Tools**

- [trafilatura](https://github.com/adbar/trafilatura)
- [multilingual-e5-small](https://huggingface.co/intfloat/multilingual-e5-small) and [bge-m3](https://huggingface.co/BAAI/bge-m3)
- spaCy [en_core_web_md](https://huggingface.co/spacy/en_core_web_md) and [fr_core_news_md](https://huggingface.co/spacy/fr_core_news_md)
- [GLiNER](https://github.com/urchade/GLiNER) and [gliner_multi-v2.1](https://huggingface.co/urchade/gliner_multi-v2.1)
- [Mordecai 3](https://github.com/ahalterman/mordecai3) (considered, not used)

**Reference data**

- [GeoNames dump readme and licence](https://download.geonames.org/export/dump/readme.txt)
- [MITRE ATT&CK terms of use](https://attack.mitre.org/resources/legal-and-branding/terms-of-use/)
- [Canadian Centre for Cyber Security RSS feeds](https://www.cyber.gc.ca/en/rss-feeds)
