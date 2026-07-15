import VKernel
import VKernel.Examples.Automation
import VKernel.Libraries.Scheduling
import VKernel.CaseStudies.FreeRTOS.Task
import VKernel.CaseStudies.FileSystem.InMemory
import VKernel.CaseStudies.FileSystem.Integration.Proofs
import VKernel.Libraries.Profiles.Partitioned

/-!
# Stable API axiom audit

These message guards fail when representative foundation theorems acquire an
undeclared axiom dependency.
-/

/--
info: 'VKernel.Core.invariant_of_initial_and_step' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Core.invariant_of_initial_and_step

/--
info: 'VKernel.Core.Refines.reachable' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Core.Refines.reachable

/--
info: 'VKernel.Core.System.ofFunction_deterministic' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Core.System.ofFunction_deterministic

/--
info: 'VKernel.Module.Contract.invariant' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Module.Contract.invariant

/--
info: 'VKernel.Module.invariant_of_refinement' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Module.invariant_of_refinement

/--
info: 'VKernel.Module.InstanceStore.local_state_separated' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Module.InstanceStore.local_state_separated

/--
info: 'VKernel.Module.Contract.product' depends on axioms: [propext]
-/
#guard_msgs in
#print axioms VKernel.Module.Contract.product

/--
info: 'VKernel.Module.independent_updates_commute' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Module.independent_updates_commute

/--
info: 'VKernel.Examples.Automation.stable_zero' depends on axioms: [propext]
-/
#guard_msgs in
#print axioms VKernel.Examples.Automation.stable_zero

/--
info: 'VKernel.Examples.Automation.interactive_completion' depends on axioms: [propext]
-/
#guard_msgs in
#print axioms VKernel.Examples.Automation.interactive_completion

/--
info: 'VKernel.Libraries.Scheduling.fixed_priority_selects_maximal' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Libraries.Scheduling.fixed_priority_selects_maximal

/--
info: 'VKernel.Libraries.Scheduling.scheduler_touches_only_policy_state' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Libraries.Scheduling.scheduler_touches_only_policy_state

/--
info: 'VKernel.CaseStudies.FreeRTOS.dispatch_requires_ready' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.CaseStudies.FreeRTOS.dispatch_requires_ready

/--
info: 'VKernel.CaseStudies.FileSystem.provider_step_substitutable' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.CaseStudies.FileSystem.provider_step_substitutable

/--
info: 'VKernel.CaseStudies.FileSystem.Integration.disjoint_filesystem_scheduler_updates_commute' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.CaseStudies.FileSystem.Integration.disjoint_filesystem_scheduler_updates_commute

/--
info: 'VKernel.Libraries.Profiles.Partitioned.faultA_contained_from_right' does not depend on any axioms
-/
#guard_msgs in
#print axioms VKernel.Libraries.Profiles.Partitioned.faultA_contained_from_right
