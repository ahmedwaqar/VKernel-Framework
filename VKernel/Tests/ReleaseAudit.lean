import VKernel.Tests.Documentation
import VKernel.Automation
import VKernel.Architecture
import VKernel.Analysis
import VKernel.Libraries
import VKernel.CaseStudies.FreeRTOS
import VKernel.CaseStudies.FileSystem.Integration

/-!
# Initial release integration audit

This module is the single editor-independent compilation target joining every
stable API, optional layer, case study, and documentation example.
-/

namespace VKernel.Tests.ReleaseAudit

example : VKernel.Libraries.Scheduling.SchedulerContract
    VKernel.Examples.Scheduling.tasks (.run 2)
      VKernel.Examples.Scheduling.after :=
  VKernel.Examples.Scheduling.fixedBaseline

example : VKernel.Libraries.Scheduling.SchedulerContract
    VKernel.Examples.Scheduling.tasks (.run 1)
      VKernel.Examples.Scheduling.after :=
  VKernel.Examples.Scheduling.roundRobinBaseline

example :
    VKernel.CaseStudies.FileSystem.Integration.interferenceReport.unresolved = [] := rfl

example :
    VKernel.Libraries.Profiles.Partitioned.freedomFromInterferenceReport.unresolved = [] := rfl

example : VKernel.Automation.Context.compatible
    ⟨VKernel.Automation.currentSchemaVersion, []⟩ := rfl

end VKernel.Tests.ReleaseAudit
