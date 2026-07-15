import VKernel.Architecture.Domain
import VKernel.Module.Isolation

/-! # Architecture profiles -/

namespace VKernel.Architecture

universe u v w x y

/-- A profile records architecture declarations and permitted channels. It does
not manufacture isolation proofs; those are separate fields in evidence. -/
structure Profile (AgentKind : Type u) (Role : Type v) (DomainId : Type w)
    (Channel : Type x) where
  domains : List (Domain AgentKind Role DomainId)
  flows : List (Module.PermittedFlow DomainId Channel)

end VKernel.Architecture
