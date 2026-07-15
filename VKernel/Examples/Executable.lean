import VKernel.Examples.Toggle
import VKernel.Core.Executable

/-!
# An exhaustive executable presentation

This file proves both directions connecting a finite successor function to the
toggle's relational semantics.
-/

namespace VKernel.Examples.Toggle

open VKernel.Core

def successors : State → List (Label × State)
  | .off => [(.toggle, .on), (.observe, .off)]
  | .on => [(.toggle, .off), (.observe, .on)]

theorem successors_sound (source label target : _)
    (member : (label, target) ∈ successors source) : Step source label target := by
  cases source <;> simp [successors] at member
  · rcases member with member | member
    · obtain ⟨rfl, rfl⟩ := member
      exact .toggleOff
    · obtain ⟨rfl, rfl⟩ := member
      exact .observe .off
  · rcases member with member | member
    · obtain ⟨rfl, rfl⟩ := member
      exact .toggleOn
    · obtain ⟨rfl, rfl⟩ := member
      exact .observe .on

theorem successors_complete (source label target : _)
    (step : Step source label target) : (label, target) ∈ successors source := by
  cases step with
  | toggleOff => simp [successors]
  | toggleOn => simp [successors]
  | observe => cases source <;> simp [successors]

def executable : ExhaustiveGenerator system where
  initialStates := [.off]
  successors := successors
  initial_sound := by
    intro state member
    simp only [List.mem_singleton] at member
    exact member
  successors_sound := successors_sound
  initial_complete := by
    intro state initial
    simp only [system] at initial
    simp [initial]
  successors_complete := successors_complete

/-- A deterministic adapter is useful when each state/label pair has at most one
result. -/
def functionalNext : State → Label → Option State
  | .off, .toggle => some .on
  | .on, .toggle => some .off
  | state, .observe => some state

def functionalSystem : System State Label :=
  System.ofFunction (fun state => state = State.off) functionalNext

example : functionalSystem.Deterministic :=
  System.ofFunction_deterministic _ _

/-- A sound generator may intentionally omit behavior. It is valid for
simulation but cannot support an exhaustive-search claim. -/
def partialSuccessors : State → List (Label × State)
  | .off => [(.toggle, .on)]
  | .on => [(.toggle, .off)]

def simulationOnly : Generator system where
  initialStates := [.off]
  successors := partialSuccessors
  initial_sound := by
    intro state member
    simpa [system] using member
  successors_sound := by
    intro source label target member
    cases source <;> simp [partialSuccessors] at member
    · obtain ⟨rfl, rfl⟩ := member
      exact .toggleOff
    · obtain ⟨rfl, rfl⟩ := member
      exact .toggleOn

theorem simulationOnly_is_not_complete :
    ¬ ∀ source label target,
      Step source label target →
      (label, target) ∈ simulationOnly.successors source := by
  intro complete
  have generated := complete .off .observe .off (.observe .off)
  simp [simulationOnly, partialSuccessors] at generated

example : executable.successors .off =
    [(.toggle, .on), (.observe, .off)] := rfl

end VKernel.Examples.Toggle
