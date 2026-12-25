module Ref = Bindings.ReactRef

let assignRef = (ref, value) =>
  switch ref {
  | Ref.Callback(callback) => callback(value)
  | Object(ref) if Bindings.JsValue.isTruthy(ref) =>
    ref.current = value
    None
  | _ => None
  }

/** React 19 merged ref callback, preserving cleanup order and native iteration.
 * Inspired by https://github.com/gregberge/react-merge-refs. */
let mergeRefs = (refs: array<Ref.t<'a>>) =>
  value => {
    let cleanups = []
    for ref of refs {
      let cleanup = assignRef(ref, value)
      cleanups->Array.push(
        switch cleanup {
        | Some(cleanup) if typeof(cleanup) == #function => cleanup
        | _ => () => assignRef(ref, Nullable.null)->ignore
        },
      )
    }
    Some(
      () => {
        for cleanup of cleanups {
          cleanup()
        }
      },
    )
  }
