type errorCode =
  | @as("unknown") Unknown
  | @as("initFailed") InitFailed
  | @as("pollFailed") PollFailed

type busError = {
  code: errorCode,
  @as("exception") exception_: JsPromise.reason,
  retry: unit => unit,
}

@tag("type")
type event =
  | @as("gap") Gap({})
  | @as("logs") Logs({logs: array<unknown>})
  | @as("connect") Connect({})
  | @as("error") Error({error: busError})

type subscription = {convoId: option<string>}

type t = {
  updateClient: RescriptAtproto.Client.t => unit,
  requestPollInterval: float => unit => unit,
  getLatestRev: unit => option<string>,
  on: (event => unit, subscription) => unit => unit,
  background: unit => unit,
  suspend: unit => unit,
  resume: unit => unit,
}

let on = (bus: t, callback, options) => bus.on(callback, options)
let context = React.createContext(Null.null)
ReactState.setContextDisplayName(context, "MessagesEventBusContext")

let useMessagesEventBus = (): t =>
  switch React.useContext(context) {
  | Null.Value(bus) => bus
  | Null.Null =>
    JsError.throwWithMessage("useMessagesEventBus must be used within a MessagesEventBusProvider")
  }

module Provider = {
  let make = React.Context.provider(context)
}

type status =
  | @as("initializing") Initializing
  | @as("ready") Ready
  | @as("error") Failed
  | @as("backgrounded") Backgrounded
  | @as("suspended") Suspended

@tag("event")
type action =
  | @as("ready") ReadyAction({})
  | @as("background") Background({})
  | @as("suspend") Suspend({})
  | @as("resume") Resume({})
  | @as("error") Failure({payload: busError})
  | @as("updatePoll") UpdatePoll({})

@get external actionName: action => string = "event"

// Preserve the original TypeScript enum exports, whose values are strings.
let \"MessagesEventBusStatus" = {
  "Initializing": Initializing,
  "Ready": Ready,
  "Error": Failed,
  "Backgrounded": Backgrounded,
  "Suspended": Suspended,
}

let \"MessagesEventBusDispatchEvent" = {
  "Ready": "ready",
  "Error": "error",
  "Background": "background",
  "Suspend": "suspend",
  "Resume": "resume",
  "UpdatePoll": "updatePoll",
}

let \"MessagesEventBusErrorCode" = {
  "Unknown": Unknown,
  "InitFailed": InitFailed,
  "PollFailed": PollFailed,
}
