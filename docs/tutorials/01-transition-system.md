# Tutorial 1: a labeled transition system

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is toggle-state safety; the boundary is one
abstract Boolean machine; there are no external assumptions; the executable
scenario toggles twice; `validState_invariant` is the theorem; Lean is expected to
close its initial and preservation cases.

This tutorial introduces VKernel's entire semantic starting point: states,
labels, initial states, and permitted transitions. The compiling source is
[`VKernel/Examples/Toggle.lean`](../../VKernel/Examples/Toggle.lean).

The toggle has two states and two labels:

```lean
inductive State where | off | on
inductive Label where | toggle | observe
```

Its authoritative behavior is a relation:

```lean
inductive Step : State → Label → State → Prop where
  | toggleOff : Step .off .toggle .on
  | toggleOn : Step .on .toggle .off
  | observe (state) : Step state .observe state
```

The relation allows proofs to inspect exactly which behavior is permitted. A
`Trace` packages a chronological finite execution. `Reachable` states are the
endpoints of traces beginning in an initial state.

To prove an invariant, establish it for every initial state and show that every
transition preserves it:

```lean
apply invariant_of_initial_and_step
```

Run the example with:

```sh
lake build VKernel.Examples.Toggle
```

No task, kernel, scheduler, or communication concept is needed. Those will be
optional libraries constructed later from this semantic foundation.
