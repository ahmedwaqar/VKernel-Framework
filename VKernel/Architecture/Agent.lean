import VKernel.Core.Identity

/-! # Architecture agents and roles -/

namespace VKernel.Architecture

universe u v

structure Agent (Kind : Type u) (Role : Type v) where
  reference : Core.Ref Kind
  roles : List Role

def HasRole {Kind : Type u} {Role : Type v}
    (agent : Agent Kind Role) (role : Role) : Prop := role ∈ agent.roles

end VKernel.Architecture
