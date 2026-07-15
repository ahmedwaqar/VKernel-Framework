import VKernel.Scheduler

namespace VKernel

variable {Msg : Type}

private def wakeTask (now : Tick) (task : Task Msg) : Task Msg :=
  match task.status with
  | .sleeping wakeAt => if wakeAt ≤ now then { task with status := .ready } else task
  | _ => task

/-- Advance logical time and wake tasks whose delay has expired. -/
def tick (s : State Msg) : State Msg :=
  let now := s.now + 1
  { s with now, tasks := s.tasks.map (wakeTask now) }

/-- Resolve and validate a policy selection. -/
def selectedTask? (scheduler : Scheduler Msg) (s : State Msg) : Option (Task Msg) :=
  scheduler.select s >>= fun id =>
    s.tasks.find? fun task => task.id = id && task.isReady

/-- Compatibility entry point for the default fixed-priority policy. -/
def schedule? (s : State Msg) : Option (Task Msg) := selectedTask? fixedPriority s

private def advanceTask (task : Task Msg) : Task Msg :=
  match task.program with
  | [] => { task with status := .finished }
  | _ :: rest => { task with program := rest }

private def finishIfEmpty (task : Task Msg) : Task Msg × Bool :=
  if task.program.isEmpty then ({ task with status := .finished }, true) else (task, false)

private def storeTask (s : State Msg) (task : Task Msg) (event : Event Msg) : State Msg :=
  let (task, completed) := finishIfEmpty task
  let s := (s.updateTask task).emit event
  if completed then s.emit (.completed task.id) else s

/-- Execute one instruction for a selected task.  Send is non-blocking when a
channel is full; receive blocks and is retried when the task is woken. -/
def execute (s : State Msg) (task : Task Msg) : State Msg :=
  match task.program with
  | [] => (s.updateTask { task with status := .finished }).emit (.completed task.id)
  | action :: _ =>
    match action with
    | .yield => storeTask s (advanceTask task) (.yielded task.id)
    | .sleep ticks =>
        let task := advanceTask task
        let task := if task.program.isEmpty then task
          else { task with status := .sleeping (s.now + ticks + 1) }
        storeTask s task (.slept task.id (s.now + ticks + 1))
    | .send channelId message =>
        match s.findChannel? channelId with
        | none => storeTask s (advanceTask task) (.unknownChannel task.id channelId)
        | some channel =>
          if channel.queue.length < channel.capacity then
            let channel := { channel with queue := channel.queue ++ [message] }
            storeTask (s.updateChannel channel) (advanceTask task) (.sent task.id channelId message)
          else
            storeTask s (advanceTask task) (.channelFull task.id channelId)
    | .receive channelId =>
        match s.findChannel? channelId with
        | none => storeTask s (advanceTask task) (.unknownChannel task.id channelId)
        | some channel =>
          match channel.queue with
          | [] =>
              let task := { task with status := .blockedOn channelId }
              (s.updateTask task).emit (.blocked task.id channelId)
          | message :: rest =>
              let channel := { channel with queue := rest }
              let task := advanceTask { task with inbox := task.inbox ++ [message] }
              storeTask (s.updateChannel channel) task (.received task.id channelId message)

private def wakeReceiver (channelId : ChannelId) (task : Task Msg) : Task Msg :=
  match task.status with
  | .blockedOn id => if id = channelId then { task with status := .ready } else task
  | _ => task

/-- Wake receivers for nonempty channels. Spurious wakeups are harmless: an
empty channel simply blocks the task again. -/
def wakeReceivers (s : State Msg) : State Msg :=
  s.channels.foldl (fun state channel =>
    if channel.queue.isEmpty then state
    else { state with tasks := state.tasks.map (wakeReceiver channel.id) }) s

/-- One policy-selected scheduler quantum followed by one clock tick. -/
def stepWith (scheduler : Scheduler Msg) (s : State Msg) : State Msg :=
  let awakened := wakeReceivers s
  let result := match selectedTask? scheduler awakened with
    | none => awakened.emit .idle
    | some task => execute awakened task
  let now := s.now + 1
  { result with now, tasks := result.tasks.map (wakeTask now) }

/-- One quantum using the default fixed-priority scheduler. -/
def step (s : State Msg) : State Msg := stepWith fixedPriority s

/-- Bounded emulator parameterized by a scheduler module. -/
def runWith (scheduler : Scheduler Msg) : Nat → State Msg → State Msg
  | 0, s => s
  | fuel + 1, s => runWith scheduler fuel (stepWith scheduler s)

/-- Executable bounded emulator. The fuel makes every simulation terminate. -/
def run : Nat → State Msg → State Msg
  | fuel, s => runWith fixedPriority fuel s

end VKernel
