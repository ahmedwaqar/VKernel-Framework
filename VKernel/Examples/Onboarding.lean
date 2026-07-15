import VKernel.Automation

/-!
# Clean-user onboarding acceptance example

This file defines a custom referenced protocol and proves its invariant using
the public stable/module and optional automation APIs only.
-/

namespace ThirdParty.Onboarding

open VKernel.Core VKernel.Module VKernel.Automation

inductive LatchKind

inductive Command where | set | clear
  deriving Repr, DecidableEq

inductive Event where | changed
  deriving Repr, DecidableEq

inductive Step : Bool → Command → Bool → Event → Prop where
  | set (state) : Step state .set true .changed
  | clear (state) : Step state .clear false .changed

def protocol : Protocol Bool Command Event where
  Initial state := state = false
  Step := Step
  Accepts _ _ := True
  step_accepts _ := trivial

def latchInstance : ProtocolInstance LatchKind Bool Command Event where
  reference := ⟨1⟩
  protocol := protocol

def Valid (state : Bool) : Prop := state = false ∨ state = true

@[simp] theorem every_latch_state_valid (state : Bool) : Valid state := by
  cases state <;> simp [Valid]

@[vkernel_invariant]
theorem valid_invariant : IsInvariant protocol.toComponent.system Valid := by
  vkernel_invariant

end ThirdParty.Onboarding
