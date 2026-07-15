/-! # Owned state fragments and projections -/

namespace VKernel.Module

universe u v

/-- A lawful functional lens onto a local state fragment. -/
structure Projection (Global : Type u) (Local : Type v) where
  view : Global → Local
  update : Global → Local → Global
  view_update : ∀ global fragment, view (update global fragment) = fragment
  update_view : ∀ global, update global (view global) = global
  update_update : ∀ global first second,
    update (update global first) second = update global second

namespace Projection

variable {Global : Type u} {Local : Type v}

def Frames (projection : Projection Global Local)
    (transition : Global → Global → Prop) : Prop :=
  ∀ {source target}, transition source target →
    projection.view target = projection.view source

end Projection
end VKernel.Module
