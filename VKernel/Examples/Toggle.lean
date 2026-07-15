import VKernel.Core

/-!
# First VKernel example: a toggle

This standalone state machine demonstrates labeled semantics, a chronological
trace, reachability, and invariant induction without any RTOS concept.
-/

namespace VKernel.Examples.Toggle

open VKernel.Core

inductive State where
  | off
  | on
  deriving Repr, DecidableEq

inductive Label where
  | toggle
  | observe
  deriving Repr, DecidableEq

inductive Step : State → Label → State → Prop where
  | toggleOff : Step .off .toggle .on
  | toggleOn : Step .on .toggle .off
  | observe (state : State) : Step state .observe state

def system : System State Label where
  Initial := fun state => state = State.off
  Step := Step

def exampleTrace : Trace system where
  start := .off
  steps := [(.toggle, .on), (.observe, .on), (.toggle, .off)]
  stop := .off
  valid := .cons .toggleOff <| .cons (.observe .on) <|
    .cons .toggleOn <| .nil State.off

def ValidState : State → Prop
  | .off | .on => True

theorem validState_invariant : IsInvariant system ValidState := by
  apply invariant_of_initial_and_step
  · intro state _
    cases state <;> trivial
  · intro source label target _ transition
    cases transition <;> trivial

example : Reachable system .on := by
  apply Reachable.step (Reachable.initial rfl)
  exact .toggleOff

example : exampleTrace.labels = [.toggle, .observe, .toggle] := by
  simp [Trace.labels, exampleTrace]

end VKernel.Examples.Toggle
