// The native stack entry is pushed before the await, popped after settlement,
// and raw native failures propagate unchanged.
let makeWrapper = () =>
  NativeControl.createPreparedAwaitRecoveryWithOptions(
    promise => (
      promise,
      AppEnv.isIos && !RescriptUi.isLiquidGlass
        ? Some(NativeStatusBar.pushStackEntry({barStyle: #"light-content", animated: true}))
        : None,
    ),
    _ => None,
    (_, _) => (),
    ((promise, _)) => promise,
    (_, value) => value,
    (_, reason) => JsExn.throw(reason),
    {
      guardPreparation: false,
      onFinally: ((_, entry)) => entry->Option.forEach(NativeStatusBar.popStackEntry),
    },
  )

let useSheetWrapper = () => React.useMemo0(makeWrapper)
