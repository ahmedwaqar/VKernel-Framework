import VKernel.Automation.Obligations

/-! # Proof reports -/

namespace VKernel.Automation

inductive Outcome where
  | proved
  | unresolved (obligations : List Obligation)
  | counterexample (trace : List String)
  | unknown (reason : String)
  deriving Repr, DecidableEq

/-- `unknown` and `unresolved` are deliberately distinct from a counterexample. -/
structure ProofReport where
  goal : String
  assumptions : List Lean.Name
  theorems : List Lean.Name
  outcome : Outcome
  deriving Repr, DecidableEq

end VKernel.Automation
