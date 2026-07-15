# Architecture and partitioning profiles

The same VKernel core and optional libraries construct three structurally
different profiles:

- `Monolithic` places application, kernel, and service agents in one domain and
  permits direct calls;
- `Microkernel` separates nucleus, client, and server domains and permits only
  declared request/reply flows;
- `Partitioned` separates two application domains and a monitor, with one
  declared A-to-B IPC path.

Architecture declarations and proofs remain distinct. The partitioned profile
has separate theorems for left/right spatial frames, fixed logical allocation
budgets, IPC direction, capability preservation, bounded fault injection,
right-side fault containment, and a scoped observational theorem. Its
`TrustAssumptions` values become proof premises through explicit equalities;
domain enforcement, scheduler budget enforcement, and bounded faults are never
inferred from the profile diagram.

`freedomFromInterferenceReport` enumerates covered memory, IPC, scheduler, and
fault channels. DMA, cache effects, weak memory, shared devices, and crashes are
explicitly excluded. The report therefore supports only its stated two-software-
partition scope.

The negative profile deliberately copies a secret into a public observation and
proves that declared partitions do not imply noninterference. Conversely, FIFO
and semaphore contracts are reused unchanged in monolithic, microkernel, and
partitioned profiles, demonstrating that the libraries do not assume one kernel
architecture.
