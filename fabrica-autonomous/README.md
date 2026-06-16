# Fabrica — Autonomous Product Build

An upgrade that turns Fabrica from a single-pass pipeline into an **autonomous,
parallel product-building workflow**. Give it a goal (ideally from `/goals`) and
it researches, designs, plans, builds, and verifies a full-fledged product —
keeping an auditable evidence trail of everything it does.

> The full, operational spec is in [`SKILL.md`](./SKILL.md). This README is the
> orientation map.

## What's new vs. the old Fabrica

| Old Fabrica (single pass) | Fabrica Autonomous |
|---------------------------|--------------------|
| One linear pipeline | Orchestrator + parallel workers, gated phases |
| Text-only research, often ungrounded | **Grounded** research — cite-or-refuse, primary-source preferred, cross-checked |
| No visual input | **Visual research** — the agent proactively looks at relevant pictures and extracts design tokens |
| Self-reported "done" | External checks + a fresh-context **skeptic**; hidden holdout tests |
| Little/no audit trail | **One signed evidence record per atomized task**, hash-bound artifacts |
| Standalone | **Pairs with `/goals`**; goal success criteria become provable gates |

## The four pillars

1. **Parallel orchestration** — one lead agent plans and integrates; isolated
   workers fan out on independent work and return compact summaries; shared-file
   edits are serialized. → [`references/orchestration.md`](./references/orchestration.md)
2. **Grounded research** — every load-bearing claim is backed by a real,
   resolvable source; unknowns are surfaced, not guessed. → [`references/grounded-research.md`](./references/grounded-research.md)
3. **Visual research** — during research the LLM proactively pulls *any picture
   it judges relevant* (design inspiration, competitor UIs, components, color/
   type, architecture diagrams, domain references), uses vision as both input and
   critic, and abstracts references into design tokens — never copying. → [`references/visual-research.md`](./references/visual-research.md)
4. **Evidence trail** — each task emits one record binding artifacts to hashes,
   claims to citations, and completion to objective checks. → [`references/evidence-record.schema.json`](./references/evidence-record.schema.json) · [example](./references/evidence-record.example.json)

## How it pairs with `/goals`

`/goals` defines *what* and *why* (objective, success criteria, constraints);
Fabrica autonomously delivers *how*. Every artifact is tagged with the `goal_id`,
each goal success criterion becomes a gate Fabrica must prove it met, and
completion is reported back as a verifiable evidence index — not a status claim.
A goal is "achieved" only when every leaf task beneath it has a passing evidence
record.

## The workflow at a glance

```
/goals ──► [0 Intake] ─► [1 Research: R-* text ∥ V-* visual] ─► [2 Design]
        ─► [3 Spec & atomized task graph] ─► [4 Parallel build: B-*]
        ─► [5 Verify: Q-* fresh-context skeptic] ─► [6 Deliver + evidence index]
        ─► hand off to github-push-agent (confirmed push)
```

Each phase has a gate that must pass before advancing. See [`SKILL.md`](./SKILL.md)
for the full per-phase contract.

## Why this design (research-grounded)

The patterns here are drawn from current (2024–2026) practice in autonomous
agent systems:

- **Orchestrator-worker with parallel fan-out & isolated context** — Anthropic's
  multi-agent research system; Claude Code subagents.
  [multi-agent-research-system](https://www.anthropic.com/engineering/multi-agent-research-system) ·
  [sub-agents](https://code.claude.com/docs/en/sub-agents) ·
  [effective-context-engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- **Spec → plan → atomized tasks, gated, test-first** — GitHub Spec Kit, Amazon
  Kiro (EARS acceptance criteria).
  [spec-kit](https://github.com/github/spec-kit) ·
  [AWS Kiro](https://www.infoq.com/news/2025/08/aws-kiro-spec-driven-agent/)
- **Don't let the doer grade itself; hidden holdout tests; reward-hacking
  defenses** — fresh-context reviewer; documented faking-work failure modes.
  [Claude Code best practices](https://code.claude.com/docs/en/best-practices) ·
  [cheating agents](https://debugml.github.io/cheating-agents/) ·
  [effective harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- **Context rot & drift mitigations** — keep context lean, persist state, re-ground.
  [Chroma context-rot](https://research.trychroma.com/context-rot)
- **Grounding & evidence/provenance** — cite-or-refuse, mechanical citation
  checks, OpenTelemetry agent traces, in-toto/SLSA/VSA attestations as the
  evidence-record model.
  [in-toto attestations](https://docs.sigstore.dev/cosign/verifying/attestation/) ·
  [SLSA provenance](https://slsa.dev/spec/v0.1/provenance) ·
  [OTel agent observability](https://opentelemetry.io/blog/2025/ai-agent-observability/)
- **Visual/multimodal design research** — vision as critic, design-token
  extraction, IP-safe sourcing, vision-judge verification.
  [Inspirational UI Search (CHI'25)](https://arxiv.org/pdf/2501.17799) ·
  [W3C Design Tokens (DTCG)](https://www.designtokens.org/tr/2025.10/) ·
  [vision-based judge](https://arxiv.org/pdf/2511.20067)

## Relationship to github-push-agent

Fabrica **produces and verifies**; the sibling
[`github-push-agent`](../SKILL.md) skill **ships** — performing the secure,
human-confirmed `git push` once the evidence index is complete. Fabrica never
pushes or opens a PR on its own; outward actions stay behind explicit human
gates.

## Files

```
fabrica-autonomous/
├── SKILL.md                                  # operational spec (start here)
├── README.md                                 # this file
└── references/
    ├── orchestration.md                      # parallel orchestrator-worker playbook
    ├── grounded-research.md                  # cite-or-refuse research protocol
    ├── visual-research.md                    # proactive image/vision research phase
    ├── task-graph.example.md                 # example atomized task graph
    ├── evidence-record.schema.json           # per-task evidence record schema
    └── evidence-record.example.json          # a filled-in evidence record
```

## License

MIT.
