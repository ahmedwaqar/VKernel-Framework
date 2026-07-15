import VKernel.Module
import VKernel.Libraries.Memory.Region

/-! # Ownership and a simple separated allocator -/

namespace VKernel.Libraries.Memory

open VKernel.Module

universe u v
variable {RegionId : Type u} {Owner : Type v}

abbrev AllocatorState (RegionId : Type u) (Owner : Type v) :=
  RegionId → Option Owner

inductive AllocatorInput (RegionId : Type u) (Owner : Type v) where
  | allocate (region : RegionId) (owner : Owner)
  | release (region : RegionId) (owner : Owner)

inductive AllocatorOutput where | allocated | released | unavailable | denied
  deriving Repr, DecidableEq

def update [DecidableEq RegionId] (state : AllocatorState RegionId Owner)
    (region : RegionId) (owner : Option Owner) : AllocatorState RegionId Owner :=
  fun current => if current = region then owner else state current

inductive AllocatorStep [DecidableEq RegionId] [DecidableEq Owner] :
    AllocatorState RegionId Owner → AllocatorInput RegionId Owner →
    AllocatorState RegionId Owner → AllocatorOutput → Prop where
  | allocate (state) (region) (owner) (free : state region = none) :
      AllocatorStep state (.allocate region owner)
        (update state region (some owner)) .allocated
  | unavailable (state) (region) (owner) (busy : state region ≠ none) :
      AllocatorStep state (.allocate region owner) state .unavailable
  | release (state) (region) (owner) (owned : state region = some owner) :
      AllocatorStep state (.release region owner) (update state region none) .released
  | denied (state) (region) (owner) (notOwned : state region ≠ some owner) :
      AllocatorStep state (.release region owner) state .denied

def empty : AllocatorState RegionId Owner := fun _ => none

def allocator [DecidableEq RegionId] [DecidableEq Owner] :
    Component (AllocatorState RegionId Owner) (AllocatorInput RegionId Owner)
      AllocatorOutput where
  Initial state := state = empty
  Step := AllocatorStep

theorem update_same [DecidableEq RegionId]
    (state : AllocatorState RegionId Owner) (region : RegionId) (owner : Option Owner) :
    update state region owner region = owner := by simp [update]

theorem update_other [DecidableEq RegionId]
    (state : AllocatorState RegionId Owner) (changed untouched : RegionId)
    (owner : Option Owner) (different : untouched ≠ changed) :
    update state changed owner untouched = state untouched := by
  simp [update, different]

theorem allocation_owner_unique (state : AllocatorState RegionId Owner)
    {region : RegionId} {left right : Owner}
    (leftOwns : state region = some left) (rightOwns : state region = some right) :
    left = right := by
  rw [leftOwns] at rightOwns
  exact Option.some.inj rightOwns

end VKernel.Libraries.Memory
