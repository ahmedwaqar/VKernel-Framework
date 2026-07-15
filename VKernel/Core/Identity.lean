/-!
# Typed identities and references

`Ref Kind` is a lightweight, phantom-typed handle. The marker type prevents
accidentally mixing references belonging to different modeled resource kinds.
-/

namespace VKernel.Core

universe u

/-- A concrete numeric handle whose phantom type records the referenced kind. -/
structure Ref (Kind : Type u) where
  value : Nat
  deriving Repr, DecidableEq, Hashable, Ord
end VKernel.Core
