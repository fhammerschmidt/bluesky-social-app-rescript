let callOnce = () => {
  let ran = ref(false)
  cb => {
    if !ran.contents {
      ran := true
      cb()
    }
  }
}

let useCallOnce = (cb: option<unit => unit>) => {
  let ran = React.useRef(false)
  React.useCallback1((icb: option<unit => unit>) => {
    if !ran.current {
      ran.current = true
      switch icb {
      | Some(callback) if Bindings.JsValue.isTruthy(callback) =>
        callback()
        ()
      | _ =>
        switch cb {
        | Some(callback) if Bindings.JsValue.isTruthy(callback) =>
          callback()
          ()
        | _ => ()
        }
      }
    }
  }, [cb])
}
