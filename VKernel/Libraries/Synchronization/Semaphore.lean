import VKernel.Module

/-! # Binary and counting semaphore protocols -/

namespace VKernel.Libraries.Synchronization

open VKernel.Module

inductive SemaphoreInput where | take | give
  deriving Repr, DecidableEq

inductive SemaphoreOutput where | acquired | released | unavailable | full
  deriving Repr, DecidableEq

def semaphoreTransition (capacity : Nat) :
    Nat → SemaphoreInput → Nat × SemaphoreOutput
  | count, .take => if count = 0 then (count, .unavailable) else (count - 1, .acquired)
  | count, .give => if count < capacity then (count + 1, .released) else (count, .full)

def countingSemaphore (capacity initial : Nat) :
    Component Nat SemaphoreInput SemaphoreOutput where
  Initial count := count = initial ∧ initial ≤ capacity
  Step source input target output :=
    semaphoreTransition capacity source input = (target, output)

def CountValid (capacity : Nat) (count : Nat) : Prop := count ≤ capacity

theorem counting_preserves_bound (capacity initial : Nat) :
    Contract (countingSemaphore capacity initial) (CountValid capacity) where
  initial count initialState := by
    exact initialState.1 ▸ initialState.2
  preserved source input target output valid step := by
    have targetEq : target = (semaphoreTransition capacity source input).1 :=
      congrArg Prod.fst step.symm
    subst target
    cases input <;> simp only [semaphoreTransition]
    · split
      · exact valid
      · exact Nat.le_trans (Nat.sub_le source 1) valid
    · split <;> rename_i condition
      · exact Nat.succ_le_of_lt condition
      · exact valid

def binarySemaphore (initiallyAvailable : Bool) :=
  countingSemaphore 1 (if initiallyAvailable then 1 else 0)

end VKernel.Libraries.Synchronization
