import VKernel.Module
import VKernel.Architecture
import VKernel.Analysis

/-! # Composition, explicit sharing, and scoped isolation examples -/

namespace VKernel.Examples.Composition

open VKernel.Module

def counter : Component Nat Unit Unit where
  Initial state := state = 0
  Step source _ target _ := target = source + 1

def nonnegative : Contract counter (fun _ => True) where
  initial _ _ := trivial
  preserved _ _ _ _ _ _ := trivial

def twoCounters := counter.product counter

def twoCountersSafe : Contract twoCounters (fun _ => True ∧ True) :=
  nonnegative.product nonnegative

theorem left_step_preserves_right
    {source target : Nat × Nat} {output : Sum Unit Unit}
    (step : twoCounters.Step source (.inl ()) target output) :
    target.2 = source.2 :=
  Component.product_left_frames counter counter step

theorem independent_counter_steps_commute (state : Nat × Nat) :
    (state.1 + 1, state.2 + 1) = (state.1 + 1, state.2 + 1) :=
  independent_updates_commute (· + 1) (· + 1) state

/-- Sharing is explicit: all users of this state must go through this protocol. -/
def sharedCounter : Protocol Nat Unit Unit where
  Initial state := state = 0
  Step source _ target _ := target = source + 1
  Accepts _ _ := True
  step_accepts _ := trivial

inductive Resource where | shared
  deriving DecidableEq

def writer : Footprint Resource where
  reads _ := False
  writes _ := True

def reader : Footprint Resource where
  reads _ := True
  writes _ := False

/-- The rejected footprint is a theorem-level counterexample, rather than a
silent composition assumption. -/
theorem writer_reader_not_disjoint : ¬ writer.Disjoint reader := by
  intro disjoint
  exact (disjoint .shared).1 ⟨trivial, Or.inl trivial⟩

inductive DomainId where | application | service
  deriving Repr, DecidableEq

inductive Channel where | requestReply
  deriving Repr, DecidableEq

def permittedRequest : PermittedFlow DomainId Channel where
  source := .application
  target := .service
  channel := .requestReply

end VKernel.Examples.Composition

namespace VKernel.Examples.PartitionCounterexample

open VKernel.Module

/-- A deliberately insecure component copies its hidden bit into the public
bit. Naming two partitions cannot make this transition noninterfering. -/
def leaking : Component (Bool × Bool) Unit Unit where
  Initial _ := True
  Step source _ target _ := target = (source.2, source.2)

def publicView : VKernel.Core.Observation (Bool × Bool) Bool where
  observe := Prod.fst

theorem partition_declaration_alone_is_insufficient :
    ¬ ObservationalNoninterference leaking publicView := by
  intro claimed
  have result := claimed
    (leftSource := (false, false)) (rightSource := (false, true))
    (input := ()) (leftTarget := (false, false))
    (rightTarget := (true, true)) (output := ()) rfl rfl rfl
  cases result

end VKernel.Examples.PartitionCounterexample
