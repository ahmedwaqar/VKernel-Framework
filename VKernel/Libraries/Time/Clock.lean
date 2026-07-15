import VKernel.Module

/-! # Logical clock and timeout definitions -/

namespace VKernel.Libraries.Time

open VKernel.Module

abbrev Tick := Nat

inductive ClockInput where | advance (amount : Nat) | read
  deriving Repr, DecidableEq

inductive ClockOutput where | advanced | now (tick : Tick)
  deriving Repr, DecidableEq

def clockTransition : Tick → ClockInput → Tick × ClockOutput
  | current, .advance amount => (current + amount, .advanced)
  | current, .read => (current, .now current)

def logicalClock : Component Tick ClockInput ClockOutput where
  Initial tick := tick = 0
  Step source input target output := clockTransition source input = (target, output)

def TimedOut (started duration now : Tick) : Prop := started + duration ≤ now

theorem clock_monotone {source target : Tick} {input : ClockInput} {output : ClockOutput}
    (step : logicalClock.Step source input target output) : source ≤ target := by
  cases input <;> simp [logicalClock, clockTransition] at step
  · rw [← step.1]
    exact Nat.le_add_right source _
  · exact Nat.le_of_eq step.1

end VKernel.Libraries.Time
