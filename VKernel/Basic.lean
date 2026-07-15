/-!
# VKernel core vocabulary

The model is intentionally independent of wall-clock time, threads, and IO.  An
RTOS execution is a sequence of pure state transitions, so it can be evaluated
by Lean and reasoned about with the same definitions.
-/

namespace VKernel

variable {Msg : Type}

abbrev TaskId := Nat
abbrev ChannelId := Nat
abbrev Tick := Nat

/-- The small instruction set understood by the kernel.  Larger services can
be compiled into sequences of these instructions. -/
inductive Action (Msg : Type) where
  | yield
  | sleep (ticks : Tick)
  | send (channel : ChannelId) (message : Msg)
  | receive (channel : ChannelId)
  deriving Repr, DecidableEq

inductive TaskStatus where
  | ready
  | sleeping (wakeAt : Tick)
  | blockedOn (channel : ChannelId)
  | finished
  deriving Repr, DecidableEq

/-- A task is a priority and a program.  Received messages are accumulated in
`inbox`; an application-specific interpreter may consume them later. -/
structure Task (Msg : Type) where
  id : TaskId
  priority : Nat
  status : TaskStatus := .ready
  program : List (Action Msg) := []
  inbox : List Msg := []
  deriving Repr, DecidableEq

/-- A bounded FIFO communication channel. -/
structure Channel (Msg : Type) where
  id : ChannelId
  capacity : Nat
  queue : List Msg := []
  deriving Repr, DecidableEq

/-- Observable events are the dynamic specification of an execution. -/
inductive Event (Msg : Type) where
  | idle
  | yielded (task : TaskId)
  | slept (task : TaskId) (wakeAt : Tick)
  | sent (task : TaskId) (channel : ChannelId) (message : Msg)
  | received (task : TaskId) (channel : ChannelId) (message : Msg)
  | blocked (task : TaskId) (channel : ChannelId)
  | channelFull (task : TaskId) (channel : ChannelId)
  | unknownChannel (task : TaskId) (channel : ChannelId)
  | completed (task : TaskId)
  deriving Repr, DecidableEq

structure State (Msg : Type) where
  now : Tick := 0
  tasks : List (Task Msg) := []
  channels : List (Channel Msg) := []
  trace : List (Event Msg) := []
  deriving Repr, DecidableEq

def State.findTask? (s : State Msg) (id : TaskId) : Option (Task Msg) :=
  s.tasks.find? (fun task => task.id = id)

def State.findChannel? (s : State Msg) (id : ChannelId) : Option (Channel Msg) :=
  s.channels.find? (fun channel => channel.id = id)

def State.updateTask (s : State Msg) (task : Task Msg) : State Msg :=
  { s with tasks := s.tasks.map fun current => if current.id = task.id then task else current }

def State.updateChannel (s : State Msg) (channel : Channel Msg) : State Msg :=
  { s with channels := s.channels.map fun current =>
      if current.id = channel.id then channel else current }

def State.emit (s : State Msg) (event : Event Msg) : State Msg :=
  { s with trace := event :: s.trace }

end VKernel
