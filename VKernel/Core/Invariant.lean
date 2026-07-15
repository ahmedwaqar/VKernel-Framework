import VKernel.Core.Reachability

/-!
# Inductive invariants
-/

namespace VKernel.Core

universe u v

variable {State : Type u} {Label : Type v}

def IsInvariant (system : System State Label) (property : State → Prop) : Prop :=
  ∀ state, Reachable system state → property state

/-- The standard invariant-induction rule for labeled transition systems. -/
theorem invariant_of_initial_and_step (system : System State Label)
    (property : State → Prop)
    (initial : ∀ state, system.Initial state → property state)
    (preserved : ∀ source label target,
      property source → system.Step source label target → property target) :
    IsInvariant system property := by
  intro target reachable
  obtain ⟨start, steps, startInitial, execution⟩ := reachable
  have executionPreserves : ∀ {source suffix result},
      Execution system source suffix result → property source → property result := by
    intro source suffix result finite sourceProperty
    induction finite with
    | nil => exact sourceProperty
    | cons transition _ ih =>
        exact ih (preserved _ _ _ sourceProperty transition)
  exact executionPreserves execution (initial start startInitial)

end VKernel.Core
