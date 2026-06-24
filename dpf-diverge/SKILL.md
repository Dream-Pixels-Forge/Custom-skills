---
name: dpf-diverge
description: >
  Parallel divergent ideation via tree-of-thought. Use whenever the user is stuck on a single
  idea, asks for "more options", "alternative approaches", "brainstorm", "think wider", "different
  angles", "what else could we do", wants to compare approaches, or faces an open-ended design /
  creative / architecture problem with no obviously correct answer. Spawns N isolated branches,
  each reframing the SAME problem through a different cognitive frame (regulator, speedrunner,
  art-director, cost-cop, 10-year-old, etc.), scores each on a transparent rubric, prunes traps,
  then SYNTHESIZES survivors into one recommended direction — the converge step most ToT skills
  skip. Make sure to use this proactively whenever a user is about to commit to the first idea
  that came to mind, or says "is there a better way", "what would X do", "give me options".
  Supports engineering, creative/media, and architecture frame packs. Writes a resumable
  .diverge/<run-id>/ artifact folder per run.
---

# dpf-diverge — Parallel Divergent Ideation

A runtime-free tree-of-thought (ToT) skill. Inspired by the Steve Jobs "connecting the dots"
line: you get better ideas by **diverging wide first, then pruning, then synthesizing**. Unlike
single-track brainstorming, this forces the same problem through several *cognitive frames* so
the generator leaves its default corner.

The one thing most ToT skills get wrong is they never **converge** — they diverge and prune but
leave you with a pile of branches. This skill always ends on a single, connected synthesis.

---

## When to use / when NOT to

**Use it** for open problems with no obviously correct answer:
- "What's the best architecture for X?"
- "Give me 5 different directions for this concept art"
- "Is there a better way to model this data?"
- "I'm stuck — what else could we try?"
- "What would a [role] do here?"

**Don't use it** when the answer is determined: math, syntax errors, "fix this failing test",
"convert this to TypeScript". Divergence adds latency with no payoff when the solution space is
near-singular. For those, just solve it.

---

## The 5-phase loop

Run all five phases in order. Each is described below. Default to **N = 5 branches, 1 deepen
round**, but read the user's tolerance for latency and scale down to 3 if they want speed, up
to 7 + 2 rounds if they want depth.

```
FRAME → DIVERGE → SCORE → PRUNE → CONVERGE → (DEEPEN optional)
                                         │
                          human checkpoint — show survivors, let user veto/re-seed
```

### Phase 0 — Set up the run

1. **Restate the problem** in one sentence so every frame solves the same thing. Write it down —
   it is the contract for the whole run. If the problem is vague, ask one clarifying question
   before diverging (do not diverge on a mushy problem).
2. **Pick the frame pack.** Match the task:
   - engineering problem → `references/frames-engineering.md`
   - creative / media / motion → `references/frames-creative.md`
   - systems / code architecture → `references/frames-architecture.md`
   - mixed / unsure → blend, pick 2 frames from each relevant pack.
3. **Select N frames** from the pack. Favor *contrast* — pick frames that push opposite corners
   (e.g. speedrunner vs. regulator). Do not pick 5 frames that all optimize the same axis, or
   the branches will collapse into one idea and pruning buys nothing.
4. **Create the run folder:** `.diverge/<run-id>/` where `<run-id>` is a short slug of the
   problem + timestamp (e.g. `.diverge/auth-state-mgmt-20260624-1420/`). See
   `references/artifacts-schema.md` for the folder contract.

### Phase 1 — DIVERGE

For each of the N selected frames, generate one branch *as if you were that frame's persona*.
Write each branch to `.diverge/<run-id>/branch-<n>-<frame-slug>.md`.

Each branch MUST contain:
- **Frame** — which persona is speaking.
- **Reframe** — one sentence: how this frame restates the problem.
- **Approach** — the concrete direction (3–8 sentences). Not a vibe — a thing you could build.
- **First 3 moves** — the literal next steps this frame would take.
- **What it sacrifices** — what this direction gives up. Every frame trades something away;
  naming the tradeoff is what makes pruning meaningful later.

Hard rules while diverging:
- **No cross-contamination.** Branches are isolated. Do not let branch 3 reference branch 1's
  idea. Each frame solves the original problem cold.
