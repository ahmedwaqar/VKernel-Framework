# Tutorial 2: executable semantics and refinement

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is correspondence between executable and
relational behavior; the boundary is the example state machine; generator
soundness (and completeness where claimed) is explicit; the scenario executes
generated steps; the refinement/reachability theorems are the result; Lean is
expected to check every correspondence field.

The authoritative behavior remains a labeled transition relation. An executable
model supplies finite initial states and successors plus a soundness theorem:
every generated transition is allowed by the relation.

[`VKernel/Examples/Executable.lean`](../../VKernel/Examples/Executable.lean)
also proves completeness: every transition allowed by the toggle relation is
generated. This additional theorem is required before calling bounded search
exhaustive.

Refinement connects models at different abstraction levels. In
[`VKernel/Examples/Refinement.lean`](../../VKernel/Examples/Refinement.lean), the
concrete toggle records an implementation-only step count. The relation equates
the abstract state with the concrete visible mode.

For every concrete step, the proof supplies a finite abstract execution ending
in a related state. `Refines.reachable` lifts the step proof to all reachable
concrete states. An observation-preservation theorem shows that clients see the
same toggle mode at both levels.

Run both examples:

```sh
lake build VKernel.Examples.Executable VKernel.Examples.Refinement
```
