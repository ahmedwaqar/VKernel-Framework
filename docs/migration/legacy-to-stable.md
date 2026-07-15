# Migration from the exploratory prototype

The original API remains under `import VKernel.Legacy`. It hardcodes tasks,
channels, scheduler actions, a global kernel state, and the `Service` interface.
It is retained only for regression compatibility.

For new models:

| Exploratory API | Stable replacement |
|---|---|
| global `State`/`Action` | model-defined state/input/output plus `Module.Component` |
| `Kernel.stepWith` | model-defined relational `Component.Step` |
| `runWith` | `Core.Execution`, an `Implementation`, or a `Generator` |
| old `Invariant` | `Core.IsInvariant` and `Module.Contract` |
| old `Refines` | `Core.Refines` / `Module.Refines` |
| `Service` | standalone `Component` or `Protocol` |
| hardcoded mutex/channel | optional synchronization/communication libraries |
| scheduler over kernel tasks | scheduling library over `TaskDescription` |

Migration should preserve the old behavior as an explicit component relation,
prove executable correspondence, and then move client proofs to the protocol or
contract. Do not import `VKernel.Legacy` from stable modules or libraries.
