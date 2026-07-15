import VKernel.Libraries.Profiles

/-! # Structurally different architecture profiles -/

namespace VKernel.Examples.ArchitectureProfiles

open VKernel.Libraries.Profiles

example : Monolithic.profile.domains = [Monolithic.domain] := rfl

def microStart : Microkernel.State := ⟨none, none, 0⟩
def microRequested : Microkernel.State := ⟨some 42, none, 0⟩

example : Microkernel.Step microStart (.request 42) microRequested .sent := by
  apply Microkernel.Step.request
  rfl

example : microRequested.requestSlot = some 42 := by rfl

def partitionStart : Partitioned.State := ⟨0, 0, none, 0⟩
def partitionLeftChanged : Partitioned.State := ⟨5, 0, none, 0⟩

example : Partitioned.Step 2 partitionStart (.writeA 5) partitionLeftChanged .changed :=
  .writeA partitionStart 5

example : Partitioned.rightView.observe partitionLeftChanged =
    Partitioned.rightView.observe partitionStart := by rfl

def pendingIPC : Partitioned.State := ⟨0, 0, some 9, 0⟩

example : Partitioned.Step 2 partitionStart (.sendAtoB 9) pendingIPC .sent := by
  apply Partitioned.Step.send
  rfl

def afterFault : Partitioned.State := ⟨0, 0, none, 1⟩

example : Partitioned.Step 2 partitionStart .injectFaultA afterFault .faulted := by
  apply Partitioned.Step.faultA
  decide

example : Partitioned.rightView.observe afterFault =
    Partitioned.rightView.observe partitionStart := by rfl

example : VKernel.Module.TemporalIsolation Partitioned.admitted
    Partitioned.allocated Partitioned.allocationGuarantee :=
  Partitioned.temporal_partition_contract

def trusted : TrustAssumptions := ⟨true, true, true, true⟩

example : trusted.kernelEnforcesDomains = true ∧
    trusted.schedulerHonorsBudgets = true ∧ trusted.faultsAreBounded = true :=
  Partitioned.profile_claims_require_trust trusted rfl rfl rfl

/-- The same FIFO theorem is instantiated in structurally different profiles. -/
example := Monolithic.fifoContractReused
example := Partitioned.fifoContractReused

example : ¬ VKernel.Module.ObservationalNoninterference
    Negative.leaking Negative.publicView :=
  Negative.declared_partitions_do_not_imply_noninterference

end VKernel.Examples.ArchitectureProfiles
