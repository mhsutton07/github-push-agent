# Grounded Research Protocol

Fabrica's research must be **grounded**: every non-obvious factual claim that
influences a product decision is backed by a real, retrievable source, and the
agent records *enough evidence that a human can re-check the claim without
trusting the agent's word*.

This protocol applies to every research subagent (`R-*` tasks).

## Core rules

1. **Cite or refuse.** Every factual claim that drives a decision carries a
   citation: a real URL (or repo path / file:line for codebase facts) plus the
   exact quoted span the claim rests on. If a claim cannot be grounded, the
   agent must say so explicitly ("unverified — assumption") rather than guess.
   Guessing dressed up as fact is the failure mode we are eliminating.

2. **Citations must mechanically resolve.** A citation is only valid if:
   - the URL/path actually exists and was fetched in this run (record the
     fetch timestamp and the response status), and
   - the quoted span actually appears in the fetched content.
   Record both checks in the evidence record (`citation.resolved: true/false`,
   `citation.span_found: true/false`). Unresolved citations are treated as
   ungrounded claims.

3. **Tag source quality.** Groundedness is not correctness — a confidently
   cited but stale or low-authority source still yields a wrong answer. So every
   source is tagged:
   - `tier`: `primary` (official docs, source code, standards, first-party data,
     the actual product/API) vs `secondary` (blogs, summaries, forum posts,
     model recollection).
   - `authority`: short note on who published it and why they're credible.
   - `retrieved_at` and, where available, the source's own `published_at` /
     last-updated date so staleness is visible.
   Prefer primary sources for any load-bearing decision. A decision resting only
   on secondary sources must be flagged for review.

4. **Cross-check load-bearing claims (adversarial verification).** For any claim
   that materially shapes the product (market direction, a security-relevant
   fact, a core technical constraint, a "users want X" assertion), require
   **≥2 independent sources** or an explicit primary source. Use a separate
   "checker" pass: decompose the synthesized answer into atomic claims and
   verify each against its cited source (does the source actually support this
   claim, or just mention the topic?). The doer and the checker must not be the
   same pass rubber-stamping itself.

5. **Separate facts from inferences.** Research output keeps three buckets
   distinct: **Facts** (grounded, cited), **Inferences** (the agent's reasoning
   over facts — labelled as such), and **Assumptions** (ungrounded, must be
   surfaced to the user / validated later). Never let an inference migrate into
   the facts bucket without a citation.

## Research subagent output contract

Each research subagent returns a structured brief, not raw notes:

```
## Question
<the specific question this subagent owned>

## Findings (grounded)
- <claim> [S1, S2]            # bracketed source IDs
- <claim> [S3]

## Inferences
- <reasoning over findings, explicitly labelled>

## Assumptions / open questions
- <ungrounded items the build must treat as risky>

## Sources
- S1 | primary   | <url or path> | retrieved 2026-06-16 | "<exact quoted span>"
- S2 | secondary | <url>         | retrieved 2026-06-16 | "<exact quoted span>"

## Confidence
<high/medium/low + one line on what would raise it>
```

The orchestrator stores each brief as an evidence artifact (see
`evidence-record.schema.json`) and never accepts a downstream design decision
whose justification isn't traceable back to one of these briefs.

## Anti-patterns to reject

- A "Sources" list whose URLs were never actually fetched this run.
- Citing a search-results page instead of the underlying source.
- One source reused to "independently" confirm itself.
- Quiet promotion of an assumption to a fact between phases.
- Confidence "high" with only secondary sources.
