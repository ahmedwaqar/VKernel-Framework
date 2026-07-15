import VKernel.Core.Observation
import VKernel.Module.Component
import VKernel.Module.Ownership

/-!
# Scoped isolation properties

These predicates are intentionally separate. Spatial framing, observational
noninterference, temporal isolation, authority preservation, and fault
containment are different claims with different assumptions.
-/

namespace VKernel.Module

universe u v w x

def SpatialFrame {State : Type u} {Input : Type v} {Output : Type w}
    {Local : Type x} (component : Component State Input Output)
    (projection : Projection State Local) (mayWrite : Input → Prop) : Prop :=
  ∀ {source input target output},
    component.Step source input target output → ¬ mayWrite input →
    projection.view target = projection.view source

/-- Same public observation and same input must remain indistinguishable after
one step. Multi-step claims can be obtained by induction when outputs and input
selection satisfy the corresponding policy assumptions. -/
def ObservationalNoninterference
    {State : Type u} {Input : Type v} {Output : Type w} {View : Type x}
    (component : Component State Input Output)
    (observation : Core.Observation State View) : Prop :=
  ∀ {leftSource rightSource input leftTarget rightTarget output},
    observation.observe leftSource = observation.observe rightSource →
    component.Step leftSource input leftTarget output →
    component.Step rightSource input rightTarget output →
    observation.observe leftTarget = observation.observe rightTarget

/-- A temporal-isolation claim names both the admitted demand and guaranteed
allocation; it is not inferred from spatial partitioning. -/
def TemporalIsolation {State : Type u} {Demand : Type v} {Allocation : Type w}
    (admitted : State → Demand → Prop)
    (allocated : State → Demand → Allocation)
    (guarantee : Demand → Allocation → Prop) : Prop :=
  ∀ state demand, admitted state demand → guarantee demand (allocated state demand)

def AuthorityPreservation
    {State : Type u} {Input : Type v} {Output : Type w} {Capability : Type x}
    (component : Component State Input Output)
    (authorized : State → Capability → Prop) : Prop :=
  ∀ {source input target output capability},
    component.Step source input target output →
    authorized target capability → authorized source capability

def FaultContainment
    {State : Type u} {Input : Type v} {Output : Type w} {View : Type x}
    (component : Component State Input Output)
    (isFault : Input → Prop) (outsideView : Core.Observation State View) : Prop :=
  ∀ {source input target output},
    component.Step source input target output → isFault input →
    outsideView.observe target = outsideView.observe source

/-- An explicit declaration of a permitted information-flow edge. -/
structure PermittedFlow (Domain : Type u) (Channel : Type v) where
  source : Domain
  target : Domain
  channel : Channel

end VKernel.Module
