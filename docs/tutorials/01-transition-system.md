# Tutorial 1: a labeled transition system

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is toggle-state safety; the boundary is one
abstract Boolean machine; there are no external assumptions; the executable
scenario toggles twice; `validState_invariant` is the theorem; Lean is expected to
close its initial and preservation cases.

This tutorial introduces VKernel's entire semantic starting point: states,
labels, initial states, and permitted transitions. The compiling source is
[`VKernel/Examples/Toggle.lean`](../../VKernel/Examples/Toggle.lean).

```mermaid
stateDiagram-v2
  [*] --> off
  off --> on: toggle
  on --> off: toggle
  off --> off: observe
  on --> on: observe
```

## 1. Start from the property boundary

Suppose the property concerns only whether a device is on or off. Do not add a
task list, clock, or kernel state: irrelevant state creates unnecessary proof
obligations. Labels name observable causes of change; they are not executable
functions and may describe nondeterministic behavior.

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

## 2. Assemble the system

```lean
def system : System State Label where
  Initial state := state = .off
  Step := Step
```

`Initial` is a predicate, so a model may permit several initial states. `Step`
is also a proposition: it says what is allowed without forcing the model to be
deterministic or executable.

## 3. Describe one scenario

A `Trace system` contains a start, chronological `(label, nextState)` entries,
an end state, and evidence that every entry follows `system.Step`. Constructing
an invalid trace is therefore rejected by Lean. A trace demonstrates one
possible behavior; it is not yet a universal safety proof.

```mermaid
flowchart LR
  O1[off] -->|toggle| N[on]
  N -->|observe| N2[on]
  N2 -->|toggle| O2[off]
```

## 4. Prove the invariant

To prove an invariant, establish it for every initial state and show that every
transition preserves it:

```lean
apply invariant_of_initial_and_step
```

In the initial goal, use the `Initial` hypothesis. In the preservation goal,
case-split on the `Step` evidence; each constructor represents one allowed
transition. The resulting theorem covers every finite reachable execution.

## 5. Check and extend the model

Build the canonical source, then try adding a `fail` label and a transition to
a new state. Lean will identify exactly which definitions and invariant cases
must change. Before weakening the property, decide whether the new behavior is
intended or is a modeling error.

Run the example with:

```sh
lake build VKernel.Examples.Toggle
```

No task, kernel, scheduler, or communication concept is needed. Those will be
optional libraries constructed later from this semantic foundation.
