import VKernel.Module.Composition

/-! # Frame-condition tactics -/

namespace VKernel.Automation

open Lean Elab Tactic

macro "vkernel_left_frame" : tactic =>
  `(tactic|
    apply VKernel.Module.Component.product_left_frames <;> assumption)

macro "vkernel_right_frame" : tactic =>
  `(tactic|
    apply VKernel.Module.Component.product_right_frames <;> assumption)

end VKernel.Automation
