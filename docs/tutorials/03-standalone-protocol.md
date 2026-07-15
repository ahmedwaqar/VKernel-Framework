# Define a standalone protocol

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is a reusable latch protocol and invariant;
the boundary is one referenced Boolean resource; no kernel behavior is assumed;
the executable examples issue latch commands; the contract invariant is the
theorem; routine obligations are expected to close automatically.

Import `VKernel.Module`, then define ordinary Lean types for local state, input,
and output. A component supplies only its initial-state predicate and transition
relation:

```mermaid
flowchart TD
  P[Service property] --> S[Local State]
  S --> IO[Commands and Events]
  IO --> C[Component: Initial and Step]
  C --> PR[Protocol: accepted commands]
  PR --> CT[Contract: preserved property]
  PR --> RI[Typed referenced instance]
  C --> IM[Executable Implementation]
```

## 1. Model a service independently

Treat a mutex, queue, timer, filesystem, or driver endpoint as a local state
machine. It should not depend on a kernel unless the property truly requires a
kernel interaction. The environment communicates through commands and events.

```lean
import VKernel.Module

open VKernel.Module

inductive Command where | set | clear | read
inductive Event where | done | value (state : Bool)

def latch : Component Bool Command Event where
  Initial state := state = false
  Step source command target event :=
    match command with
    | .set => target = true ∧ event = .done
    | .clear => target = false ∧ event = .done
    | .read => target = source ∧ event = .value source
```

The model boundary is deliberately narrow: `Bool` is the entire local state,
and commands cannot access unrelated memory. `read` preserves state and returns
an observation. The same pattern scales to a mutex owner/waiter record, bounded
queue, or storage map.

## 2. Add interface preconditions when needed

Use `Protocol` only when the interface needs an advertised input precondition.
Use `Contract` to package initialization and step-preservation proofs for a
local invariant. `Contract.invariant` lifts those local obligations to every
reachable state.

`Protocol.Accepts state command` documents legal calls and its
`step_accepts` proof connects accepted calls to enabled behavior. For example,
a mutex may accept `release task` only when that task owns it. Acceptance does
not prove that a composed client obeys the rule; that remains a client proof.

```mermaid
sequenceDiagram
  participant Client
  participant Protocol
  participant Resource
  Client->>Protocol: command
  Protocol->>Protocol: establish Accepts
  Protocol->>Resource: permitted Step
  Resource-->>Client: event
```

## 3. Give instances typed identities

Define a marker type such as `inductive LatchKind`, then construct a
`ProtocolInstance LatchKind ...` containing a `Core.Ref LatchKind`. Marker types
prevent using a task reference where a latch reference is expected. Use
`InstanceStore` when several instances need lookup/update and separation laws.

## 4. State and prove a contract

`Contract` contains exactly two proof obligations: all initial states satisfy
the property, and every transition preserves it. `Contract.invariant` then
lifts those local facts to every reachable state. If preservation depends on an
environment rule, state an assume/guarantee contract instead of hiding the rule.

```lean
def safe : Contract latch Valid where
  initial state initial := by
    -- prove Valid for every initial state
    ...
  preserved source command target event sourceValid step := by
    -- prove every permitted Step preserves Valid
    ...
```

## 5. Add the emulator last

An `Implementation` supplies finite initial states and executable successors.
Its required proof fields establish soundness against the same component
relation used for proofs. Prove `Implementation.Complete` before treating its
finite results as exhaustive; soundness alone is sufficient only for running
allowed scenarios.

## 6. Compose only when the property requires it

Prefer a standalone proof. Compose components for a property involving their
interaction. Declare footprints and projections so frame proofs show which
state each component may change. Use compatible rely/guarantee relations when
the environment can interfere between component steps.

See `VKernel/Examples/BinaryLatch.lean` for two interchangeable implementations
of one user-defined protocol and `VKernel/Examples/BoundedCounter.lean` for a
local invariant and complete executor. Neither model constructs a kernel or
global environment.

`VKernel/Examples/Onboarding.lean` combines the complete onboarding path in one
compiling source file: a third-party command/event protocol, a typed referenced
instance, and a `vkernel_invariant` proof.

## Completion checklist

- State, commands, and events contain only property-relevant information.
- `Initial` and `Step` are short enough to audit.
- Preconditions distinguish legal calls from possible transitions.
- Each resource kind has a typed reference.
- Contracts expose assumptions and preserved properties.
- Execution is sound; completeness is claimed only when proved.
- Excluded timing, faults, fairness, and hardware behavior are documented.
