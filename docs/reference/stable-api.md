# Stable API reference

Applies to **VKernel 0.1.0**. Generated HTML supplies signatures and docstrings;
this reference states the semantic purpose and obligations of every stable API
family. `import VKernel` exports `VKernel.Core` and `VKernel.Module` only.

## Core semantics

| Interface | Meaning and principal operations |
|---|---|
| `Core.Ref Kind` | Typed identity for a modeled resource kind. Equality identifies the same resource; behavior belongs to a protocol, not the reference. |
| `Core.System State Label` | Authoritative relational semantics: `Initial` states and labeled `Step` transitions. `Deterministic` and `Enabled` are derived predicates. |
| `Core.Execution system` | Finite proof-carrying execution. `single` and `append` construct executions without defining another semantics. |
| `Core.Trace system` | Initial state plus chronological labeled steps. `labels` and `visited` are projections. |
| `Core.Reachable system state` | Existence of a valid execution. Use `initial`, `step`, and `of_trace` to establish reachability. |
| `Core.IsInvariant system property` | Property of every reachable state. `invariant_of_initial_and_step` reduces it to initialization and preservation obligations. |
| `Core.Observation State View` | State abstraction. `Equivalent` is equality of observations, with reflexive, symmetric, and transitive laws. |
| `Core.Generator system` | Executable successor enumeration proved sound. Absence of a generated counterexample is not exhaustive. |
| `Core.ExhaustiveGenerator system` | A generator with completeness evidence; required for bounded exhaustive conclusions. `ofFunction` adapts a deterministic partial step function. |
| `Core.Refines abstract concrete` | Forward simulation with state/label abstraction and initial/step correspondence. `execution` and `reachable` lift the simulation; `PreservesObservation` states view preservation. |

## Standalone module modeling

| Interface | Meaning and principal operations |
|---|---|
| `Module.Component State Input Output` | Standalone initial predicate and input/output transition relation. `system` exposes the corresponding core system; `Enabled` and `Deterministic` are derived. |
| `Module.Protocol State Input Output` | Component plus advertised `Accepts` precondition. `PreconditionsSufficient` proves accepted commands are enabled. `Component.toProtocol` uses enabledness as the precondition. |
| `Module.ProtocolInstance` | Associates a typed reference, protocol, and current local state. `InstanceStore` models lookup/update and proves identity preservation and local separation. |
| `Module.Contract component property` | Initial and step preservation proof for a local property. `invariant` and `execution` lift it globally. `AssumeGuarantee` makes environment assumptions explicit. |
| `Module.Implementation specification` | Finite executable initial/successor functions with soundness proofs. `Complete` is a separate obligation for exhaustive use. |
| `Module.Refines` | Component-level alias of core refinement. `invariant_of_refinement` transfers a proved abstract invariant under its correspondence premises. |
| `Module.Footprint Resource` | Declared read/write sets. `Disjoint` detects conflicting access and `ReadOnly` excludes writes. |
| `Module.Projection Global Local` | Lawful view/update of an owned state fragment. `Frames` states that a transition preserves another projection. |
| `Module.Component.product` | Independent product composition. Frame theorems and `independent_updates_commute` justify local reasoning. |
| `Module.Contract.product` | Combines contracts for product components. Its premises keep each proof local to its component. |
| `Module.RelyGuarantee State` | Environment rely relation and component guarantee relation. `Compatible` checks mutual assumptions; `joint_invariant` proves a shared invariant. |
| Isolation predicates | `SpatialFrame`, `ObservationalNoninterference`, `TemporalIsolation`, `AuthorityPreservation`, and `FaultContainment` are distinct claims. `PermittedFlow` declares an allowed domain/channel flow; it does not prove enforcement. |

## Optional, versioned APIs

`VKernel.Automation`, `VKernel.Architecture`, `VKernel.Analysis`,
`VKernel.Libraries`, and case-study umbrellas are versioned but intentionally
not re-exported by `VKernel`. Import them explicitly. `VKernel.Legacy` is
unstable and excluded from compatibility guarantees.

See [traceability](../traceability.md) for theorem evidence,
[API stability](../release/api-stability.md) for compatibility policy, and the
generated documentation for exact implicit parameters and field signatures.
