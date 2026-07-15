import VKernel

/-!
# First proof from the installation tutorial

This module is the compiling source of truth for the clean-project example.
-/

namespace VKernel.Examples.FirstProof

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
  · intro source label target _sourceSafe transition
    exact transition.2.2

end VKernel.Examples.FirstProof
