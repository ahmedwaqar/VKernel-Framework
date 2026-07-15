# VKernel

> Documentation version: **VKernel 0.1.0**. The approved initial-release scope
> is complete. See [SPECIFICATION.md](SPECIFICATION.md), [DESIGN.md](DESIGN.md),
> and [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md).

VKernel is a Lean 4 framework for specifying RTOS kernel models and verifying
their stated properties. Kernel models are assembled from independently defined
components and protocols, then analyzed through executable scenarios and
Lean-checked proofs.

## Stable framework

`import VKernel` exposes the RTOS-independent stable foundation:

- labeled transition systems, executions, traces, and reachability;
- invariant induction, observation, refinement, and executable generators;
- minimal standalone components and interface protocols;
- contracts, typed references, composition, footprints, and isolation predicates.

Optional umbrellas do not enter the stable core:

- `VKernel.Automation` provides Lean-native proof assistance;
- `VKernel.Architecture` and `VKernel.Analysis` provide profiles and analysis;
- `VKernel.Libraries` provides communication, synchronization, logical-time,
  memory, and scheduling protocols.

See `VKernel/Examples/BoundedCounter.lean`, `BinaryLatch.lean`,
`Composition.lean`, `Automation.lean`, `Libraries.lean`, and `Scheduling.lean`.
Build all default targets with:

```sh
lake build
```

## Documentation

Start with the [installation and project setup tutorial](docs/tutorials/00-installation-and-first-proof.md),
then follow the numbered tutorials through transitions, execution, protocols,
automation, and scheduling. The principal references are:

- [stable API](docs/reference/stable-api.md) and [terminology](docs/reference/terminology.md);
- [protocol author](docs/library-authors/protocols.md),
  [library author](docs/library-authors/foundational-libraries.md), and
  [architecture-profile author](docs/library-authors/architecture-profiles.md) guides;
- [troubleshooting](docs/troubleshooting.md), [isolation](docs/concepts/isolation.md),
  and [assumptions and axioms](docs/release/assumptions-and-axioms.md);
- [FreeRTOS](docs/case-studies/freertos-v11.3.0.md),
  [filesystem](docs/case-studies/standalone-filesystem.md), and
  [architecture](docs/case-studies/architecture-profiles.md) case studies.

All tutorial behavior is backed by imported Lean modules in
`VKernel.Tests.Documentation`; declaration-level HTML is generated from Lean
docstrings in CI.

The original producer/consumer and mutex experiments remain available through
`VKernel.Legacy`; they are not part of the stable API.

## Architecture and roadmap

See [ARCHITECTURE.md](ARCHITECTURE.md) for the dependency structure and
[docs/traceability.md](docs/traceability.md) for compiling evidence against the
specification.

The initial release acceptance audit is [docs/release/acceptance.md](docs/release/acceptance.md).
