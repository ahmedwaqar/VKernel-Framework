# Initial release acceptance audit

Status: **all 27 criteria satisfied by compiling evidence**.

| # | Status | Direct evidence |
|---:|---|---|
| 1 | complete | `Core.System`, `Trace`, `Reachable`, `IsInvariant`, `Refines`; tutorials 01–02 |
| 2 | complete | `Component.product`, `Contract.product`; core imports no module/library implementation |
| 3 | complete | `ThirdParty.BinaryLatch` and `ThirdParty.Onboarding` require no core edit |
| 4 | complete | fixed-priority `fixedBaseline` and round-robin `roundRobinBaseline` inhabit `SchedulerContract` |
| 5 | complete | `SchedulerSoundness`, `configured_fixed_priority`, `fixed_priority_selects_maximal` |
| 6 | complete | `FileSystemStep`, `fileSystem_consistent`, `Examples.FileSystem`; no kernel/driver import |
| 7 | complete | optional `FileSystem.Integration` with queued driver, completion, interrupt, and wake adapters |
| 8 | complete | mutual frame theorems, `scheduling_observational_noninterference`, `joint_request_completion_invariant` |
| 9 | complete | `TaskDescription`, `PolicyState`, `Examples.Scheduling`; no kernel import |
| 10 | complete | toggle/executable traces and `invalid_scheduler_has_readable_counterexample` |
| 11 | complete | CI placeholder rejection and release-wide `rg` audit |
| 12 | complete | `Profiles.Monolithic` and `Profiles.Microkernel` use the same architecture/module APIs |
| 13 | complete | shared FIFO/semaphore contracts plus explicit `TrustAssumptions` |
| 14 | complete | `invariant_of_refinement`, storage refinement, provider substitution theorem |
| 15 | complete | typed queue/semaphore/mutex/allocator instances in `Examples.Libraries` |
| 16 | complete | five independent library umbrellas; dependency audit proves core imports none |
| 17 | complete | automation examples for composition, frames, invariants, reachability, and decidable goals |
| 18 | complete | `missingPreservation`, `vkernel_invariant_obligations`, `interactive_completion` |
| 19 | complete | proof-producing tactics, axiom audit, and `stableZeroReport` dependency list |
| 20 | complete | `interactive_priority_bound` and `interactive_completion` close all explicit subgoals |
| 21 | complete | tutorial 03 plus compiling custom referenced `ThirdParty.Onboarding` protocol/invariant |
| 22 | complete | semantic stable API reference, protocol/profile author guides, troubleshooting, `Tests.Documentation`, and CI docgen/tutorial integration |
| 23 | complete | pinned V11.3.0 configuration, feature profile/proofs, exclusions, no core modification |
| 24 | complete | specification terminology table, glossary, and `reference/terminology.md` |
| 25 | complete | partition spatial frames, `temporal_partition_contract`, and `permitted_ipc_direction` |
| 26 | complete | `bounded_fault_injection`, `faultA_contained_from_right`, explicit excluded channels |
| 27 | complete | both interference reports list scope, assumptions, channels, evidence, and unresolved obligations |

The audit does not broaden the fidelity boundary. “Complete” means the stated
initial-release criterion has direct Lean/documentation/CI evidence, not that
the framework verifies production kernels, hardware enforcement, weak memory,
DMA, or crash recovery.
