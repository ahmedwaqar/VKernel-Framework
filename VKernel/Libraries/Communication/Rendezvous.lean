import VKernel.Module

/-! # Rendezvous protocol -/

namespace VKernel.Libraries.Communication

open VKernel.Module

universe u

variable {Message : Type u}

inductive RendezvousInput (Message : Type u) where
  | offer (message : Message)
  | take
  | cancel

inductive RendezvousOutput (Message : Type u) where
  | waiting | delivered (message : Message) | unavailable | cancelled

inductive RendezvousStep : Option Message → RendezvousInput Message →
    Option Message → RendezvousOutput Message → Prop where
  | offer (message) : RendezvousStep none (.offer message) (some message) .waiting
  | take (message) : RendezvousStep (some message) .take none (.delivered message)
  | unavailable : RendezvousStep none .take none .unavailable
  | cancel (pending) : RendezvousStep pending .cancel none .cancelled

def rendezvous : Component (Option Message) (RendezvousInput Message)
    (RendezvousOutput Message) where
  Initial state := state = none
  Step := RendezvousStep

end VKernel.Libraries.Communication
