import VKernel.Module.Contract

/-! # Rely/guarantee compatibility -/

namespace VKernel.Module

universe u v w

structure RelyGuarantee (State : Type u) where
  Rely : State → State → Prop
  Guarantee : State → State → Prop

namespace RelyGuarantee

def Compatible {State : Type u} (left right : RelyGuarantee State) : Prop :=
  (∀ {source target}, left.Guarantee source target → right.Rely source target) ∧
  ∀ {source target}, right.Guarantee source target → left.Rely source target

theorem joint_invariant {State : Type u} {Input : Type v} {Output : Type w}
    (component : Component State Input Output)
    (left right : RelyGuarantee State)
    (compatible : Compatible left right)
    (property : State → Prop)
    (initial : ∀ state, component.Initial state → property state)
    (leftPreserves : ∀ source target,
      property source → left.Guarantee source target → property target)
    (rightPreserves : ∀ source target,
      property source → right.Guarantee source target → property target)
    (classified : ∀ {source input target output},
      component.Step source input target output →
      left.Guarantee source target ∨ right.Guarantee source target) :
    Contract component property where
  initial := initial
  preserved source input target output sourceProperty step := by
    have _ := compatible
    cases classified step with
    | inl leftStep => exact leftPreserves source target sourceProperty leftStep
    | inr rightStep => exact rightPreserves source target sourceProperty rightStep

end RelyGuarantee
end VKernel.Module
