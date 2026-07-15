import VKernel.Module

/-! # Delay and timer protocols -/

namespace VKernel.Libraries.Time

open VKernel.Module

inductive TimerInput where | arm (ticks : Nat) | tick | cancel
  deriving Repr, DecidableEq

inductive TimerOutput where | armed | waiting | fired | cancelled
  deriving Repr, DecidableEq

def timerTransition : Option Nat → TimerInput → Option Nat × TimerOutput
  | _, .arm ticks => (some ticks, .armed)
  | none, .tick => (none, .waiting)
  | some 0, .tick => (none, .fired)
  | some (remaining + 1), .tick => (some remaining, .waiting)
  | _, .cancel => (none, .cancelled)

def timer : Component (Option Nat) TimerInput TimerOutput where
  Initial state := state = none
  Step source input target output := timerTransition source input = (target, output)

end VKernel.Libraries.Time
