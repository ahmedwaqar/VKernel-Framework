# Prove a scheduler decision

Applies to **VKernel 0.1.0**.

**Verification contract:** the goal is policy soundness for a finite task set;
the boundary excludes execution time and hardware dispatch; task eligibility
and policy configuration are explicit assumptions; the scenario selects a
task; the scheduler soundness theorem is the result; Lean is expected to prove
eligibility and policy compliance or expose a counterexample.

Import `VKernel.Libraries.Scheduling`. Describe each schedulable entity with a
`TaskDescription`: identity, eligibility, priority, and deadline. These are
policy inputs, not kernel task-control blocks.

```mermaid
flowchart TD
  T[Task descriptions] --> P[Scheduling policy relation]
  C[Policy configuration] --> P
  S[Policy-local state] --> P
  P --> D[Decision: run task or idle]
  D --> E[Eligibility proof]
  D --> O[Policy-order proof]
  D --> F[Frame proof]
  E --> SC[Scheduler contract]
  O --> SC
  F --> SC
```

## 1. Define the scheduler boundary

Do not begin with the full kernel state. Define the smallest view required by
the policy. For fixed priority this is identity, eligibility, priority, and
deadline. The scheduler does not own task memory, queues, or driver state.

In an RTOS profile, document how lifecycle states produce `eligible`. Typically
ready tasks are eligible while blocked and suspended tasks are not. The generic
library intentionally does not hardcode those RTOS-specific states.

## 2. State tasks and the expected decision

```lean
def low : TaskDescription Nat :=
  { identity := 1, eligible := true, priority := 2, deadline := 20 }

def high : TaskDescription Nat :=
  { identity := 2, eligible := true, priority := 10, deadline := 10 }

def blocked : TaskDescription Nat :=
  { identity := 3, eligible := false, priority := 20, deadline := 5 }

def tasks := [low, high, blocked]
```

The correct fixed-priority decision is `.run 2`: task 2 is eligible and has
maximal priority. Task 3 must not run even though its priority is numerically
higher.

## 3. Prove the policy relation

A `FixedPriorityDecision tasks decision` proves:

- a selected identity occurs in the supplied descriptions;
- the selected task is eligible;
- idle is allowed only when no task is eligible;
- the selected task has maximal priority among eligible tasks.

`SchedulerSoundness` combines that decision relation with well-formed
policy-local state. `scheduler_touches_only_policy_state` makes the framing
boundary explicit. `FixedPriorityConfig` records preemption and equal-priority
time-slicing choices without giving either option privileged core semantics.

Construct `FixedPriorityDecision tasks (.run 2)` and fill its four obligations.
For a real scheduler these proofs reuse adapter lemmas connecting kernel task
status to `eligible`. If the decision is `.idle`, prove every supplied task is
ineligible.

## 4. Prove policy-state and frame obligations

`SchedulerSoundness` adds policy-state well-formedness. The shared
`SchedulerContract` is policy-neutral, so fixed priority and round robin can use
the same client boundary. `scheduler_touches_only_policy_state` shows that the
abstract scheduling update leaves task descriptions unchanged.

```mermaid
flowchart LR
  B[Before: tasks and policy state] -->|decision| A[After]
  A --> T[Task descriptions unchanged]
  A --> P[Only policy state updated]
```

## 5. Connect the policy to an RTOS

Write an adapter from the RTOS task model to `TaskDescription` and prove that
its eligibility value matches the lifecycle states allowed to run. Keep
dispatch, context switching, interrupts, and execution time in separate
components unless the property requires them. Connect those components through
explicit protocols rather than expanding the generic scheduler interface.

`RoundRobinDecision` demonstrates a second policy using the same descriptions
and decisions. See `VKernel/Examples/Scheduling.lean` for compiling fixed
priority, idle, and round-robin proofs. No kernel implementation is imported or
constructed in that example.

## Scheduler verification checklist

- Every selected identity exists in the supplied descriptions.
- A selected task is eligible.
- Idle implies no eligible task exists.
- The configured policy order is respected.
- Policy-local state remains well formed.
- Scheduler steps frame state they do not own.
- Tie-breaking, preemption, and time slicing are explicit.
- Liveness or fairness is not inferred from a one-step safety contract.

Run the complete example with:

```sh
lake build VKernel.Examples.Scheduling
```
