# Visual Research Phase

During research, Fabrica does not work text-only. The agent **proactively looks
at related pictures** — any image it judges relevant to building a better
product: design inspiration, competitor UIs, UI/UX component patterns,
color/typography references, architecture and system diagrams, mood boards,
data-viz examples, hardware/industrial references, etc. Vision is treated as a
first-class research input *and* as a critic.

This runs as one or more `V-*` subagents in the research phase, in parallel with
text research, and feeds the design phase.

## When the agent should pull images

The agent should gather images whenever a decision has a visual or spatial
dimension. Non-exhaustive triggers:

| Decision | Images to look at | What it informs |
|----------|-------------------|-----------------|
| Overall look & feel | competitor screenshots, mood boards, award galleries | tone, density, brand affect |
| Layout & navigation | reference app/site screenshots, IA diagrams | layout, nav pattern, information architecture |
| Components | close-ups of buttons/cards/forms/tables, states | component patterns, states, radii, shadows |
| Color & type | palette swatches, typography specimens | design tokens (palette, type scale) |
| System design | architecture diagrams, sequence/flow diagrams | service boundaries, data flow |
| Domain specifics | real-world references for the product's domain | correctness & credibility of the design |

The rule of thumb: **if a person designing this would open a reference image,
the agent should too.**

## How to use images (vision as critic, not just input)

1. **Gather ≥3 references per visual decision.** One reference invites cloning;
   three or more forces synthesis. Pull from multiple distinct sources.
2. **Observe, structurally.** For each image, the model records *what it sees*
   (layout, hierarchy, color roles, type, spacing, notable patterns) — not vibes.
   This guards against cross-modal hallucination (the model "reading" things the
   image doesn't show); observations are themselves checkable against the saved
   image.
3. **Extract, don't copy.** Abstract references into reusable design decisions
   and **design tokens** — never let a reference flow verbatim into output.
   Emit tokens in the W3C DTCG format (`$value`/`$type` JSON) so they're
   vendor-neutral and machine-consumable by the build phase.
4. **Map references → decisions.** Every design decision links back to the
   reference image(s) that justify it, so a reviewer can see *why* the UI looks
   the way it does.
5. **Verify the build against references (vision judge).** After the build
   renders, a vision pass compares a screenshot of the actual product against
   the curated references and the spec, producing a structured diff
   (generate → diagnose → refine). The product is "done" on the visual axis only
   when the vision judge confirms the render matches the spec — not when the
   agent asserts it.

## IP, licensing, and responsible sourcing

- **Inspiration is fine; reproduction is not.** Never copy a copyrighted layout,
  logo, or asset verbatim. References are abstracted into tokens/patterns before
  anything is generated.
- Record `source_url`, `capture_timestamp`, and `license`/`attribution` for
  every image. Prefer licensed, public-domain, or Content-Credentials-tagged
  assets where the image itself (not just inspiration from it) might be reused.
- Enforce a **no-verbatim-reproduction** check in the design review gate.

## Evidence: every reference is an artifact

Each gathered image is saved and recorded so the design is auditable. Persist
the image file (hash it for dedup) under `evidence/visual/` and emit a record:

```json
{
  "id": "V1",
  "image_file": "evidence/visual/V1-competitor-dashboard.png",
  "sha256": "<hash>",
  "source_url": "https://…",
  "capture_timestamp": "2026-06-16T16:30:00Z",
  "license": "screenshot — referenced for inspiration, not reproduced",
  "attribution": "Acme Corp dashboard",
  "model_observations": "Two-column layout; left nav rail; primary action top-right; muted neutral palette with single blue accent; 8px grid; card-based metrics with subtle shadow.",
  "extracted_tokens": { "color.accent": { "$value": "#2563EB", "$type": "color" } },
  "decisions_linked": ["D-layout-01", "D-color-01"],
  "verification_status": "observations match saved image (vision re-check passed)"
}
```

This gives an auditable chain: **reference → observation → token → decision →
verified render.**
