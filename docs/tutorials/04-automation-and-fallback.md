# Automation and interactive fallback

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is sound proof assistance with visible
missing context; the boundary is the example transition systems; registered
lemmas are explicit assumptions; scenarios include proof, counterexample, and
unknown outcomes; `interactive_completion` is the fallback theorem; automation
must either create a checked proof term or leave honest obligations.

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

When model-specific reasoning is needed, use
`vkernel_invariant_obligations`. It applies the sound induction rule and leaves
the initial-state and transition-preservation obligations as normal Lean goals.
The user can prove intermediate lemmas, perform induction or case analysis, and
invoke automation again on later subgoals. The complete example is
`VKernel/Examples/Automation.lean`.

Automation metadata uses `Automation.Context.schemaVersion`; incompatible
generated metadata must be rebuilt. `ProofReport` records assumptions,
theorems, and one of four distinct outcomes: proved, unresolved,
counterexample, or unknown.

`Analysis.boundedExplore` requires an exhaustive generator before reporting
that no counterexample exists within a bound. `Analysis.simulateCheck` accepts
a merely sound generator, but if it finds no violation it returns `unknown`.
An incomplete search, failed tactic, or timeout is therefore never represented
as proof that a property is false.
