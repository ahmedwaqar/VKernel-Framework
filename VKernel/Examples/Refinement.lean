import VKernel.Examples.Toggle
import VKernel.Core.Refinement

/-!
# Refinement example

The concrete toggle carries an implementation counter invisible to clients. Its
observable behavior forward-simulates the abstract toggle.
-/

namespace VKernel.Examples.Toggle.Refinement

open VKernel.Core

structure ConcreteState where
  mode : Toggle.State
  implementationSteps : Nat
  deriving Repr, DecidableEq

inductive ConcreteStep : ConcreteState → Toggle.Label → ConcreteState → Prop where
  | toggleOff (count : Nat) :
      ConcreteStep ⟨.off, count⟩ .toggle ⟨.on, count + 1⟩
  | toggleOn (count : Nat) :
      ConcreteStep ⟨.on, count⟩ .toggle ⟨.off, count + 1⟩
  | observe (mode : Toggle.State) (count : Nat) :
      ConcreteStep ⟨mode, count⟩ .observe ⟨mode, count + 1⟩

def concreteSystem : System ConcreteState Toggle.Label where
  Initial := fun state => state = ⟨.off, 0⟩
  Step := ConcreteStep

def refinement : Refines Toggle.system concreteSystem where
  relation abstract concrete := abstract = concrete.mode
  initial concrete initial := by
    subst concrete
    exact ⟨.off, rfl, rfl⟩
  step abstract source label target related transition := by
    cases transition with
    | toggleOff count =>
        subst abstract
        exact ⟨[(.toggle, .on)], .on,
          Execution.single .toggleOff, rfl⟩
    | toggleOn count =>
        subst abstract
        exact ⟨[(.toggle, .off)], .off,
          Execution.single .toggleOn, rfl⟩
    | observe mode count =>
        subst abstract
        exact ⟨[(.observe, mode)], mode,
          Execution.single (.observe mode), rfl⟩

def abstractObservation : Observation Toggle.State Toggle.State := ⟨id⟩
def concreteObservation : Observation ConcreteState Toggle.State := ⟨ConcreteState.mode⟩

theorem refinement_preserves_mode :
    PreservesObservation refinement abstractObservation concreteObservation := by
  intro abstract concrete related
  exact related

theorem reachable_concrete_has_abstract (state : ConcreteState)
    (reachable : Reachable concreteSystem state) :
    ∃ abstract,
      Reachable Toggle.system abstract ∧ refinement.relation abstract state :=
  refinement.reachable reachable

end VKernel.Examples.Toggle.Refinement
