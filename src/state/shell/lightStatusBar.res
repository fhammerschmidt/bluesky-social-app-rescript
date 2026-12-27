let useSetLightStatusBar = enabled => React.useEffect1(() =>
    // The web StatusBar has no stack API.
    if enabled && AppEnv.isNative {
      let entry = NativeStatusBar.pushStackEntry({barStyle: #"light-content", animated: true})
      Some(() => NativeStatusBar.popStackEntry(entry))
    } else {
      None
    }
  , [enabled])
