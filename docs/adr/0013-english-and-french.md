# ADR-0013: English and French from the start

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-4, FR-5, FR-7, FR-8, FR-12, NFR-3, NFR-8

## Context
Canadian news breaks in both languages, and some events appear first or only in French. Reports
of one event must join one cluster whatever their language, on a modest machine.

## Options considered
Embeddings (published weight size):
1. multilingual-e5-small: 471 MB, 384 dimensions, 512 tokens, MIT.
2. paraphrase-multilingual-MiniLM-L12-v2: 471 MB, 384 dimensions, 128 tokens, Apache 2.0.
3. bge-m3: 2.27 GB, 1,024 dimensions, 8,192 tokens, MIT.

Entities:
1. spaCy English and French models plus cyber name lists: about 45 MB each.
2. GLiNER multilingual: 1.16 GB; can find names not on any list.
3. Both from the start: best coverage, most RAM.

Categories: transfer from English training text, hand-labelled training data, or rules only.

Translated copies: rules plus a review flag, rules only, or automatic collapse.

## Decision
- Detect language per article, with the source's language as fallback for short text.
- Embed with multilingual-e5-small, on the title and the 1,000-character extract.
- Extract entities with spaCy in each language, plus a CVE pattern, MITRE ATT&CK names and a
  hand-kept AI tools list.
- Train categories on English Guardian tags through the multilingual embeddings; use English and
  French keyword rules for cyber subcategories.
- Keep the evaluation set the same size, with at least 20 of 60 events bilingual and at least a
  third of category and entity labels French.
- Flag likely translations as `possible_translation` and do not count them until reviewed.

## Consequences
About 560 MB of model files in total; real memory use is measured in M5 and M6. No published
French-English same-event score was found for these models, so M6 is the first real evidence.
M4, M5, M6 and M7 all get harder, and French scores will be less precise on a small sample.
Cross-language pairs need their own similarity threshold. An unreviewed translation flag can
delay an alert. The French spaCy model is LGPL-LR, unlike the MIT English one. If French falls
short, the upgrades are GLiNER, bge-m3 and hand-labelled French training articles.
