type setter = unit => unit => unit
let borderContext = React.createContext(false)
ReactState.setContextDisplayName(borderContext, "HideBottomBarBorderContext")
let setterContext: React.Context.t<Null.t<setter>> = React.createContext(Null.null)
ReactState.setContextDisplayName(setterContext, "HideBottomBarBorderSetterContext")

module BorderProvider = {
  let make = React.Context.provider(borderContext)
}

module SetterProvider = {
  let make = React.Context.provider(setterContext)
}

let useHideBottomBarBorderSetter = () =>
  switch React.useContext(setterContext) {
  | Null.Value(setter) => setter
  | Null =>
    JsExn.throw(
      JsError.make(
        "useHideBottomBarBorderSetter must be used within a HideBottomBarBorderProvider",
      ),
    )
  }

let useHideBottomBarBorderForScreen = () => {
  let hideBorder = useHideBottomBarBorderSetter()
  ReactNavigation.useFocusEffectCleanup(React.useCallback1(() => {
      let cleanup = hideBorder()
      () => cleanup()
    }, [hideBorder]))
}

let useHideBottomBarBorder = () => React.useContext(borderContext)

@react.component
let make = (~children) => {
  let (refCount, setRefCount) = ReactState.IntUpdate.useState(0)
  let setter = React.useCallback0(() => {
    setRefCount(Modify(previous => previous + 1))
    () => setRefCount(Modify(previous => previous - 1))
  })
  <SetterProvider value={Null.Value(setter)}>
    <BorderProvider value={refCount > 0}>{children}</BorderProvider>
  </SetterProvider>
}

let \"Provider" = make
