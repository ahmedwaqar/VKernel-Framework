/-!
# Read and write footprints

Footprints describe effects; they do not grant authority and do not by
themselves prove isolation.
-/

namespace VKernel.Module

universe u

structure Footprint (Resource : Type u) where
  reads : Resource → Prop
  writes : Resource → Prop

namespace Footprint

variable {Resource : Type u}

def Disjoint (left right : Footprint Resource) : Prop :=
  ∀ resource,
    ¬ (left.writes resource ∧
      (right.reads resource ∨ right.writes resource)) ∧
    ¬ (right.writes resource ∧
      (left.reads resource ∨ left.writes resource))

def ReadOnly (footprint : Footprint Resource) : Prop :=
  ∀ resource, ¬ footprint.writes resource

end Footprint
end VKernel.Module
