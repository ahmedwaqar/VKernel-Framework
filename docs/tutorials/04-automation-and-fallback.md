# Automation and interactive fallback

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is sound proof assistance with visible
missing context; the boundary is the example transition systems; registered
lemmas are explicit assumptions; scenarios include proof, counterexample, and
unknown outcomes; `interactive_completion` is the fallback theorem; automation
must either create a checked proof term or leave honest obligations.

```mermaid
flowchart TD
  G[Write precise theorem] --> A[Run VKernel tactic]
  A --> Q{All obligations solved?}
  Q -- yes --> K[Lean kernel checks proof term]
  Q -- no --> O[Expose ordinary Lean goals]
  O --> L[Add a narrow model lemma or premise]
  L --> A
```

## 1. Start with the theorem, not the tactic

Automation should solve obligations, not decide what the model means. Write the
full theorem type with the intended system, property, and assumptions first.
Use attributes only for facts that are safe to reuse across proofs.

Import `VKernel.Automation` to enable the declaration attributes and small
proof-producing tactics. Mark reusable facts with `@[vkernel_contract]`,
`@[vkernel_invariant]`, `@[vkernel_frame]`, `@[vkernel_refinement]`, or
`@[vkernel_assumption]`. These are ordinary Lean attributes; their index is
reconstructed from compiled source declarations.

`vkernel_invariant` applies invariant induction and tries routine
simplification. `vkernel_contract` constructs the corresponding local contract,
and `vkernel_product left, right` composes two proved local contracts. Every
successful invocation elaborates to an ordinary Lean proof term checked by the
kernel.

## 2. Select the smallest proof procedure

| Goal | Procedure | Result |
|---|---|---|
| global invariant | `vkernel_invariant` | induction and routine simplification |
| local contract | `vkernel_contract` | initialization and preservation fields |
| product contract | `vkernel_product left, right` | composed local contracts |
| manual reasoning required | `vkernel_invariant_obligations` | ordinary Lean subgoals |

## 3. Treat open goals as requests for context

When model-specific reasoning is needed, use
`vkernel_invariant_obligations`. It applies the sound induction rule and leaves
the initial-state and transition-preservation obligations as normal Lean goals.
The user can prove intermediate lemmas, perform induction or case analysis, and
invoke automation again on later subgoals. The complete example is
`VKernel/Examples/Automation.lean`.

Typical missing facts are a priority bound, a command precondition, footprint
disjointness, or a transition-specific lemma. Add only the fact requested by
the goal. Do not add a global axiom merely to make simplification succeed.

```lean
theorem my_invariant : IsInvariant system Safe := by
  vkernel_invariant_obligations
  · -- initial-state obligation
    simp [system, Safe]
  · intro source label target safeSource step
    cases step <;> simp_all [Safe]
```

## 4. Interpret outcomes correctly

Automation metadata uses `Automation.Context.schemaVersion`; incompatible
generated metadata must be rebuilt. `ProofReport` records assumptions,
theorems, and one of four distinct outcomes: proved, unresolved,
counterexample, or unknown.

`Analysis.boundedExplore` requires an exhaustive generator before reporting
that no counterexample exists within a bound. `Analysis.simulateCheck` accepts
a merely sound generator, but if it finds no violation it returns `unknown`.
An incomplete search, failed tactic, or timeout is therefore never represented
as proof that a property is false.

```mermaid
flowchart LR
  P[Proved] --> V[Checked theorem]
  U[Unresolved] --> M[More proof context needed]
  C[Counterexample] --> T[Inspect valid trace]
  N[Unknown] --> E[Increase coverage or prove invariant]
```

## 5. Debug in this order

1. Confirm the theorem mentions the intended system and property.
2. Replace a high-level tactic with its obligation-producing variant.
3. Case-split on transition evidence.
4. Decide whether a missing premise belongs in the protocol or theorem.
5. Prove a reusable lemma and register it only if broadly applicable.
6. Run the axiom audit for public theorems.

Complex scheduler, interference, or refinement arguments should freely use
Lean's interactive induction, cases, rewriting, and intermediate lemmas.
