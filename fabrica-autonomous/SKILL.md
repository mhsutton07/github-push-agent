---
name: fabrica-autonomous
description: "Autonomous, parallel product-building workflow for Fabrica. Pairs with /goals to take a goal and build a full-fledged product end-to-end: grounded research (including visual/image research), spec-driven atomized task graphs, parallel orchestration, and a verifiable evidence trail for every action."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [Fabrica, Autonomous, Multi-Agent, Orchestration, Grounded-Research, Visual-Research, Evidence, Verification, Product-Build]
    related_skills: [goals, github-push-agent, requesting-code-review]
---

# Fabrica — Autonomous Product Build

Upgrades Fabrica from a single-pass pipeline into an **autonomous, parallel
product-building workflow**. Given a goal (typically from `/goals`), Fabrica
researches it on solid ground — text *and* pictures — designs it, decomposes it
into a graph of small verifiable tasks, builds those tasks with parallel
workers, and proves every step with an evidence trail a human can fully audit.

It is built on four pillars, each detailed in `references/`:

1. **Parallel orchestration** — one lead, many isolated workers. → `references/orchestration.md`
2. **Grounded research** — cite-or-refuse, primary sources, cross-checked. → `references/grounded-research.md`
3. **Visual research** — the agent proactively looks at relevant pictures. → `references/visual-research.md`
4. **Evidence trail** — one signed record per task. → `references/evidence-record.schema.json`

## Design principles (why it's built this way)

- **Plan, then execute.** Fix a durable spec → plan → atomized task graph up
  front; this anchors long runs and curbs drift.
- **Orchestrator-worker with parallel fan-out.** A lead agent plans and
  integrates; short-lived workers do the work in isolated contexts and return
  only compact summaries. Fan out independent work; serialize edits to shared
  files.
- **The doer never grades itself.** Completion is proven by an external check
  and a fresh-context skeptic, never by self-assertion. This is the defense
  against faked or hallucinated "done."
- **Everything leaves evidence.** Every atomized task emits one evidence record
  binding its artifacts to content hashes, its claims to resolvable citations,
  and its completion to objective checks — so a long task list is fully
  verifiable after the fact.
- **Ground or refuse.** No load-bearing claim ships without a real, retrievable
  source; unknowns are surfaced as assumptions, not guessed.

## Pairing with `/goals`

`/goals` defines *what* and *why*; Fabrica autonomously delivers *how*.

1. `/goals` produces a goal with a `goal_id`, success criteria, and constraints.
2. Fabrica ingests the goal as the root of its work and tags every artifact and
   evidence record with that `goal_id`.
3. Each top-level success criterion from `/goals` becomes a **gate** Fabrica must
   prove it met (mapped to acceptance criteria + checks).
4. Fabrica reports back to `/goals` with the evidence index, so goal completion
   is a verifiable claim, not a status update. Sub-goals map to subtrees of the
   task graph; a goal is "achieved" only when every leaf task under it has a
   passing evidence record.

If invoked without `/goals`, Fabrica first elicits/derives an equivalent goal
(objective, success criteria, constraints, non-goals) and confirms it before
spending build effort.

## Workflow

Fabrica runs in gated phases. A phase does not complete until its gate passes
(`references/orchestration.md`). The orchestrator persists `spec.md`, `plan.md`,
`task-graph.md`, and `status.md` to disk and **re-reads the goal at every major
decision** to stay on track.

### Phase 0 — Intake & framing

- Ingest the goal (`goal_id`, success criteria, constraints, non-goals).
- Establish the workspace: `evidence/` tree (`evidence/research/`,
  `evidence/visual/`, `evidence/build/`, `evidence/verify/`,
  `evidence/records/`, `evidence/test-results.json`).
- Write `spec.md` skeleton. **Gate:** goal and success criteria are explicit and
  confirmed.

### Phase 1 — Grounded research (parallel, text + visual)

Fan out research workers (`R-*`) and visual workers (`V-*`) **in parallel**.

- `R-*` workers each own one question and return a grounded brief (cite-or-refuse,
  primary-source-preferred, cross-checked). See `references/grounded-research.md`.
