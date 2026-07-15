import VKernel.Module

/-!
# Third-party binary latch protocol

The namespace, commands, events, protocol, and implementations are all supplied
by the model author. The framework contains no latch-specific concept.
-/

namespace ThirdParty.BinaryLatch

open VKernel.Module

inductive Input where
  | set | clear | read
  deriving Repr, DecidableEq

inductive Output where
  | done | value (isSet : Bool)
  deriving Repr, DecidableEq

def transition : Bool → Input → Bool × Output
  | _, .set => (true, .done)
  | _, .clear => (false, .done)
  | state, .read => (state, .value state)

def protocol : Protocol Bool Input Output where
  Initial state := state = false
  Step source input target output := transition source input = (target, output)
  Accepts _ _ := True
  step_accepts _ := trivial

def direct : Implementation protocol.toComponent where
  initialStates := [false]
  execute state input := [transition state input]
  initial_sound state member := by simpa [protocol] using member
  execute_sound source input target output member := by
    have equality : (target, output) = transition source input := by
      simpa using member
    exact equality.symm

/-- A separately written implementation, deliberately expressed by cases
rather than by calling `transition`. -/
def explicitExecute : Bool → Input → List (Bool × Output)
  | _, .set => [(true, .done)]
  | _, .clear => [(false, .done)]
  | state, .read => [(state, .value state)]

def explicit : Implementation protocol.toComponent where
  initialStates := [false]
  execute := explicitExecute
  initial_sound state member := by simpa [protocol] using member
  execute_sound source input target output member := by
    have same : explicitExecute source input = [transition source input] := by
      cases input <;> rfl
    rw [same] at member
    have equality : (target, output) = transition source input := by
      simpa using member
    exact equality.symm

theorem direct_complete : direct.Complete := by
  constructor
  · intro state initial
    simpa [direct, protocol] using initial
  · intro source input target output step
    have equality : (target, output) = transition source input := step.symm
    simpa [direct] using equality

theorem explicit_complete : explicit.Complete := by
  constructor
  · intro state initial
    simpa [explicit, protocol] using initial
  · intro source input target output step
    have same : explicitExecute source input = [transition source input] := by
      cases input <;> rfl
    rw [show explicit.execute source input = explicitExecute source input from rfl, same]
    have equality : (target, output) = transition source input := step.symm
    simpa using equality

/-- A client fact is proved once from the protocol, independent of either
executable implementation. -/
theorem read_returns_current {source target : Bool} {output : Output}
    (step : protocol.Step source .read target output) :
    target = source ∧ output = .value source := by
  simpa [protocol, transition] using step.symm

end ThirdParty.BinaryLatch
