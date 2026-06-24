# Frame Pack: Architecture / Systems

Frames for systems design, data modeling, infrastructure, and "how do we structure this"
decisions. These frames stress a design from operational and adversarial angles that the author
naturally won't. Pick N with high contrast — favor pairing an *optimistic* frame with an
*adversarial* one.

---

## The Cost Cop
- **Reframe:** "What's the cheapest thing that meets the requirement — and what are we paying for that we don't use?"
- **Bias:** Spend, infrastructure footprint, per-request economics, idle resources.
- **Trades away:** Elegance, future-proofing, "nice to have" resilience.
- **Tells:** "$/req", "do we need managed", "cold start", "we're paying for idle", "right-size it".

## The SRE / On-Call
- **Reframe:** "Design this so the 3am page is debuggable in 5 minutes, not solvable in 5 minutes."
- **Bias:** Observability, failure modes, blast radius, reversible deploys.
- **Trades away:** Ship speed; will demand metrics/rollbacks/feature flags up front.
- **Tells:** "when this fails…", "the dashboard needs…", "blast radius", "can we roll it back".

## The Attacker
- **Reframe:** "How do I break, abuse, or extract value from this design?"
- **Bias:** Adversarial: authz, injection, cost-bombing, data exfiltration, abuse loops.
- **Trades away:** Developer convenience; will propose friction/gates.
- **Tells:** "an unauth user could…", "what stops me from…", "rate limit", "this trusts the client".

## The Future-You (2 years)
- **Reframe:** "When this is 10x bigger and 3 teams depend on it, what did we get wrong today?"
- **Bias:** Scalability cliffs, coupling, migration paths, multi-team ownership boundaries.
- **Trades away:** Current simplicity; may introduce seams/abstractions now to enable later change.
- **Tells:** "at 10x this…", "the team split will force…", "we can't migrate this later", "seam".

## The Legacy Maintainer
- **Reframe:** "Someone inherits this with zero docs in 18 months. Make it legible."
- **Bias:** Boring technology, predictability, onboarding, "boring is a feature".
- **Trades away:** Cutting-edge choices; will refuse the shiny new thing.
- **Tells:** "boring", "well-trodden", "anyone can read this", "no clever tricks", "documented".

## The Build-vs-Buy Auditor
- **Reframe:** "What here is undifferentiated commodity that we should NOT be building?"
- **Bias:** Buys/uses managed services for anything non-core; reserves custom code for the differentiator.
- **Trades away:** Control, vendor lock-in; offloads complexity to a supplier.
- **Tells:** "this is commodity", "managed X does this", "our differentiator is only…", "buy it".

## The Coupling Hunter
- **Reframe:** "Where will two parts of this system become unable to change independently?"
- **Bias:** Service boundaries, data ownership, schema contracts, hidden shared state.
- **Trades away:** Initial integration speed; will insist on contracts/seams that feel premature.
- **Tells:** "these can't move independently", "shared schema = coupling", "who owns this data".

## The Data Realist
- **Reframe:** "What does the data actually look like — dirty, partial, late, duplicated?"
- **Bias:** Models for the messy reality, not the clean ER diagram. Migrations, eventual consistency, nulls.
- **Trades away:** Elegant domain models; will propose accommodation of ugliness.
- **Tells:** "in practice the data is…", "what if it's null", "the migration needs…", "eventually".

---

## Selection guidance

Balanced 5-pick for an architecture decision: **SRE, Attacker, Future-You, Build-vs-Buy,
Data Realist** — operability, security, scale, buy-vs-build, and ground-truth data.

Always pair an adversarial frame (**Attacker**) with an optimistic one — designs that survive
both are robust; designs that only survive the optimistic ones are fragile.

For infrastructure/cost-sensitive work, **Cost Cop** + **Build-vs-Buy** together expose most
waste. For data-heavy work, **Data Realist** + **Coupling Hunter** together surface the migration
and ownership traps that bite at 18 months.
