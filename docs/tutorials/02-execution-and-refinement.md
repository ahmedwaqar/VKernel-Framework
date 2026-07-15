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

```mermaid
flowchart TD
  R[Relational System: authoritative] --> G[Generator]
  G -->|soundness proof| R
  G --> E[Emulation and traces]
  G -->|completeness proof| X[Exhaustive bounded search]
```

## 1. Add execution without duplicating semantics

A `Generator system` contains finite initial states and successors. Its proof
fields show that every generated initial state and transition is permitted by
`system`. The executor is useful only because this connection is checked.

Soundness has one direction:

```text
generated transition  ->  permitted transition
```

`ExhaustiveGenerator` adds the reverse direction:

```text
permitted transition  ->  appears in generated successors
```

Without the second direction, a simulator may miss a bug. It may still produce
valid examples, but “no counterexample found” must be reported as `unknown`.

[`VKernel/Examples/Executable.lean`](../../VKernel/Examples/Executable.lean)
also proves completeness: every transition allowed by the toggle relation is
generated. This additional theorem is required before calling bounded search
exhaustive.

## 2. Choose the required verification strength

| Need | Required artifact | Valid conclusion |
|---|---|---|
| Run an example | sound generator | generated behavior is allowed |
| Find likely errors | sound generator plus checks | found violations are real |
| Exhaust a finite bound | exhaustive generator | no violation within that bound |
| Prove unbounded safety | invariant theorem | every reachable state is safe |

## 3. Relate two abstraction levels

Refinement connects models at different abstraction levels. In
[`VKernel/Examples/Refinement.lean`](../../VKernel/Examples/Refinement.lean), the
concrete toggle records an implementation-only step count. The relation equates
the abstract state with the concrete visible mode.

For every concrete step, the proof supplies a finite abstract execution ending
in a related state. `Refines.reachable` lifts the step proof to all reachable
concrete states. An observation-preservation theorem shows that clients see the
same toggle mode at both levels.

```mermaid
flowchart LR
  C1[Concrete state] -->|concrete step| C2[Concrete state']
  C1 -. relation .-> A1[Abstract state]
  C2 -. relation .-> A2[Abstract state']
  A1 -->|zero or more abstract steps| A2
```

Define the abstraction functions and state relation first. Then discharge
initial correspondence and one simulation case for every concrete transition.
Use `Refines.reachable` to lift those local obligations to all reachable
concrete states. State observations explicitly when the concrete state contains
implementation details that clients must not see.

## 4. Practical checklist

- Keep one authoritative relational `System`.
- Prove generator soundness before running it.
- Prove completeness before using exhaustive language.
- Record the search bound in every bounded result.
- State which abstract observation a refinement preserves.
- Never interpret a timeout or incomplete search as a proof.

Run both examples:

```sh
lake build VKernel.Examples.Executable VKernel.Examples.Refinement
```
