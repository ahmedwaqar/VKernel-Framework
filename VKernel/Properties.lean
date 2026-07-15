import VKernel.Logic

namespace VKernel

variable {Msg : Type}

/-- Channel queues respect their declared bounds. -/
def CapacitySafe (s : State Msg) : Prop :=
  ∀ channel ∈ s.channels, channel.queue.length ≤ channel.capacity

/-- Task and channel identities are unambiguous. -/
def UniqueIds (s : State Msg) : Prop :=
  s.tasks.Pairwise (fun a b => a.id ≠ b.id) ∧
  s.channels.Pairwise (fun a b => a.id ≠ b.id)

/-- A reusable dynamic property: no event in the current trace satisfies `bad`. -/
def Avoids (bad : Event Msg → Bool) (s : State Msg) : Prop :=
  ∀ event ∈ s.trace, bad event = false

/-- Evaluate a bounded safety monitor after every transition. -/
def check (safe : State Msg → Bool) : Nat → State Msg → Bool
  | 0, s => safe s
  | fuel + 1, s => safe s && check safe fuel (step s)

@[simp] theorem run_zero (s : State Msg) : run 0 s = s := rfl

@[simp] theorem run_succ (fuel : Nat) (s : State Msg) :
    run (fuel + 1) s = run fuel (step s) := rfl

theorem check_implies_initial_safe {safe : State Msg → Bool} {fuel : Nat} {s : State Msg}
    (h : check safe fuel s = true) : safe s = true := by
  cases fuel <;> simp_all [check]

end VKernel
