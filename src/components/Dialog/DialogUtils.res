let useAutoOpen = (control, showTimeout) => React.useEffect2(() => {
    switch showTimeout {
    | Some(delay) if JsValue.isTruthy(delay) =>
      let timer = Timer.setTimeout(() => DialogTypes.openControl(control), delay)
      Some(() => Timer.clearTimeout(timer))
    | _ =>
      DialogTypes.openControl(control)
      None
    }
  }, (control, showTimeout))
