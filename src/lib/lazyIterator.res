// Build a lazy structural iterator with only native Array.values/next and the
// ReScript protocol helpers. This doesn't require Iterator helper methods on RN.
type t<'a> = unit => Iterator.result<'a, unit>

let fromArray = array => {
  let iterator = array->Array.values
  () => iterator->IteratorObject.next
}

let filterMap = (source: t<'a>, mapper: 'a => option<'b>): t<'b> => {
  let rec next = () =>
    switch source() {
    | Iterator.Yield({value}) =>
      switch mapper(value) {
      | Some(value) => Iterator.value(value)
      | None => next()
      }
    | Return(_) => Iterator.done()
    }
  next
}

let flatMap = (source: t<'a>, mapper: 'a => t<'b>): t<'b> => {
  let current = ref(None)
  let rec next = () =>
    switch current.contents {
    | Some(iterator) =>
      switch iterator() {
      | Iterator.Yield({value}) => Iterator.value(value)
      | Return(_) =>
        current := None
        next()
      }
    | None =>
      switch source() {
      | Iterator.Yield({value}) =>
        current := Some(mapper(value))
        next()
      | Return(_) => Iterator.done()
      }
    }
  next
}

let concatenate = factories => fromArray(factories)->flatMap(factory => factory())
let iterable = iterator => IterableIterator.make(iterator)
