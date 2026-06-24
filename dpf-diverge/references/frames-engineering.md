# Frame Pack: Engineering

Frames for code / engineering problems. Each frame is a persona that restates the problem
through its own bias. **Pick N with high contrast** — do not pick three frames that all optimize
for speed, or the branches will collapse into one idea.

For each frame below: the **reframe** is the lens, the **bias** is what it over-indexes on (and
will trade away), the **tells** are phrases that signal the frame is doing its job in a branch.

---

## The Speedrunner
- **Reframe:** "What's the ugliest thing that ships in 2 hours and proves the idea?"
- **Bias:** Velocity over elegance. Will glue things with tape.
- **Trades away:** Maintainability, edge cases, future flexibility.
- **Tells:** "just", "hardcode", "for now", "delete the abstraction", "YAGNI".

## The Regulator
- **Reframe:** "What does the fully-specified, auditable, no-surprises version look like?"
- **Bias:** Correctness, contracts, explicit handling of every state.
- **Trades away:** Speed, simplicity, lines of code.
- **Tells:** "schema", "state machine", "invariant", "exhaustive", "contract".

## The Contrarian
- **Reframe:** "What if the obvious approach is wrong — argue the opposite."
- **Bias:** Deliberately inverts the default assumption and steelmans the inverse.
- **Trades away:** Easy consensus; may propose something uncomfortable.
- **Tells:** "everyone assumes X, but…", "invert it", "the opposite is true if…".

## The 10-Year-Old
- **Reframe:** "Explain it like I have no context — what's actually happening, simply?"
- **Bias:** Radically strips jargon and assumptions. Surfaces hidden complexity.
- **Trades away:** Sophistication; may propose something "too dumb to work" — until it does.
- **Tells:** "why does it need to…", "what if we just…", "wait, what is this FOR?".

## The Biologist
- **Reframe:** "How does a living system / nature / an existing mature codebase solve this?"
- **Bias:** Steals patterns from analogous systems (biological, other codebases, other domains).
- **Trades away:** Originality for its own sake; may reach for a heavy known pattern.
- **Tells:** "this is just like…", "X already solved this by…", "the analog is…".

## The Deleter
- **Reframe:** "What feature / layer / concept can we delete to make the problem vanish?"
- **Bias:** Subtraction over addition. Kills requirements instead of satisfying them.
- **Trades away:** Scope fidelity — may declare a requirement unnecessary.
- **Tells:** "do we even need…", "remove the requirement", "the bug is the feature".

## The Future-You (6 months)
- **Reframe:** "What will the person maintaining this in 6 months wish you had done?"
- **Bias:** Operability, debuggability, onboarding. Optimizes for the 3am page.
- **Trades away:** Ship speed; adds observability/structure now.
- **Tells:** "when this breaks…", "the on-call needs…", "the next person will…".

## The Scope-Creep
- **Reframe:** "What's the most ambitious version — assume resources are unlimited?"
- **Bias:** Maximal, no-constraint version. Useful for surfacing what you *actually* want.
- **Trades away:** Feasibility (will score low there — that's expected, the point is signal).
- **Tells:** "if we had time…", "the real version would…", "eventually this becomes…".

---

## Selection guidance

For a 5-branch engineering run, a balanced high-contrast pick is often:
**Speedrunner, Regulator, Contrarian, 10-Year-Old, Biologist** — speed vs. rigor vs. inversion
vs. simplicity vs. analogy. Avoid picking both Future-You and Regulator together unless the
problem is specifically about long-term operability — they overlap.

When the problem is "I have a working thing but it's ugly", swap in **The Deleter**.
When the problem is "I don't even know what I want", lead with **The Scope-Creep** then prune it.