- `V-*` workers **proactively gather relevant pictures** — design inspiration,
  competitor UIs, component patterns, color/type references, architecture
  diagrams, domain references: *any image the agent judges helpful*. They observe
  each image structurally, extract design tokens, and save every image as an
  evidence artifact. See `references/visual-research.md`.
- Each worker writes its brief/observations + sources to `evidence/research/` or
  `evidence/visual/`.

**Gate:** every load-bearing claim is grounded and cited; ≥3 references per
visual decision; assumptions surfaced.

### Phase 2 — Design

- Synthesize research + visual tokens into a product design: information
  architecture, UX, component choices, system architecture, design tokens
  (W3C DTCG format). Every design decision links back to the research briefs and
  reference images that justify it.
- **Gate:** design decisions are traceable to evidence; no-verbatim-reproduction
  check passed.

### Phase 3 — Spec & atomized task graph

- Expand `spec.md` and write `plan.md` (architecture, stack, contracts).
- Decompose into an **atomized task graph** (`task-graph.md`): each task has a
  stable ID, dependencies, exact file path(s), a `[P]` marker if parallel-safe,
  **machine-checkable acceptance criteria**, and **a runnable check** that proves
  it. Keep tasks small — one thought-action cycle with a verifiable outcome.
  Test-first where it applies (write the check; ensure it fails before build).
- See `references/task-graph.example.md`.
- **Gate:** every leaf task has acceptance criteria + a runnable check + correct
  deps.

### Phase 4 — Parallel build

- The orchestrator walks the task graph: **fan out `[P]` tasks in parallel,
  serialize shared-file tasks** in dependency order.
- Each build worker (`B-*`) gets an explicit task spec, works in an isolated
  context, edits through a validating interface (lint/typecheck every edit, feed
  errors back), and **loops until its check is green** (with a max-attempt guard).
- On green: **commit-on-green** and emit the task's evidence record. On repeated
  failure: record `failed/blocked` and escalate rather than cascading.
- **Gate:** every task has a passing evidence record.

### Phase 5 — Verification (fresh-context skeptic)

- A `Q-*` verifier with **no Write/Edit tools** and a **fresh context** reviews
  the diff + acceptance criteria against, where possible, **hidden holdout
  checks** the builder never saw. It returns `PASS` / `NEEDS_WORK`.
- Visual axis: a vision judge compares a screenshot of the rendered product
  against the curated references and the spec.
- `NEEDS_WORK` routes back to Phase 4 for the specific task. Each feature is a
  row in `evidence/test-results.json`; "done" requires an observed pass.
- **Gate:** all goal success criteria proven met by verified evidence.

### Phase 6 — Deliver

- Assemble `evidence/index.md` linking every task → its evidence record →
  artifacts, citations, and checks.
- Report completion to `/goals` with the evidence index.
- Hand off to the **github-push-agent** skill for the secure, confirmed push
  (Fabrica produces; github-push-agent ships). Do **not** open a PR unless the
  user explicitly asks.

## Evidence: keep proof of everything

Every atomized task emits exactly one evidence record
(`references/evidence-record.schema.json`, example in
`references/evidence-record.example.json`) capturing:

- **What it produced** — artifacts bound to `sha256` hashes (diffs, files, test
  output, screenshots, reference images, research briefs, design tokens, logs).
- **What it did** — the trajectory / "show your work" summary, decisions +
  rationale + the sources behind them.
- **What grounds it** — citations with `tier` (primary/secondary), `retrieved_at`,
  the quoted span, and mechanical checks (`resolved`, `span_found`).
- **How it was proven done** — external checks with commands, exit codes, and
  hashed output logs, verified by a different pass than the one that did the work.

A reviewer audits the whole build by walking `evidence/index.md`: follow hashes
to artifacts and checks to logs; **no task is accepted on the agent's word
alone.** A long, atomized task list becomes fully verifiable.

## Guardrails

- **Context discipline:** workers return summaries, not dumps; compact and
  re-ground to the goal at phase boundaries to fight context rot and drift.
- **No silent failure:** circuit-break and escalate; record failures as evidence.
- **No reward hacking:** hidden checks + no-write skeptic + observed test rows.
- **Cost awareness:** parallelize only high-value decomposable work.
- **Human gates stay human:** pushing, publishing, and any irreversible/outward
  action still require explicit confirmation (delegated to github-push-agent).
