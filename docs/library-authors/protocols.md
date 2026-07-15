# Protocol author guide

Applies to **VKernel 0.1.0**.

Use a `Component State Input Output` when permitted behavior is completely
described by initial states and transitions. Upgrade it with `toProtocol`, or
define `Protocol` directly, when clients need an explicit command precondition.
Keep resource identity in `Core.Ref Kind`; do not add mutex, task, channel, or
device constructors to the framework core.

An author should provide, in order:

1. ordinary Lean types for local state, commands, and observable events;
2. a compact `Initial` predicate and `Step` relation;
3. `Accepts` plus `PreconditionsSufficient`, if using `Protocol`;
4. a `ProtocolInstance`/`InstanceStore` only when multiple referenced instances
   must coexist;
5. a `Contract` for every advertised invariant;
6. an `Implementation` and `Complete` proof when exhaustive execution is used;
7. refinement when replacing one implementation without reproving clients.

The model boundary must say which environment actions, fairness assumptions,
faults, timing, and hardware effects are omitted. Preconditions are interface
rules, not proofs that callers obey them. Likewise, a finite generator is only
an emulator until soundness is proved, and only exhaustive after `Complete`.

The compiling canonical example is `VKernel.Examples.Onboarding`: its goal is
to define a third-party referenced latch protocol and prove its invariant. Its
boundary is one isolated Boolean resource, its assumptions are exactly its
protocol transitions, its scenario exercises commands through the executable
model, and `vkernel_invariant` is expected to close the routine obligations.
See tutorial 03 and `VKernel.Examples.BinaryLatch` for alternatives.
