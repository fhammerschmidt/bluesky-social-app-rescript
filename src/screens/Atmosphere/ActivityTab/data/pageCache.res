// Reuse derived output only for the same raw page, selection inputs and page
// index. The stable function and WeakMap live for the component's lifetime.
type entry<'args, 'value> = {args: 'args, index: int, value: 'value}

let usePageCache = derive => {
  let (cached, _) = React.useState(() => {
    let cache = WeakMap.make()
    (page, args, index) => {
      let index = index->Option.getOr(0)
      switch WeakMap.get(cache, page) {
      | Some(entry) if entry.args === args && entry.index === index => entry.value
      | _ =>
        let value = derive(page, args, index)
        WeakMap.set(cache, page, {args, index, value})->ignore
        value
      }
    }
  })
  cached
}
