let choose = (key, choices) => choices->Dict.getUnsafe(key)
let dedupArray = values => values->Set.fromArray->Set.toArray

let isPlainArray = value =>
  JsObject.isArray(value) &&
  JsObject.rawArrayLength(value) === Array.length(JsObject.ownEnumerableKeys(value))

let hasObjectPrototype = value => JsObject.objectTag(value) === "[object Object]"
let undefined = JsValue.toUnknown(Nullable.undefined)

let isPlainObject = value => {
  if !hasObjectPrototype(value) {
    false
  } else {
    let ctor = JsObject.constructorOf(value)
    if ctor === undefined {
      true
    } else {
      let prototype = JsObject.get(ctor, "prototype")
      hasObjectPrototype(prototype) && JsObject.rawHasOwnProperty(prototype, "isPrototypeOf")
    }
  }
}

// Adapted from @tanstack/query-core utils.ts (with Date comparisons).
// Reuse a when deeply equal; otherwise reuse its equal children in b.
let rec replaceEqualDeep = (a, b) => {
  if a === b {
    a
  } else {
    let dates = switch JsObject.dateValue(a) {
    | JsObject.DateValue(left) =>
      switch JsObject.dateValue(b) {
      | DateValue(right) => Some(Date.getTime(left :> Date.t) === Date.getTime(right :> Date.t))
      | _ => None
      }
    | _ => None
    }
    switch dates {
    | Some(equal) => equal ? a : b
    | None =>
      let array = isPlainArray(a) && isPlainArray(b)
      if array || (isPlainObject(a) && isPlainObject(b)) {
        let (aKeys, bKeys, aSize, bSize, copy) = if array {
          ([], [], JsObject.rawArrayLength(a), JsObject.rawArrayLength(b), JsValue.toUnknown([]))
        } else {
          let aKeys = JsObject.ownEnumerableKeys(a)
          let bKeys = JsObject.ownEnumerableKeys(b)
          (aKeys, bKeys, Array.length(aKeys), Array.length(bKeys), JsValue.toUnknown(dict{}))
        }
        let equalItems = ref(0)
        for i in 0 to bSize - 1 {
          let key = array ? Int.toString(i) : bKeys->Array.getUnsafe(i)
          if (
            !array &&
            JsObject.get(a, key) === undefined &&
            JsObject.get(b, key) === undefined &&
            aKeys->Array.includes(key)
          ) {
            JsObject.setRaw(copy, key, undefined)
            equalItems.contents = equalItems.contents + 1
          } else {
            JsObject.setRaw(copy, key, replaceEqualDeep(JsObject.get(a, key), JsObject.get(b, key)))
            if (
              JsObject.get(copy, key) === JsObject.get(a, key) && JsObject.get(a, key) !== undefined
            ) {
              equalItems.contents = equalItems.contents + 1
            }
          }
        }
        if aSize === bSize && equalItems.contents === aSize {
          a
        } else {
          copy
        }
      } else {
        b
      }
    }
  }
}
