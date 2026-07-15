# Performance baselines

Baselines are diagnostic, not proof assumptions. Record wall-clock measurements
on the release machine with the pinned toolchain and dependency manifest.

Reproducible commands:

```sh
/usr/bin/time -p lake build
/usr/bin/time -p lake build VKernel.Tests.ReleaseAudit
/usr/bin/time -p lake build VKernel.Examples.Automation
```

The bounded exploration examples use bounds one and two and evaluate during
Lean elaboration. CI must complete the full build, release audit, automation
examples, and documentation integration. A material regression should be
investigated, but timing never changes the logical result: timeout or incomplete
search remains `Unknown`.

Measured 2026-07-14 on the development workspace after `lake clean`:

| Operation | Wall time |
|---|---:|
| Clean stable `lake build` | 3.68 s |
| Clean `VKernel.Tests.ReleaseAudit` | 12.04 s |
| Warm `VKernel.Tests.ReleaseAudit` | 1.12 s |
| Warm automation examples | 1.12 s |

Machine-specific CPU and filesystem differences are expected. These values are
reference observations, not CI pass/fail thresholds.
