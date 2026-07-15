import VKernel.Architecture

/-! # Shared architecture-profile vocabulary -/

namespace VKernel.Libraries.Profiles

inductive AgentKind where | executionEntity
  deriving Repr, DecidableEq

inductive Role where | application | kernel | server | interrupt
  deriving Repr, DecidableEq

inductive DomainId where | monolith | nucleus | client | service | partitionA | partitionB
  deriving Repr, DecidableEq

inductive Channel where | directCall | request | reply | ipc
  deriving Repr, DecidableEq

/-- Assumptions are visible proof inputs, not booleans silently embedded in a
profile declaration. -/
structure TrustAssumptions where
  kernelEnforcesDomains : Bool
  serversFollowProtocols : Bool
  schedulerHonorsBudgets : Bool
  faultsAreBounded : Bool
  deriving Repr, DecidableEq

def agent (identity : Nat) (roles : List Role) :
    VKernel.Architecture.Agent AgentKind Role where
  reference := ⟨identity⟩
  roles := roles

end VKernel.Libraries.Profiles
