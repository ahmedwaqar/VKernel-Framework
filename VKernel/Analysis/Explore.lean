import VKernel.Core.Executable

/-! # Bounded exploration with explicit result strength -/

namespace VKernel.Analysis

universe u v

structure CandidateTrace (State : Type u) (Label : Type v) where
  start : State
  steps : List (Label × State)
  stop : State
  deriving Repr, DecidableEq

inductive ExplorationResult (State : Type u) (Label : Type v) where
  | counterexample (trace : CandidateTrace State Label)
  | noCounterexampleWithin (bound : Nat)
  | unknown (reason : String)
  deriving Repr, DecidableEq

namespace CandidateTrace

def initial {State : Type u} {Label : Type v} (state : State) :
    CandidateTrace State Label := ⟨state, [], state⟩

def extend {State : Type u} {Label : Type v}
    (trace : CandidateTrace State Label) (step : Label × State) :
    CandidateTrace State Label :=
  ⟨trace.start, trace.steps ++ [step], step.2⟩

end CandidateTrace

def expand {State : Type u} {Label : Type v}
    {system : VKernel.Core.System State Label}
    (generator : VKernel.Core.Generator system)
    (frontier : List (CandidateTrace State Label)) :
    List (CandidateTrace State Label) :=
  frontier.flatMap fun trace =>
    (generator.successors trace.stop).map trace.extend

def firstViolation {State : Type u} {Label : Type v}
    (property : State → Bool) :
    List (CandidateTrace State Label) → Option (CandidateTrace State Label)
  | [] => none
  | trace :: rest => if property trace.stop then firstViolation property rest else some trace

private def search {State : Type u} {Label : Type v}
    {system : VKernel.Core.System State Label}
    (generator : VKernel.Core.Generator system) (property : State → Bool) :
    Nat → Nat → List (CandidateTrace State Label) →
      ExplorationResult State Label
  | original, 0, frontier =>
      match firstViolation property frontier with
      | some trace => .counterexample trace
      | none => .noCounterexampleWithin original
  | original, remaining + 1, frontier =>
      match firstViolation property frontier with
      | some trace => .counterexample trace
      | none => search generator property original remaining (expand generator frontier)

/-- Exhaustive generation justifies the bounded "no counterexample" result. -/
def boundedExplore {State : Type u} {Label : Type v}
    {system : VKernel.Core.System State Label}
    (generator : VKernel.Core.ExhaustiveGenerator system)
    (property : State → Bool) (bound : Nat) : ExplorationResult State Label :=
  search generator.toGenerator property bound bound
    (generator.initialStates.map CandidateTrace.initial)

/-- With a merely sound generator, absence of a generated counterexample is
reported as `unknown`, never as evidence that the property is true. -/
def simulateCheck {State : Type u} {Label : Type v}
    {system : VKernel.Core.System State Label}
    (generator : VKernel.Core.Generator system)
    (property : State → Bool) (bound : Nat) : ExplorationResult State Label :=
  match search generator property bound bound
      (generator.initialStates.map CandidateTrace.initial) with
  | .counterexample trace => .counterexample trace
  | _ => .unknown "the successor generator is not known to be exhaustive"

end VKernel.Analysis
