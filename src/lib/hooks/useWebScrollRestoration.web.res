// The browser's own restoration conflicts with the native-stack LRU.
if BrowserNavigation.hasScrollRestoration() {
  BrowserNavigation.setManualScrollRestoration()
}

type state = {scrollYs: Map.t<string, float>, mutable focusedKey: option<string>}

let useWebScrollRestoration = () => {
  let (state, _) = React.useState((): state => {scrollYs: Map.make(), focusedKey: None})
  let navigation = ReactNavigation.useNavigation()
  React.useEffect2(() => {
    let onDispatch = () =>
      switch state.focusedKey {
      | Some(key) if key !== "" => Map.set(state.scrollYs, key, BrowserNavigation.scrollY)->ignore
      | _ => ()
      }
    ReactNavigation.addUnsafeActionListener(navigation, onDispatch)->ignore
    Some(() => ReactNavigation.removeUnsafeActionListener(navigation, onDispatch))
  }, (state, navigation))
  Some(React.useMemo1((): NavigationStack.screenListeners => {
      focus: event => {
        let scrollY =
          event.target->Option.flatMap(key => Map.get(state.scrollYs, key))->Option.getOr(0.)
        // Let evicted screens mount before restoring their offset.
        NativeView.requestAnimationFrame(() =>
          BrowserNavigation.scrollWindowXY(0., scrollY)
        )->ignore
        state.focusedKey = event.target
      },
    }, [state]))
}
