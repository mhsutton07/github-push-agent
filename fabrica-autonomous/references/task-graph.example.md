# Atomized Task Graph — Example

Illustrative slice for a goal: *"Build a small habit-tracking web app."* Shows
the required shape — stable IDs, dependencies, exact file paths, `[P]`
parallel-safe markers, machine-checkable acceptance criteria, and a runnable
check per task. The orchestrator fans out `[P]` tasks and serializes the rest in
dependency order.

Legend: `[P]` = parallel-safe (disjoint files, no ordering dep). `deps:` lists
prerequisite task IDs. `check:` is the external command that proves the task.

## Research & design (parallel)

- **R-01** [P] deps: — — Research habit-tracking UX patterns & retention loops.
  - accept: ≥5 grounded findings, each cited (primary preferred); assumptions listed.
  - check: `evidence/research/R-01.md` exists with a Sources section; citations resolve.
- **R-02** [P] deps: — — Research storage options (local-first vs hosted) + tradeoffs.
  - accept: recommendation with ≥2 independent sources.
  - check: `evidence/research/R-02.md` exists; cross-check recorded.
- **V-01** [P] deps: — — Gather ≥3 reference UIs for habit dashboards + extract tokens.
  - accept: ≥3 images saved & hashed; DTCG tokens extracted; observations match images.
  - check: `evidence/visual/V-01/` has ≥3 image records + `tokens.json`.
- **D-01** deps: R-01, R-02, V-01 — Design IA, components, system architecture, tokens.
  - accept: every decision links to an R-*/V-* artifact; no-verbatim-reproduction passed.
  - check: `spec.md` design section references evidence ids for each decision.

## Build (mixed parallel / serial)

- **B-01** [P] deps: D-01 — Project scaffold + tooling.
  - files: `package.json`, `tsconfig.json`, `vite.config.ts`
  - accept: `npm run build` succeeds on empty app.
  - check: `npm run build` exit 0.
- **B-02** [P] deps: B-01 — Data model + storage layer (disjoint files).
  - files: `src/data/habit.ts`, `src/data/store.ts`
  - accept: CRUD ops covered by unit tests, written test-first and initially failing.
  - check: `npm test src/data` exit 0.
- **B-03** [P] deps: B-01 — Design-token stylesheet from V-01 tokens (disjoint files).
  - files: `src/styles/tokens.css`
  - accept: tokens.css values equal V-01 `tokens.json`.
  - check: token-diff script exit 0.
- **B-04** deps: B-02, B-03 — Dashboard UI (shares state/components — serialized).
  - files: `src/ui/Dashboard.tsx`, `src/App.tsx`
  - accept: renders habit list; add/complete works; matches design spec.
  - check: `npm test src/ui` exit 0 + screenshot saved.

## Verify (fresh-context skeptic)

- **Q-01** deps: B-02, B-03, B-04 — Skeptic review: diff vs acceptance criteria + hidden holdout tests.
  - accept: all criteria met; hidden tests pass; vision judge confirms render matches references.
  - check: `Q-01` returns PASS; `evidence/test-results.json` all rows pass.

## Notes

- A task is "done" only when its `check` is observed green — recorded as an
  evidence record (see `evidence-record.example.json`).
- `[P]` is granted only when file sets are disjoint. B-04 is **not** `[P]`
  because it integrates shared component/app state.
- Hidden holdout checks used by Q-01 are never shown to B-* workers.
