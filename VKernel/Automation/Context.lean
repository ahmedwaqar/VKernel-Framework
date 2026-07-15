import Lean

/-! # Explicit, versioned proof context -/

namespace VKernel.Automation

inductive EntryKind where
  | contract | invariant | frame | refinement | assumption
  deriving Repr, DecidableEq

structure Entry where
  declaration : Lean.Name
  kind : EntryKind
  deriving Repr, DecidableEq

structure Context where
  schemaVersion : Nat
  entries : List Entry
  deriving Repr, DecidableEq

def currentSchemaVersion : Nat := 1

def Context.compatible (context : Context) : Prop :=
  context.schemaVersion = currentSchemaVersion

def Context.add (context : Context) (entry : Entry) : Context :=
  { context with entries := entry :: context.entries }

end VKernel.Automation
