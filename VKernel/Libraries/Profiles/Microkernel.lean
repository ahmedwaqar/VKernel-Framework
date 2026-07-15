import VKernel.Libraries.Profiles.Common
import VKernel.Libraries.Synchronization
import VKernel.Module

/-! # Protocol-mediated microkernel profile -/

namespace VKernel.Libraries.Profiles.Microkernel

open VKernel.Libraries.Profiles
open VKernel.Module

def nucleusAgent := agent 10 [.kernel]
def clientAgent := agent 11 [.application]
def serverAgent := agent 12 [.server]

def nucleusDomain : VKernel.Architecture.Domain AgentKind Role DomainId :=
  ⟨.nucleus, [nucleusAgent]⟩
def clientDomain : VKernel.Architecture.Domain AgentKind Role DomainId :=
  ⟨.client, [clientAgent]⟩
def serviceDomain : VKernel.Architecture.Domain AgentKind Role DomainId :=
  ⟨.service, [serverAgent]⟩

def profile : VKernel.Architecture.Profile AgentKind Role DomainId Channel where
  domains := [nucleusDomain, clientDomain, serviceDomain]
  flows := [⟨.client, .service, .request⟩, ⟨.service, .client, .reply⟩]

inductive Input where | request (payload : Nat) | reply (payload : Nat) | nucleusStep
  deriving Repr, DecidableEq

inductive Output where | sent | delivered (payload : Nat) | internal
  deriving Repr, DecidableEq

structure State where
  requestSlot : Option Nat
  replySlot : Option Nat
  nucleusState : Nat
  deriving Repr, DecidableEq

inductive Step : State → Input → State → Output → Prop where
  | request (state) (payload) (empty : state.requestSlot = none) :
      Step state (.request payload) { state with requestSlot := some payload } .sent
  | reply (state) (payload) (empty : state.replySlot = none) :
      Step state (.reply payload) { state with replySlot := some payload } .sent
  | nucleus (state) :
      Step state .nucleusStep { state with nucleusState := state.nucleusState + 1 } .internal

def component : Component State Input Output where
  Initial state := state = ⟨none, none, 0⟩
  Step := Step

theorem server_interaction_is_protocol_mediated
    {source target : State} {payload : Nat} {output : Output}
    (step : Step source (.request payload) target output) :
    target.requestSlot = some payload := by
  cases step
  rfl

def semaphoreContractReused :=
  VKernel.Libraries.Synchronization.counting_preserves_bound 4 1

end VKernel.Libraries.Profiles.Microkernel
