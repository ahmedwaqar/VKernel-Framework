import Lean

/-! # Structured unresolved obligations -/

namespace VKernel.Automation

inductive ObligationKind where
  | initialInvariant
  | transitionPreservation
  | environmentalAssumption
  | ownership
  | disjointness
  | timing
  | fairness
  | faultModel
  | refinementRelation
  | observationMapping
  deriving Repr, DecidableEq

structure Obligation where
  kind : ObligationKind
  theoremName : Lean.Name
  statement : String
  availableHypotheses : List String := []
  selectedDeclarations : List Lean.Name := []
  deriving Repr, DecidableEq

end VKernel.Automation
