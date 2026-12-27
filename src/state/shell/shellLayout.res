type state = {
  headerHeight: Reanimated.sharedValue<float>,
  footerHeight: Reanimated.sharedValue<float>,
}

let stateContext = React.createContext({
  headerHeight: Reanimated.createEmptyFloatSharedValue(),
  footerHeight: Reanimated.createEmptyFloatSharedValue(),
})

ReactState.setContextDisplayName(stateContext, "ShellLayoutContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let headerHeight = Reanimated.useSharedValue(0.)
  let footerHeight = Reanimated.useSharedValue(0.)
  let value = React.useMemo2(() => {headerHeight, footerHeight}, (headerHeight, footerHeight))
  <StateProvider value>{children->Option.getOr(React.null)}</StateProvider>
}

let \"Provider" = make
let useShellLayout = () => React.useContext(stateContext)

type headerLayout = {
  height: Reanimated.sharedValue<float>,
  onLayout: NativeEvents.layoutEvent => unit,
}

let useShellHeaderLayout = () => {
  let {headerHeight} = useShellLayout()
  let ownHeight = Reanimated.useSharedValue(0.)
  ReactNavigation.useFocusEffect(React.useCallback2(() => {
      let height = ownHeight->Reanimated.get
      if height > 0. {
        headerHeight->Reanimated.set(height)
      }
    }, (headerHeight, ownHeight)))
  let onLayout = React.useCallback2((event: NativeEvents.layoutEvent) => {
    let height = event.nativeEvent.layout.height
    ownHeight->Reanimated.set(height)
    headerHeight->Reanimated.set(height)
  }, (headerHeight, ownHeight))
  {height: ownHeight, onLayout}
}
