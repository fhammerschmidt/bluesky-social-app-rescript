@val external infinity: float = "Infinity"

// The newest server group includes those dropped during hydration.
let getNewestAt = groups => {
  let newestAt = ref(None)
  for group of Array.asIterable(groups) {
    let timestamp = JsDate.parse(RescriptAtproto.Notification.indexedAt(group))
    if timestamp > Option.getOr(newestAt.contents, -infinity) {
      newestAt.contents = Some(timestamp)
    }
  }
  newestAt.contents
}
