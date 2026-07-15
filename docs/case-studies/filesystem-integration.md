# Filesystem integration and interference

This optional profile composes the unchanged standalone filesystem with
scheduler policy state, a queued block driver, explicit completion events, an
interrupt completion adapter, and a matching task-wakeup adapter.

The shared `Phase` is `idle`, `pending request`, or `completed request`.
`JointInvariant` requires the waiter to match every pending or completed
request. The contract proves preservation across filesystem, scheduling,
submission, driver completion, interrupt completion, wakeup, and ignored
completion transitions. A wake transition can produce `woken task` only for
the request recorded by the matching waiter.

The interference claims are deliberately scoped:

- filesystem metadata steps frame scheduler policy state;
- scheduler steps frame filesystem metadata;
- the two record updates commute;
- scheduling transitions preserve the filesystem observation;
- driver and waiter rely/guarantee contracts are compatible for the modeled
  request/completion interaction.

`interferenceReport` lists request queues, completions, and interrupts as
controlled channels. DMA, caches, weak memory, and crash behavior are excluded,
not silently treated as safe. Consequently, the report does not claim freedom
from interference outside its stated single-core, sequentially consistent
scope.

`VKernel/Examples/FileSystemIntegration.lean` executes queueing, interrupt
completion, and matching wakeup. The M7 filesystem proofs and imports are
unchanged by this integration profile.
