/-! # Abstract memory regions and spatial separation -/

namespace VKernel.Libraries.Memory

structure Region where
  base : Nat
  size : Nat
  deriving Repr, DecidableEq

def Region.endAddress (region : Region) : Nat := region.base + region.size

def Region.Disjoint (left right : Region) : Prop :=
  left.endAddress ≤ right.base ∨ right.endAddress ≤ left.base

theorem Region.disjoint_symmetric {left right : Region}
    (separate : left.Disjoint right) : right.Disjoint left :=
  separate.elim Or.inr Or.inl

end VKernel.Libraries.Memory
