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

A `FixedPriorityDecision tasks decision` proves:

- a selected identity occurs in the supplied descriptions;
- the selected task is eligible;
- idle is allowed only when no task is eligible;
- the selected task has maximal priority among eligible tasks.

`SchedulerSoundness` combines that decision relation with well-formed
policy-local state. `scheduler_touches_only_policy_state` makes the framing
boundary explicit. `FixedPriorityConfig` records preemption and equal-priority
time-slicing choices without giving either option privileged core semantics.

`RoundRobinDecision` demonstrates a second policy using the same descriptions
and decisions. See `VKernel/Examples/Scheduling.lean` for compiling fixed
priority, idle, and round-robin proofs. No kernel implementation is imported or
constructed in that example.
