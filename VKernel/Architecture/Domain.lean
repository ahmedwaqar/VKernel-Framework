import VKernel.Architecture.Agent

/-! # Protection-domain declarations -/

namespace VKernel.Architecture

universe u v w

structure Domain (AgentKind : Type u) (Role : Type v) (DomainId : Type w) where
  identifier : DomainId
  members : List (Agent AgentKind Role)

def Partitioned {AgentKind : Type u} {Role : Type v} {DomainId : Type w}
    (domains : List (Domain AgentKind Role DomainId)) : Prop :=
  ∀ {left right}, left ∈ domains → right ∈ domains →
    left.identifier = right.identifier ∨
    ∀ agent, agent ∈ left.members → agent ∉ right.members

end VKernel.Architecture
