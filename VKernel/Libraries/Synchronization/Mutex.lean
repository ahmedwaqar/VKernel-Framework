import VKernel.Module

/-! # Mutex ownership protocol -/

namespace VKernel.Libraries.Synchronization

open VKernel.Module

universe u
variable {Owner : Type u}

inductive MutexInput (Owner : Type u) where
  | acquire (owner : Owner)
  | release (owner : Owner)

inductive MutexOutput where | acquired | released | busy | denied
  deriving Repr, DecidableEq

inductive MutexStep [DecidableEq Owner] : Option Owner → MutexInput Owner →
    Option Owner → MutexOutput → Prop where
  | acquire (owner) : MutexStep none (.acquire owner) (some owner) .acquired
  | busy (current requested) : MutexStep (some current) (.acquire requested)
      (some current) .busy
  | release (owner) : MutexStep (some owner) (.release owner) none .released
  | deniedNone (owner) : MutexStep none (.release owner) none .denied
  | deniedOther (current requested) (different : current ≠ requested) :
      MutexStep (some current) (.release requested) (some current) .denied

def mutex [DecidableEq Owner] :
    Component (Option Owner) (MutexInput Owner) MutexOutput where
  Initial state := state = none
  Step := MutexStep

/-- The representation permits at most one owner by construction. -/
theorem owner_unique {state : Option Owner} {left right : Owner}
    (leftOwner : state = some left) (rightOwner : state = some right) : left = right := by
  rw [leftOwner] at rightOwner
  exact Option.some.inj rightOwner

end VKernel.Libraries.Synchronization
