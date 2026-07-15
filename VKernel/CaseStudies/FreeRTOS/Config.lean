/-! # Pinned FreeRTOS case-study configuration -/

namespace VKernel.CaseStudies.FreeRTOS

def kernelRelease : String := "FreeRTOS-Kernel V11.3.0"

structure Config where
  singleCore : Bool
  preemptive : Bool
  timeSlicing : Bool
  maxPriorities : Nat
  queueCapacity : Nat
  dynamicAllocation : Bool
  staticAllocation : Bool
  deriving Repr, DecidableEq

def initialConfig : Config where
  singleCore := true
  preemptive := true
  timeSlicing := true
  maxPriorities := 8
  queueCapacity := 4
  dynamicAllocation := true
  staticAllocation := true

/-- Explicitly excluded from this profile rather than silently assumed safe. -/
def excludedFeatures : List String :=
  ["SMP/AMP", "weak memory", "DMA", "cache coherence effects",
   "crash recovery", "production C refinement"]

end VKernel.CaseStudies.FreeRTOS
