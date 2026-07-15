import VKernel.Automation
import VKernel.Analysis
import VKernel.Examples.Executable

/-! # Automation and interactive-fallback demonstrations -/

namespace VKernel.Examples.Automation

open VKernel.Core VKernel.Module VKernel.Automation

def stable : System Nat Unit where
  Initial state := state = 0
  Step source _ target := target = source

@[simp] theorem stable_initial (state : Nat) : stable.Initial state ↔ state = 0 := Iff.rfl
@[simp] theorem stable_step (source target : Nat) (label : Unit) :
    stable.Step source label target ↔ target = source := Iff.rfl

@[vkernel_invariant]
theorem stable_zero : IsInvariant stable (fun state => state = 0) := by
  vkernel_invariant

theorem automatic_initial_reachability : Reachable stable 0 := by
  have initial : stable.Initial 0 := rfl
  vkernel_reachable_initial

theorem automatic_step_reachability : Reachable stable 0 := by
  have reachable : Reachable stable 0 := automatic_initial_reachability
  have transition : stable.Step 0 () 0 := rfl
  vkernel_reachable_step

def localComponent : Component Nat Unit Unit where
  Initial state := state = 0
  Step source _ target _ := target = source

@[simp] theorem local_initial (state : Nat) :
    localComponent.Initial state ↔ state = 0 := Iff.rfl
@[simp] theorem local_step (source target : Nat) (input output : Unit) :
    localComponent.Step source input target output ↔ target = source := Iff.rfl

@[vkernel_contract]
theorem local_zero : Contract localComponent (fun state => state = 0) := by
  vkernel_contract

@[vkernel_frame]
theorem local_product_frame
    {source target : Nat × Nat} {output : Sum Unit Unit}
    (step : (localComponent.product localComponent).Step source (.inl ()) target output) :
    target.2 = source.2 := by
  vkernel_left_frame

theorem automatic_composition :
    Contract (localComponent.product localComponent)
      (fun state => state.1 = 0 ∧ state.2 = 0) := by
  vkernel_product local_zero, local_zero

/-- This value is the structured form of a preservation goal that automation
cannot invent for the model author. -/
def missingPreservation : Obligation where
  kind := .transitionPreservation
  theoremName := `requires_intermediate_lemma
  statement := "∀ source target, Even source → target = source + 2 → Even target"
  availableHypotheses := ["Even source", "target = source + 2"]

def advancesByTwo : System Nat Unit where
  Initial state := state = 0
  Step source _ target := target = source + 2

def IsEven (state : Nat) : Prop := ∃ half, state = half + half

/-- User-supplied domain lemma used after automation exposes the ordinary Lean
preservation subgoal. -/
theorem even_add_two {state : Nat} (even : IsEven state) : IsEven (state + 2) := by
  obtain ⟨half, rfl⟩ := even
  exact ⟨half + 1, by
    simp only [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm]⟩

@[vkernel_invariant]
theorem interactive_completion :
    IsInvariant advancesByTwo IsEven := by
  vkernel_invariant_obligations
  case initial state initial =>
    subst state
    exact ⟨0, rfl⟩
  case preserved source label target sourceProperty step =>
    subst target
    exact even_add_two sourceProperty

def unknownReport : ProofReport where
  goal := "all reachable states satisfy the property"
  assumptions := []
  theorems := []
  outcome := .unknown "the supplied generator is sound but not exhaustive"

def stableZeroReport : ProofReport where
  goal := "stable keeps state equal to zero"
  assumptions := []
  theorems := [`VKernel.Core.invariant_of_initial_and_step,
    `VKernel.Examples.Automation.stable_zero]
  outcome := .proved

example :
    match VKernel.Analysis.simulateCheck
      VKernel.Examples.Toggle.simulationOnly (fun _ => true) 2 with
    | .unknown _ => True
    | _ => False := by
  change True
  trivial

example :
    match VKernel.Analysis.boundedExplore
      VKernel.Examples.Toggle.executable
      (fun state => state == VKernel.Examples.Toggle.State.off) 1 with
    | .counterexample trace => trace.steps ≠ []
    | _ => False := by
  change [
    (VKernel.Examples.Toggle.Label.toggle,
      VKernel.Examples.Toggle.State.on)] ≠ []
  decide

end VKernel.Examples.Automation
