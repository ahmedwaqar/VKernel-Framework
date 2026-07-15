import VKernel.Core.Transition

/-!
# Executable presentations of transition systems

Soundness is sufficient for simulation. Completeness is an additional contract
required before finite generation is used for exhaustive exploration claims.
-/

namespace VKernel.Core

universe u v

variable {State : Type u} {Label : Type v}

/-- A finite, executable presentation that generates only specified behavior. -/
structure Generator (system : System State Label) where
  initialStates : List State
  successors : State → List (Label × State)
  initial_sound : ∀ state, state ∈ initialStates → system.Initial state
  successors_sound : ∀ source label target,
    (label, target) ∈ successors source → system.Step source label target

/-- An exhaustive presentation also generates every specified finite choice. -/
structure ExhaustiveGenerator (system : System State Label) extends Generator system where
  initial_complete : ∀ state, system.Initial state → state ∈ initialStates
  successors_complete : ∀ source label target,
    system.Step source label target → (label, target) ∈ successors source

namespace System

/-- Embed an executable partial transition function into relational semantics. -/
def ofFunction (initial : State → Prop) (next : State → Label → Option State) :
    System State Label where
  Initial := initial
  Step source label target := next source label = some target

theorem ofFunction_deterministic (initial : State → Prop)
    (next : State → Label → Option State) :
    (ofFunction initial next).Deterministic := by
  intro source label left right leftStep rightStep
  simp only [ofFunction] at leftStep rightStep
  rw [leftStep] at rightStep
  exact Option.some.inj rightStep

end System
end VKernel.Core
