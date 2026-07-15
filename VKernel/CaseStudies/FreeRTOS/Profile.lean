import VKernel.CaseStudies.FreeRTOS.Config
import VKernel.CaseStudies.FreeRTOS.Task
import VKernel.CaseStudies.FreeRTOS.Authority
import VKernel.CaseStudies.FreeRTOS.Queue
import VKernel.Libraries

/-! # FreeRTOS expressiveness profile assembled from optional libraries -/

namespace VKernel.CaseStudies.FreeRTOS

abbrev Queue (Message : Type) :=
  VKernel.Libraries.Communication.boundedFIFO
    (Message := Message) initialConfig.queueCapacity

abbrev BlockingQueue (Message : Type) :=
  freeRTOSQueue (Message := Message) initialConfig.queueCapacity

abbrev BinarySemaphore :=
  VKernel.Libraries.Synchronization.binarySemaphore

abbrev CountingSemaphore :=
  VKernel.Libraries.Synchronization.countingSemaphore

abbrev Mutex (Owner : Type) [DecidableEq Owner] :=
  VKernel.Libraries.Synchronization.mutex (Owner := Owner)

abbrev Clock := VKernel.Libraries.Time.logicalClock
abbrev Timer := VKernel.Libraries.Time.timer

def schedulerConfig : VKernel.Libraries.Scheduling.FixedPriorityConfig where
  preemptive := initialConfig.preemptive
  timeSlicing := initialConfig.timeSlicing

end VKernel.CaseStudies.FreeRTOS