- **No hedging.** A branch that says "or we could also…" is two branches. Split it.
- **Embrace the frame's bias.** The speedrunner is allowed to ship something ugly. The regulator
  is allowed to over-engineer. That contrast is the point.

### Phase 2 — SCORE

Score every branch on three axes, 1–5 each. Use the rubric in
`references/scoring-rubric.md` so scoring is transparent and arguable, not a black box.

| Axis | Question |
|---|---|
| **Novelty** | Does this escape the obvious first answer? Would I have thought of it without the frame? |
| **Feasibility** | Can this actually be built/shipped with what we have, in a reasonable timeframe? |
| **Fit** | Does it actually solve the restated problem and respect the stated constraints? |

Write `.diverge/<run-id>/scores.md` — a table of all branches × three axes × total, plus a
one-line justification per score. **Show this table to the user.** Scoring is not a secret.

### Phase 3 — PRUNE (+ human checkpoint)

Kill the branches that scored below the threshold (default: total ≤ 9 of 15, or any axis = 1).
Survivors continue. Write `.diverge/<run-id>/prune.md` listing killed + survivors + the reason
each died.

**Then stop and checkpoint with the user** — show the survivors and ask:
- Any branch you want to **force-keep** that got pruned?
- Any branch you want to **kill** that survived?
- Want to **re-seed** a new frame into the next round?

This checkpoint is the single biggest upgrade over fully-automatic ToT. Do not skip it unless the
user explicitly said "run it hands-off".

### Phase 4 — CONVERGE  (the step most ToT skills skip)

This is the payoff. Take the survivors and synthesize them into **one** recommended direction.
The goal is not "pick the winner" — it is **connect the dots**: find the synthesis that steals the
best move from each surviving frame and resolves their conflicts.

Write `.diverge/<run-id>/synthesis.md`:
- **Recommended direction** — one paragraph, decisive.
- **Inherited from** — which frame contributed which idea (the literal "connecting the dots").
- **Tradeoffs accepted** — what the synthesis gives up, and why that's the right tradeoff here.
- **First 3 moves** — concrete next steps.
- **What we explicitly rejected** — the runner-up, and why (so it's recoverable later).

If the survivors genuinely can't be synthesized (they're mutually exclusive strategies), say so
and present 2 directions max with a clear recommendation — do not fake a merge.

### Phase 5 — DEEPEN (optional, 1 round by default)

Only if the synthesis feels thin, or the user wants more depth: take the recommended direction
and run ONE more diverge round, this time with frames that stress-test *the synthesis itself*
(e.g. attacker, future-you, legacy-maintainer from the architecture pack). This turns divergence
into a cheap validation pass. Write to `.diverge/<run-id>/deepen/`.

After deepening, re-converge: update `synthesis.md` with the hardened direction.

---

## Output to the user

In the conversation, always end with:
1. The **synthesis** (recommended direction + inherited-from + first 3 moves) — this is what
   the user actually came for.
2. The **survivors table** so they can see the reasoning.
3. A pointer to the **`.diverge/<run-id>/` folder** for the full audit trail.
4. One question: **"Ship this direction, or re-seed a round?"**

Keep the in-chat output tight. The folder holds the detail; the chat holds the decision.

---

## Tuning knobs (state these when you run)

| Knob | Default | When to change |
|---|---|---|
| Branches N | 5 | 3 for speed, 7 for depth |
| Deepen rounds | 1 | 0 if user is in a hurry, 2 if stakes are high |
| Prune threshold | total ≤ 9/15 killed | raise to 11 if you want ruthless narrowing |
| Human checkpoint | ON | only off if user said "hands-off" |
| Frame pack | match task | blend packs for cross-domain problems |

State the knobs you chose at the top of the run so the user can adjust before you diverge.

---

## Reference files

- `references/frames-engineering.md` — frames for code/engineering problems
- `references/frames-creative.md` — frames for art/motion/media direction
- `references/frames-architecture.md` — frames for systems/architecture decisions
- `references/scoring-rubric.md` — the transparent 3-axis rubric with anchors
- `references/artifacts-schema.md` — the `.diverge/<run-id>/` folder contract

Load the frame pack you need at Phase 0; the others are reference-only.
