module State = ConvoStateTypes

@tag("type")
type groupItem =
  | @as("system-message-group") SystemMessageGroup({key: string, items: array<State.systemItem>})

@tag("type")
type item =
  | ...State.item
  | ...groupItem
  | @as("system-message-date-divider") SystemMessageDateDivider({key: string, sentAt: string})

let key = item =>
  switch item {
  | Message({key})
  | PendingMessage({key})
  | DeletedMessage({key})
  | SystemMessage({key})
  | ItemError({key})
  | SystemMessageGroup({key})
  | SystemMessageDateDivider({key}) => key
  }

let systemKey = (State.SystemMessage({key}): State.systemItem) => key
let systemSentAt = (State.SystemMessage({message}): State.systemItem) => message.sentAt
@new external date: string => Date.t = "Date"

let getSentAt = (item: State.item) =>
  switch item {
  | Message({message}) | PendingMessage({message}) => Some(message.sentAt)
  | DeletedMessage({message}) => Some(message.sentAt)
  | SystemMessage({message}) => Some(message.sentAt)
  | ItemError(_) => None
  }

let groupSystemMessages = (items: array<State.item>): array<item> => {
  let result = []
  let run: ref<array<State.systemItem>> = ref([])
  let lastSentAt = ref(None)
  let runAnchor = ref(None)
  let flush = () => {
    switch run.contents->Array.get(0) {
    | None => ()
    | Some(first) =>
      let firstSentAt = systemSentAt(first)
      let hasLargeGap = switch runAnchor.contents {
      | None => true
      | Some(anchor) =>
        date(firstSentAt)->Date.getTime - date(anchor)->Date.getTime >
          Int.toFloat(Util.\"MESSAGE_GAP_THRESHOLD_MS")
      }
      if hasLargeGap {
        result
        ->Array.push(
          SystemMessageDateDivider({
            key: `system-message-date-divider:${systemKey(first)}`,
            sentAt: firstSentAt,
          }),
        )
        ->ignore
      }
      if run.contents->Array.length < 4 {
        for item of run.contents {
          result->Array.push(item :> item)->ignore
        }
      } else {
        // Keep the first member's key stable when new system messages arrive.
        result
        ->Array.push(
          SystemMessageGroup({
            key: `system-message-group:${systemKey(first)}`,
            items: run.contents,
          }),
        )
        ->ignore
      }
      run := []
    }
  }
  for item of items {
    switch item {
    | ...State.systemItem as systemItem =>
      let day = systemSentAt(systemItem)->date->Util.localDateString
      switch run.contents->Array.get(run.contents->Array.length - 1) {
      | Some(last) if systemSentAt(last)->date->Util.localDateString !== day => flush()
      | _ => ()
      }
      if run.contents->Array.length === 0 {
        runAnchor := lastSentAt.contents
      }
      run.contents->Array.push(systemItem)->ignore
    | _ =>
      flush()
      result->Array.push(item :> item)->ignore
    }
    switch getSentAt(item) {
    | Some(sentAt) if sentAt !== "" => lastSentAt := Some(sentAt)
    | _ => ()
    }
  }
  flush()
  result
}
