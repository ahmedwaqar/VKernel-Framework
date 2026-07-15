# Troubleshooting

Applies to **VKernel 0.1.0**.

## Import or build failures

Confirm that `lean-toolchain` is honored, run `lake update`, then `lake build`.
In a consumer project, pin VKernel and import `VKernel` for stable core/module
APIs. Optional libraries and automation require their explicit umbrellas.
Declarations under `VKernel.Legacy` are not exported or compatibility-stable.

## Automation leaves goals

This normally means model-specific context is missing, not that the property is
false. Run `vkernel_invariant_obligations` to expose initialization and
preservation goals. Inspect command/state cases, prove the missing lemma, and
resume with ordinary Lean tactics or VKernel automation. Register reusable
facts with the appropriate `@[vkernel_*]` attribute. See
`VKernel.Examples.Automation.interactive_completion`.

## Search returns `unknown`

`simulateCheck` uses a sound generator and cannot conclude that an unobserved
counterexample does not exist. Supply an `ExhaustiveGenerator` and a finite
bound to `boundedExplore` for bounded exhaustiveness. A timeout or incomplete
generator must remain `unknown`.

## A counterexample appears

Read the trace from the initial state forward. Check whether the violated claim
uses the intended observation and whether every environment action and
precondition is modeled. A valid counterexample refutes the stated model/property
pair; it does not automatically refute a differently configured RTOS.

## Composition or isolation does not prove

Check write-footprint disjointness, projection frame laws, rely/guarantee
compatibility, and declared permitted flows. Partition placement alone never
proves isolation. State excluded channels and enforcement assumptions in the
interference report.

## Proof-strength checklist

- Scenario execution demonstrates one behavior.
- A sound generator can find bugs but cannot establish absence.
- An exhaustive bounded search proves only its bound.
- An invariant theorem covers all states reachable under the stated relation.
- Refinement transfers only properties covered by its correspondence and
  observation premises.
