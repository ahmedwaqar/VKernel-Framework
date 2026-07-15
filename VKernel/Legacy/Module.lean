/-!
# Legacy composable service modules

This is the exploratory service API retained for compatibility. New models
should use `VKernel.Module`.
-/

namespace VKernel

structure Service (Env Cmd Evt Local : Type) where
  initial : Local
  handle : Env → Cmd → Local → Local × List Evt

namespace Service

variable {Env Cmd Evt Local : Type}
variable {Cmd₁ Evt₁ Local₁ Cmd₂ Evt₂ Local₂ : Type}
variable {service : Service Env Cmd Evt Local}
variable {invariant : Env → Local → Prop}
variable {left : Service Env Cmd₁ Evt₁ Local₁}
variable {right : Service Env Cmd₂ Evt₂ Local₂}
variable {leftInv : Env → Local₁ → Prop} {rightInv : Env → Local₂ → Prop}

def run (service : Service Env Cmd Evt Local) (env : Env) :
    List Cmd → Local → Local × List Evt
  | [], state => (state, [])
  | command :: commands, state =>
      let (state, events) := service.handle env command state
      let (state, later) := run service env commands state
      (state, events ++ later)

structure Preserves (service : Service Env Cmd Evt Local)
    (invariant : Env → Local → Prop) : Prop where
  initial : ∀ env, invariant env service.initial
  handle : ∀ env command state,
    invariant env state → invariant env (service.handle env command state).1

theorem Preserves.run (lawful : service.Preserves invariant)
    (env : Env) (commands : List Cmd) (state : Local)
    (h : invariant env state) :
    invariant env (service.run env commands state).1 := by
  induction commands generalizing state with
  | nil => exact h
  | cons command commands ih =>
      simp only [Service.run]
      exact ih _ (lawful.handle env command state h)

def product (left : Service Env Cmd₁ Evt₁ Local₁)
    (right : Service Env Cmd₂ Evt₂ Local₂) :
    Service Env (Sum Cmd₁ Cmd₂) (Sum Evt₁ Evt₂) (Local₁ × Local₂) where
  initial := (left.initial, right.initial)
  handle env command state :=
    match command with
    | .inl command =>
        let (next, events) := left.handle env command state.1
        ((next, state.2), events.map Sum.inl)
    | .inr command =>
        let (next, events) := right.handle env command state.2
        ((state.1, next), events.map Sum.inr)

theorem Preserves.product
    (leftLaw : left.Preserves leftInv)
    (rightLaw : right.Preserves rightInv) :
    (left.product right).Preserves
      (fun env state => leftInv env state.1 ∧ rightInv env state.2) where
  initial env := ⟨leftLaw.initial env, rightLaw.initial env⟩
  handle env command state h := by
    cases command with
    | inl command =>
        change leftInv env (left.handle env command state.1).1 ∧ rightInv env state.2
        exact ⟨leftLaw.handle env command state.1 h.1, h.2⟩
    | inr command =>
        change leftInv env state.1 ∧ rightInv env (right.handle env command state.2).1
        exact ⟨h.1, rightLaw.handle env command state.2 h.2⟩

end Service
end VKernel
