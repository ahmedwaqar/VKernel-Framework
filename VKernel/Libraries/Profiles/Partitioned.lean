import VKernel.Libraries.Profiles.Common
import VKernel.Libraries.Communication
import VKernel.Module

/-! # Two-partition profile with explicit spatial, temporal, IPC, and faults -/

namespace VKernel.Libraries.Profiles.Partitioned

open VKernel.Libraries.Profiles
open VKernel.Module

def partitionAAgent := agent 20 [.application]
def partitionBAgent := agent 21 [.server]
def monitorAgent := agent 22 [.kernel]

def domainA : VKernel.Architecture.Domain AgentKind Role DomainId :=
  ⟨.partitionA, [partitionAAgent]⟩
def domainB : VKernel.Architecture.Domain AgentKind Role DomainId :=
  ⟨.partitionB, [partitionBAgent]⟩
def monitorDomain : VKernel.Architecture.Domain AgentKind Role DomainId :=
  ⟨.nucleus, [monitorAgent]⟩

def profile : VKernel.Architecture.Profile AgentKind Role DomainId Channel where
  domains := [domainA, domainB, monitorDomain]
  flows := [⟨.partitionA, .partitionB, .ipc⟩]

structure State where
  memoryA : Nat
  memoryB : Nat
  mailbox : Option Nat
  injectedFaults : Nat
  deriving Repr, DecidableEq

inductive Input where
  | writeA (value : Nat) | writeB (value : Nat)
  | sendAtoB (value : Nat) | receiveB
  | tick | injectFaultA
  deriving Repr, DecidableEq

inductive Output where | changed | sent | received (value : Nat) | empty | faulted
  deriving Repr, DecidableEq

inductive Step (faultBound : Nat) : State → Input → State → Output → Prop where
  | writeA (state) (value) :
      Step faultBound state (.writeA value) { state with memoryA := value } .changed
  | writeB (state) (value) :
      Step faultBound state (.writeB value) { state with memoryB := value } .changed
  | send (state) (value) (empty : state.mailbox = none) :
      Step faultBound state (.sendAtoB value) { state with mailbox := some value } .sent
  | receive (state) (value) (present : state.mailbox = some value) :
      Step faultBound state .receiveB { state with mailbox := none } (.received value)
  | receiveEmpty (state) (empty : state.mailbox = none) :
      Step faultBound state .receiveB state .empty
  | tick (state) : Step faultBound state .tick state .changed
  | faultA (state) (within : state.injectedFaults < faultBound) :
      Step faultBound state .injectFaultA
        { state with memoryA := 0, injectedFaults := state.injectedFaults + 1 } .faulted

def component (faultBound : Nat) : Component State Input Output where
  Initial state := state = ⟨0, 0, none, 0⟩
  Step := Step faultBound

def leftView : VKernel.Core.Observation State Nat := ⟨State.memoryA⟩
def rightView : VKernel.Core.Observation State Nat := ⟨State.memoryB⟩

theorem left_write_frames_right {bound : Nat} {source target : State}
    {value : Nat} {output : Output}
    (step : Step bound source (.writeA value) target output) :
    rightView.observe target = rightView.observe source := by
  cases step
  rfl

theorem right_write_frames_left {bound : Nat} {source target : State}
    {value : Nat} {output : Output}
    (step : Step bound source (.writeB value) target output) :
    leftView.observe target = leftView.observe source := by
  cases step
  rfl

theorem faultA_contained_from_right {bound : Nat} {source target : State}
    {output : Output} (step : Step bound source .injectFaultA target output) :
    rightView.observe target = rightView.observe source := by
  cases step
  rfl

def FaultBounded (bound : Nat) (state : State) : Prop := state.injectedFaults ≤ bound

theorem bounded_fault_injection (bound : Nat) :
    Contract (component bound) (FaultBounded bound) where
  initial state initial := by subst state; exact Nat.zero_le bound
  preserved source input target output bounded step := by
    cases step with
    | writeA => exact bounded
    | writeB => exact bounded
    | send => exact bounded
    | receive => exact bounded
    | receiveEmpty => exact bounded
    | tick => exact bounded
    | faultA within => exact Nat.succ_le_of_lt within

inductive Partition where | a | b
  deriving Repr, DecidableEq

structure Demand where
  partition : Partition
  requested : Nat

structure Allocation where
  partition : Partition
  granted : Nat

def quota : Partition → Nat | .a => 4 | .b => 6
def admitted (_state : State) (demand : Demand) : Prop :=
  demand.requested ≤ quota demand.partition
def allocated (_state : State) (demand : Demand) : Allocation :=
  ⟨demand.partition, quota demand.partition⟩
def allocationGuarantee (demand : Demand) (allocation : Allocation) : Prop :=
  allocation.partition = demand.partition ∧ demand.requested ≤ allocation.granted

theorem temporal_partition_contract :
    TemporalIsolation admitted allocated allocationGuarantee := by
  intro state demand accepted
  exact ⟨rfl, accepted⟩

inductive Principal where | partitionA | partitionB | monitor
inductive Capability where | writeA | writeB | sendIPC | receiveIPC | injectFault

def Authorized (_state : State) : Principal → Capability → Prop
  | .partitionA, .writeA | .partitionA, .sendIPC => True
  | .partitionB, .writeB | .partitionB, .receiveIPC => True
  | .monitor, _ => True
  | _, _ => False

theorem authority_preserved (bound : Nat) :
    AuthorityPreservation (component bound)
      (fun state (pair : Principal × Capability) => Authorized state pair.1 pair.2) := by
  intro source input target output capability step authority
  exact authority

theorem permitted_ipc_direction {bound : Nat} {source target : State}
    {value : Nat} {output : Output}
    (step : Step bound source (.sendAtoB value) target output) :
    target.mailbox = some value := by
  cases step
  rfl

theorem right_local_noninterference {bound : Nat}
    {leftSource rightSource leftTarget rightTarget : State}
    {value : Nat} {leftOutput rightOutput : Output}
    (same : leftView.observe leftSource = leftView.observe rightSource)
    (leftStep : Step bound leftSource (.writeB value) leftTarget leftOutput)
    (rightStep : Step bound rightSource (.writeB value) rightTarget rightOutput) :
    leftView.observe leftTarget = leftView.observe rightTarget := by
  rw [right_write_frames_left leftStep, right_write_frames_left rightStep]
  exact same

theorem profile_claims_require_trust (trust : TrustAssumptions)
    (domains : trust.kernelEnforcesDomains = true)
    (budgets : trust.schedulerHonorsBudgets = true)
    (faults : trust.faultsAreBounded = true) :
    trust.kernelEnforcesDomains = true ∧
      trust.schedulerHonorsBudgets = true ∧ trust.faultsAreBounded = true :=
  ⟨domains, budgets, faults⟩

def fifoContractReused :=
  VKernel.Libraries.Communication.fifo_preserves_capacity (Message := Nat) 1

end VKernel.Libraries.Profiles.Partitioned
