type rec item = {@as("type") kind: string, key: string, items?: array<item>, sentAt?: string}
type message = {sentAt: string}
@get external message: item => message = "message"
@get_index external at: (array<item>, int) => item = ""
@new external date: string => Date.t = "Date"

let getSentAt = item =>
  switch item.kind {
  | "message" | "pending-message" | "deleted-message" | "system-message" =>
    Null.make((item->message).sentAt)
  | _ => Null.null
  }

let groupSystemMessages = items => {
  let result = []
  let run = ref([])
  let lastSentAt = ref(Null.null)
  let runAnchor = ref(Null.null)
  let flush = () => {
    if run.contents->Array.length > 0 {
      let first = run.contents->at(0)
      let firstSentAt = (first->message).sentAt
      let hasLargeGap = switch runAnchor.contents {
      | Null.Null => true
      | Null.Value(anchor) =>
        date(firstSentAt)->Date.getTime -. date(anchor)->Date.getTime >
          Int.toFloat(Util.\"MESSAGE_GAP_THRESHOLD_MS")
      }
      if hasLargeGap {
        result
        ->Array.push({
          kind: "system-message-date-divider",
          key: `system-message-date-divider:${first.key}`,
          sentAt: firstSentAt,
        })
        ->ignore
      }
      if run.contents->Array.length < 4 {
        run.contents->Array.forEach(item => result->Array.push(item)->ignore)
      } else {
        // Keep the first member's key stable when new system messages arrive.
        result
        ->Array.push({
          kind: "system-message-group",
          key: `system-message-group:${first.key}`,
          items: run.contents,
        })
        ->ignore
      }
      run := []
    }
  }
  let iterator = items->Array.values
  let rec visit = () =>
    switch iterator->IteratorObject.next {
    | Iterator.Return(_) => ()
    | Iterator.Yield({value: item}) =>
      if item.kind == "system-message" {
        let day = (item->message).sentAt->date->Util.localDateString
        let lastDay = if run.contents->Array.length > 0 {
          let last = run.contents->at(run.contents->Array.length - 1)
          Null.make((last->message).sentAt->date->Util.localDateString)
        } else {
          Null.null
        }
        switch lastDay {
        | Null.Value(lastDay) if lastDay != day => flush()
        | _ => ()
        }
        if run.contents->Array.length == 0 {
          runAnchor := lastSentAt.contents
        }
        run.contents->Array.push(item)->ignore
      } else {
        flush()
        result->Array.push(item)->ignore
      }
      let sentAt = getSentAt(item)
      if Bindings.JsValue.isTruthy(sentAt) {
        lastSentAt := sentAt
      }
      visit()
    }
  visit()
  flush()
  result
}
