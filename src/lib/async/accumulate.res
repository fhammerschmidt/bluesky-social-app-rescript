type response<'a> = {cursor?: string, items: array<'a>}
type fetchFn<'a> = option<string> => promise<response<'a>>

let accumulate = async (fn: fetchFn<'a>, pageLimit) => {
  let cursor = ref(None)
  let acc = ref([])
  let i = ref(0.0)
  let pageLimit = pageLimit->Option.getOr(100.0)
  while i.contents < pageLimit {
    let res = await fn(cursor.contents)
    cursor := res.cursor
    acc := acc.contents->Array.concat(res.items)
    if !Bindings.JsValue.isTruthy(cursor.contents) {
      break
    }
    i := i.contents +. 1.0
  }
  acc.contents
}
