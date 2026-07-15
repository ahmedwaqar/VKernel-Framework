import VKernel.Module

/-!
# Small proof-producing tactics

These tactics only assemble ordinary Lean theorem applications. If their
routine simplification does not close a goal, the remaining Lean goal stays
available for an interactive proof.
-/

namespace VKernel.Automation

open Lean Elab Tactic

macro "vkernel_invariant" : tactic =>
  `(tactic|
    apply VKernel.Core.invariant_of_initial_and_step <;>
      intros <;> try simp_all)

macro "vkernel_contract" : tactic =>
  `(tactic|
    constructor <;> intros <;> try simp_all)

macro "vkernel_product" : tactic =>
  `(tactic|
    exact VKernel.Module.Contract.product (by assumption) (by assumption))

syntax "vkernel_product " term ", " term : tactic
macro_rules
  | `(tactic| vkernel_product $left:term, $right:term) =>
      `(tactic| exact VKernel.Module.Contract.product $left $right)

/-- Apply invariant induction but intentionally leave model-specific
obligations as ordinary interactive Lean goals. -/
macro "vkernel_invariant_obligations" : tactic =>
  `(tactic|
    apply VKernel.Core.invariant_of_initial_and_step <;> intros)

macro "vkernel_decide" : tactic => `(tactic| decide)

macro "vkernel_reachable_initial" : tactic =>
  `(tactic| apply VKernel.Core.Reachable.initial <;> assumption)

macro "vkernel_reachable_step" : tactic =>
  `(tactic| apply VKernel.Core.Reachable.step <;> assumption)

end VKernel.Automation
