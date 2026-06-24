# Artifacts: the `.diverge/<run-id>/` folder

Every run writes a self-contained, resumable, diffable folder. This is the audit trail — the
thing the original `adhd` skill lacks. The folder lets you:

- **Inspect** why a direction was chosen, after the fact.
- **Resume** — re-seed a round from a prior run without redoing Phase 0.
- **Diff** runs against each other (e.g. same problem, different frame packs).

## Folder layout

```
.diverge/<run-id>/
├── run.md                 ← Phase 0: problem statement, knobs chosen, frames selected
├── branch-1-<slug>.md     ← Phase 1: one file per diverged branch
├── branch-2-<slug>.md
├── ...
├── scores.md              ← Phase 2: the full scoring table + justifications
├── prune.md               ← Phase 3: killed vs survivors + reasons + checkpoint notes
├── synthesis.md           ← Phase 4: the recommended direction (the payoff)
└── deepen/                ← Phase 5 (optional): one deepen round
    ├── branch-*.md
    └── synthesis.md       ← updated recommendation after deepening
```

`<run-id>` = short kebab slug of the problem + timestamp. Example:
`auth-state-mgmt-20260624-1420`. Keep it filesystem-safe and sortable.

## File contracts

### `run.md`
```markdown
# Run: <run-id>
**Date:** 2026-06-24 14:20
**Problem:** <one-sentence restatement — the contract for the whole run>
**Frame pack:** engineering (or "engineering + architecture blend")
**Knobs:** N=5 branches, 1 deepen round, prune threshold 9, human checkpoint ON

## Frames selected
1. Speedrunner   — velocity over elegance
2. Regulator     — fully-specified, auditable
3. Contrarian    — invert the default assumption
4. 10-Year-Old   — strip all jargon/assumptions
5. Biologist     — steal from an analogous system

## Constraints (from user)
- <any hard constraints that bound Fit scoring>
```

### `branch-<n>-<slug>.md`
```markdown
# Branch <n> — <Frame name>
**Reframe:** <one sentence: how this frame restates the problem>

## Approach
<3–8 sentences — a concrete direction you could build, written AS the frame's persona>

## First 3 moves
1. <literal next step>
2. <literal next step>
3. <literal next step>

## What it sacrifices
<what this direction gives up — every frame trades something away>
```

### `scores.md`
The full table (see `scoring-rubric.md`) plus a one-line justification per axis per branch.
End with the survivor list.

### `prune.md`
```markdown
# Prune

## Killed
- Branch 3 (Contrarian) — total 9, Feas=1: infeasible under current stack.
- Branch 5 (Scope-Creep) — Fit=2: ignores the "ship this quarter" constraint.

## Survivors
- Branch 1 (Speedrunner) — 12
- Branch 2 (Regulator)   — 10
- Branch 4 (Biologist)   — 11

## Human checkpoint
- User force-kept: Branch 3's *idea* (not approach) → feed into synthesis as inspiration.
- User killed: none.
- User re-seeded: none.
```

### `synthesis.md` (the payoff — write this carefully)
```markdown
# Synthesis

## Recommended direction
<one decisive paragraph — the thing the user actually came for>

## Inherited from
- **Speedrunner** → the "ship the thin slice first" sequencing.
- **Biologist**   → the stolen pattern: <which pattern, from where>.
- **Regulator**   → the explicit state contract for the one risky edge.

## Tradeoffs accepted
- We give up <X> because <Y>; this is the right call here because <reason>.

## First 3 moves
1. <concrete step>
2. <concrete step>
3. <concrete step>

## What we explicitly rejected
- **Runner-up:** <direction>. Strong but lost to the recommendation because <reason>.
  Recoverable: revisit if <condition>.
```

## Conventions

- **Markdown only.** No JSON/YAML artifacts the user has to parse — everything reads as prose +
  tables a human can open.
- **One idea per file.** Never merge branches into one file; the isolation is what makes the
  audit trail and diffing work.
- **Never overwrite a prior run.** New run = new `<run-id>` folder. This preserves history for
  diffing "what changed between my two attempts".
- **Always create the folder**, even on a quick 3-branch run. The cost is tiny; the value of an
  audit trail compounds. Only skip it if the user explicitly said "no artifacts, just tell me".
