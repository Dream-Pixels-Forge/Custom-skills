# Scoring Rubric

Every branch is scored on **three axes, 1–5 each** (total 3–15). This is transparent and
arguable — the user sees the scores and can disagree. That's the point: a black-box score
produces a black-box prune.

## The three axes

### Novelty (1–5) — "Would I have thought of this without the frame?"
The whole purpose of diverging. A branch that just restates the obvious first answer has failed
the exercise even if it's a good idea — it didn't earn its branch.

| Score | Meaning |
|---|---|
| 5 | Genuinely surprising. I would NOT have reached this without the frame. Connects dots I wasn't connecting. |
| 4 | A non-obvious angle I probably wouldn't have led with, but recognize as good once stated. |
| 3 | Reasonably distinct from the default. Valid reframing. |
| 2 | A minor variant of the obvious answer. |
| 1 | Just the default answer wearing a costume. |

### Feasibility (1–5) — "Can this actually be built/shipped with what we have?"
Not "is it a good idea" — "can we do it". A 5-novelty idea that requires rewriting the platform
is a 1-feasibility idea. Score honestly; feasibility is what makes the prune meaningful.

| Score | Meaning |
|---|---|
| 5 | Ships in the current stack, near-term, with existing skills/tools. |
| 4 | Buildable, minor stretch — one new dependency or technique. |
| 3 | Achievable but real work — non-trivial new infra or skill gap. |
| 2 | Hard — significant platform change, long timeline, or uncertain tech. |
| 1 | Not feasible under current constraints (but keep the *idea* — it may inform the synthesis). |

### Fit (1–5) — "Does it actually solve the restated problem and respect the constraints?"
A frame can be novel and feasible but still miss the point. Fit checks alignment with the
Phase 0 problem statement and stated constraints. **A branch that ignores a stated constraint
caps at Fit = 2**, no matter how clever.

| Score | Meaning |
|---|---|
| 5 | Solves the exact problem, honors every constraint, clearly on-target. |
| 4 | Solves it well; minor constraint flex or partial coverage. |
| 3 | Addresses the core of the problem adequately. |
| 2 | Tangential, or violates a minor constraint. |
| 1 | Misses the problem or violates a hard constraint. |

---

## How to total and prune

- **Total = Novelty + Feasibility + Fit** (3–15).
- **Default prune threshold:** total ≤ 9 → killed. Raise to 11 for ruthless narrowing; lower to
  7 if you want a wide survivor pool for a rich synthesis.
- **Auto-kill rules** (override the total — these are disqualifiers):
  - Any axis = 1 → killed, regardless of total. A 1 means the branch failed at something
    fundamental (either totally unoriginal, infeasible, or off-target).
  - Fit ≤ 2 → killed. Off-target ideas waste the synthesis step.

## Scoring discipline

- **Score before you love it.** Read the branch, score it cold. Don't argue it up because the
  frame was clever — the *idea* is scored, not the frame.
- **Write a one-line justification per axis** in `scores.md`. A score with a reason can be
  argued; a bare number can't.
- **One high axis can't rescue a low one.** A wildly novel but infeasible idea (5/1/3 = 9) is
  NOT equivalent to a solid (3/4/4 = 11). The auto-kill on Feasibility=1 catches this; the
  justification makes the difference legible.
- **Novelty is not goodness.** A novel bad idea is still a 1 on Fit. Resist novelty-washing.

## Showing scores to the user

Always present the full table. Format:

```
| Branch | Frame          | Nov | Feas | Fit | Total | Verdict |
|--------|----------------|-----|------|-----|-------|---------|
| 1      | Speedrunner    | 3   | 5    | 4   | 12    | survive |
| 2      | Regulator      | 2   | 3    | 5   | 10    | survive |
| 3      | Contrarian     | 5   | 1    | 3   | 9 → K | kill (Feas=1)
| ...
```

Then run the human checkpoint (Phase 3) before converging.
