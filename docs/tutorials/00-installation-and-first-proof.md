# Installation and first proof

Applies to **VKernel 0.1.0**.

This tutorial ends with a successful VKernel build and a Lean-checked theorem.
No prior theorem-proving experience is required, but basic familiarity with
algebraic data types and functions is helpful.

```mermaid
flowchart LR
  A[Install elan] --> B[Create or clone project]
  B --> C[Resolve Lake dependencies]
  C --> D[Import VKernel]
  D --> E[Build first proof]
```

## 1. Install and validate Lean

Install Lean through `elan`, Lean's toolchain manager. In this repository the
exact compiler is selected by `lean-toolchain`; do not substitute another Lean
version. From the repository root, run:

```sh
lake update
lake build
```

`lake update` resolves the pinned dependency graph. `lake build` checks all
default Lean modules. A successful build means Lean elaborated the definitions
and its kernel checked every theorem.

Create a Lean file that imports `VKernel`, defines a `Core.System`, and applies
`Core.invariant_of_initial_and_step`. The smallest complete example is
`VKernel/Examples/Toggle.lean`; its theorem proves an invariant from an initial
case and a transition-preservation case.

Optional APIs use separate imports: `VKernel.Automation`,
`VKernel.Architecture`, `VKernel.Analysis`, `VKernel.Libraries`, and
`VKernel.CaseStudies.FreeRTOS`. This separation keeps the trusted modeling
foundation small and prevents an RTOS profile from changing core semantics.

## 2. Create a separate project

Create a Lake project and enter it:

```sh
lake new my_rtos
cd my_rtos
```

Add VKernel as a pinned Git dependency in `lakefile.toml`:

```toml
[[require]]
name = "VKernel"
git = "https://github.com/ahmedwaqar/VKernel-Framework.git"
rev = "7f633ed9510fd3a5a4aa2b47e5d9dd74090fddbc"
```

Then run `lake update`. A release tag may replace the commit after one is
published. Pinning matters because proofs and documentation describe a specific
framework revision.

## 3. Create the first model file

Create `MyRtos/FirstProof.lean`:

```lean
import VKernel

namespace MyRtos.FirstProof

open VKernel.Core

inductive State where | safe
inductive Label where | stay

def system : System State Label where
  Initial state := state = .safe
  Step source label target :=
    source = .safe ∧ label = .stay ∧ target = .safe

theorem always_safe : IsInvariant system (· = .safe) := by
  apply invariant_of_initial_and_step
  · intro state initial
    exact initial
  · intro source label target sourceSafe transition
    exact transition.2.2

end MyRtos.FirstProof
```

Add `import MyRtos.FirstProof` to the package root module and run `lake build`.
Hover over `always_safe` in the editor: its type states that every reachable
state of `system` is safe—not merely the first simulated state.
The same source is compiled in this repository as
[`VKernel/Examples/FirstProof.lean`](../../VKernel/Examples/FirstProof.lean), so
the tutorial cannot drift from the checked API.

## 4. Understand what was proved

```mermaid
flowchart TD
  I[Initial state] -->|initial obligation| S[Safe]
  S -->|every Step preserves safety| S
  S --> R[All reachable states are safe]
```

The first proof has two obligations. The initial-state obligation excludes an
unsafe start. The preservation obligation covers every permitted transition.
If a future command is added to `Step`, Lean reopens the proof until its safety
case is handled.

## Verification contract

- **Goal:** prove that every reachable state is `safe`.
- **Boundary:** a one-state abstract machine; no scheduler or kernel is assumed.
- **Assumptions:** only the initial and step relations in the model.
- **Scenario:** the only permitted action is `stay`.
- **Theorem:** `always_safe` is derived by invariant induction.
- **Expected result:** Lean closes the theorem with no additional axioms.

If setup or proof elaboration fails, see [troubleshooting](../troubleshooting.md).
Continue with [Tutorial 1](01-transition-system.md) to model multiple states,
labels, and a concrete trace.
