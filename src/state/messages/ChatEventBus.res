type t

@tag("type")
type event =
  | @as("gap") Gap({})
  | @as("logs") Logs({logs: array<unknown>})
  | @as("connect") Connect({})
  | @as("error") Error({error: unknown})

type subscription = {convoId: option<string>}
@module("#/state/messages/events") external useMessagesEventBus: unit => t = "useMessagesEventBus"
@send external on: (t, event => unit, subscription) => unit => unit = "on"
