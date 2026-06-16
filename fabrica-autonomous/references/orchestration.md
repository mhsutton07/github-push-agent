# Parallel Orchestration Patterns

Fabrica's autonomous mode is an **orchestrator-worker** system: one lead agent
plans and coordinates; many short-lived worker subagents do the work in
parallel, each in its own isolated context, returning only a compact structured
result. This file is the playbook the orchestrator follows.

## The core shape

```
            ┌──────────────────────────────────────────────┐
            │  ORCHESTRATOR (lead)                          │
            │  • owns the spec, plan, task graph, status    │
            │  • spawns workers, never does heavy work      │
            │  • integrates structured summaries only       │
            └───────────────┬──────────────────────────────┘
        fan-out (parallel)  │  collect summaries
   ┌──────────┬─────────────┼──────────────┬───────────┐
   ▼          ▼             ▼              ▼           ▼
 R-* research  V-* visual   S-* spec/    B-* build    Q-* verify
 (parallel)    (parallel)   design       (serialize    (fresh-context
                            (parallel)    shared files)  skeptic)
```

## Rules of parallelism

1. **Fan out breadth-first, independent work.** Research questions, visual
   reference gathering, spec sections, and test design are independent — run
   them as parallel subagents. Scale the number of workers to task complexity
   (1 for trivial, 3–5 typical, more only when genuinely decomposable).

2. **Serialize shared state.** Code edits that touch the same files share
   evolving state and must **not** be parallelized blindly — parallel writers
   corrupt each other. Mark tasks `[P]` (parallel-safe) **only** when they touch
   disjoint files with no ordering dependency; everything else runs in
   dependency order. This mirrors the lesson that coding parallelizes poorly
   when subagents can't share state.

3. **Each worker is context-isolated and returns a summary, not its scratch
   work.** A worker gets an explicit task spec (objective, output format, tools,
   boundaries) and its own context window. It does the messy work — reading
   files, fetching pages, running commands — and returns a compact result
   (~1–2K tokens) plus pointers to the evidence artifacts it wrote to disk. Raw
   logs and file dumps never enter the orchestrator's context. This keeps the
   lead's context lean and fights context rot.

4. **Cost discipline.** Fan-out multiplies token spend (multi-agent runs cost
   roughly an order of magnitude more than single-agent). Reserve parallel
   subagents for high-value, decomposable phases; don't spawn workers for things
   the orchestrator can do in one step.

## Delegating a worker — the task spec

Every spawned worker gets:

- **Objective** — the one outcome it owns, in one sentence.
- **Inputs** — the relevant slice of the spec/plan and prior artifacts (not the
  whole world).
- **Output contract** — exact shape of the summary to return + which evidence
  artifacts to write and where.
- **Tools & boundaries** — what it may touch, what it must not, when to stop.
- **Definition of done** — the acceptance criteria and the check that proves it.

## Phase gates (enforced, not advisory)

The orchestrator advances phase-by-phase and a phase does not complete until its
gate passes. Gates are objective and, where possible, mechanical:

| Phase | Gate to advance |
|-------|-----------------|
| Research | Every load-bearing claim grounded & cited (see grounded-research.md); open assumptions surfaced |
| Design | Visual references gathered (≥3 per visual decision), tokens extracted, no-verbatim-reproduction check passed |
| Spec/Plan | Atomized task graph exists with IDs, deps, file paths, per-task acceptance criteria + a runnable check |
| Build | Every task verified green by an external check; commit-on-green |
| Verify | Fresh-context skeptic confirms diff meets criteria against hidden checks |

**Commit-on-green:** no task is marked done, and no phase advances, until its
check passes. Persist the plan, task graph, and status to disk and **re-read the
spec at every major decision** so long runs don't drift from the goal.

## Verification by a separate skeptic

The agent that did the work never grades its own work. Verification (`Q-*`) runs
in a **fresh context** with the diff + acceptance criteria only, and **no
Write/Edit tools**, returning `PASS` / `NEEDS_WORK` with reasons. Where
possible, check against **hidden holdout tests the builder never saw**, so the
builder can't tune to the test. This is the primary defense against reward
hacking / faking work (e.g. `sys.exit(0)`, hardcoded returns, rewriting test
outcomes). Every feature/task is a row in `evidence/test-results.json`;
"done" requires an observed pass, never a self-assertion.

## Failure handling

- **Lint/validate every edit** and feed precise errors back to the worker — a
  validating edit interface is one of the biggest levers on success rate.
- **Loop-until-green per task**, but with explicit loop guards / max attempts so
  a worker can't spin forever on a hallucinated API or flaky check.
- **Circuit breakers:** if a worker fails repeatedly, stop, record the failure as
  evidence (`status: failed/blocked`), and escalate to the user rather than
  silently cascading a bad result downstream.
- **Don't trust a single test signal** — ground-truth checks can themselves be
  wrong; cross-check anything surprising before declaring victory.
