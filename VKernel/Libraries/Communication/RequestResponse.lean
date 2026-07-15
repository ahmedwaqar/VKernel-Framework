import VKernel.Module

/-! # Request/response correlation protocol -/

namespace VKernel.Libraries.Communication

open VKernel.Module

universe u v w

variable {RequestId : Type u} {Request : Type v} {Response : Type w}

inductive RequestInput (Id : Type u) (Request : Type v) (Response : Type w) where
  | request (id : Id) (payload : Request)
  | respond (id : Id) (payload : Response)

inductive RequestOutput (Id : Type u) (Response : Type w) where
  | pending (id : Id)
  | completed (id : Id) (payload : Response)
  | unmatched (id : Id)

inductive RequestStep [DecidableEq RequestId] : List RequestId →
    RequestInput RequestId Request Response →
    List RequestId → RequestOutput RequestId Response → Prop where
  | request (pending) (id) (payload) (fresh : id ∉ pending) :
      RequestStep pending (.request id payload) (id :: pending) (.pending id)
  | respond (pending) (id) (payload) (known : id ∈ pending) :
      RequestStep pending (.respond id payload) (pending.erase id) (.completed id payload)
  | unmatched (pending) (id) (payload) (missing : id ∉ pending) :
      RequestStep pending (.respond id payload) pending (.unmatched id)

def requestResponse [DecidableEq RequestId] :
    Component (List RequestId) (RequestInput RequestId Request Response)
      (RequestOutput RequestId Response) where
  Initial state := state = []
  Step := RequestStep

end VKernel.Libraries.Communication
