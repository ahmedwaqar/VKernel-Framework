# Define a standalone protocol

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is a reusable latch protocol and invariant;
the boundary is one referenced Boolean resource; no kernel behavior is assumed;
the executable examples issue latch commands; the contract invariant is the
theorem; routine obligations are expected to close automatically.

Import `VKernel.Module`, then define ordinary Lean types for local state, input,
and output. A component supplies only its initial-state predicate and transition
relation:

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

Use `Protocol` only when the interface needs an advertised input precondition.
Use `Contract` to package initialization and step-preservation proofs for a
local invariant. `Contract.invariant` lifts those local obligations to every
reachable state.

An `Implementation` supplies finite initial states and executable successors.
Its required proof fields establish soundness against the same component
relation used for proofs. Prove `Implementation.Complete` before treating its
finite results as exhaustive; soundness alone is sufficient only for running
allowed scenarios.

See `VKernel/Examples/BinaryLatch.lean` for two interchangeable implementations
of one user-defined protocol and `VKernel/Examples/BoundedCounter.lean` for a
local invariant and complete executor. Neither model constructs a kernel or
global environment.

`VKernel/Examples/Onboarding.lean` combines the complete onboarding path in one
compiling source file: a third-party command/event protocol, a typed referenced
instance, and a `vkernel_invariant` proof.
