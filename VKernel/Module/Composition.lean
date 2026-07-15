import VKernel.Module.Component
import VKernel.Module.Contract

/-! # Disjoint product composition -/

namespace VKernel.Module

universe u₁ v₁ w₁ u₂ v₂ w₂

namespace Component

variable {S₁ : Type u₁} {I₁ : Type v₁} {O₁ : Type w₁}
variable {S₂ : Type u₂} {I₂ : Type v₂} {O₂ : Type w₂}

/-- Interleaving composition. Each branch can change only its own half of the
product state; shared state must instead be modeled by an explicit protocol. -/
def product (left : Component S₁ I₁ O₁) (right : Component S₂ I₂ O₂) :
    Component (S₁ × S₂) (Sum I₁ I₂) (Sum O₁ O₂) where
  Initial state := left.Initial state.1 ∧ right.Initial state.2
  Step source input target output :=
    match input, output with
    | .inl command, .inl event =>
        left.Step source.1 command target.1 event ∧ target.2 = source.2
    | .inr command, .inr event =>
        right.Step source.2 command target.2 event ∧ target.1 = source.1
    | _, _ => False

theorem product_left_frames (left : Component S₁ I₁ O₁)
    (right : Component S₂ I₂ O₂)
    {source target : S₁ × S₂} {input : I₁} {output : Sum O₁ O₂}
    (step : (left.product right).Step source (.inl input) target output) :
    target.2 = source.2 := by
  cases output <;> simp [product] at step
  exact step.2

theorem product_right_frames (left : Component S₁ I₁ O₁)
    (right : Component S₂ I₂ O₂)
    {source target : S₁ × S₂} {input : I₂} {output : Sum O₁ O₂}
    (step : (left.product right).Step source (.inr input) target output) :
    target.1 = source.1 := by
  cases output <;> simp [product] at step
  exact step.2

end Component

namespace Contract

variable {S₁ : Type u₁} {I₁ : Type v₁} {O₁ : Type w₁}
variable {S₂ : Type u₂} {I₂ : Type v₂} {O₂ : Type w₂}

theorem product {left : Component S₁ I₁ O₁} {right : Component S₂ I₂ O₂}
    {leftProperty : S₁ → Prop} {rightProperty : S₂ → Prop}
    (leftContract : Contract left leftProperty)
    (rightContract : Contract right rightProperty) :
    Contract (left.product right)
      (fun state => leftProperty state.1 ∧ rightProperty state.2) where
  initial state initial :=
    ⟨leftContract.initial state.1 initial.1,
      rightContract.initial state.2 initial.2⟩
  preserved source input target output property step := by
    cases input with
    | inl command =>
        cases output with
        | inl event =>
            change left.Step source.1 command target.1 event ∧
              target.2 = source.2 at step
            exact ⟨leftContract.preserved _ _ _ _ property.1 step.1,
              step.2 ▸ property.2⟩
        | inr _ =>
            change False at step
            exact step.elim
    | inr command =>
        cases output with
        | inl _ =>
            change False at step
            exact step.elim
        | inr event =>
            change right.Step source.2 command target.2 event ∧
              target.1 = source.1 at step
            exact ⟨step.2 ▸ property.1,
              rightContract.preserved _ _ _ _ property.2 step.1⟩

end Contract

/-- Independent deterministic updates on a product commute. -/
theorem independent_updates_commute
    (left : S₁ → S₁) (right : S₂ → S₂) (state : S₁ × S₂) :
    (fun s => (s.1, right s.2)) ((left state.1, state.2)) =
    (fun s => (left s.1, s.2)) ((state.1, right state.2)) := rfl

end VKernel.Module
