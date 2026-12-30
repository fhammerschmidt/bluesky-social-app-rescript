type state = {reduceMotionEnabled: bool, screenReaderEnabled: bool}
let context = React.createContext({reduceMotionEnabled: false, screenReaderEnabled: false})
ReactState.setContextDisplayName(context, "A11yContext")
let useA11y = () => React.useContext(context)

module ContextProvider = {
  let make = React.Context.provider(context)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (reduceMotionEnabled, setReduceMotionEnabled) = ReactState.useLazyBoolState(() =>
    NativeSystemUi.getIsReducedMotionEnabled()
  )
  let (screenReaderEnabled, setScreenReaderEnabled) = ReactState.useBoolState(false)
  React.useEffect0(() => {
    let motionSubscription = NativeApi.Accessibility.addReduceMotionChangedListener(enabled =>
      setReduceMotionEnabled(enabled)
    )
    let readerSubscription = NativeApi.Accessibility.addScreenReaderChangedListener(enabled =>
      setScreenReaderEnabled(enabled)
    )
    let refresh = async () => {
      let (motion, reader) = await Promise.all2((
        NativeApi.Accessibility.isReduceMotionEnabled(),
        NativeApi.Accessibility.isScreenReaderEnabled(),
      ))
      setReduceMotionEnabled(motion)
      setScreenReaderEnabled(reader)
    }
    refresh()->ignore
    Some(
      () => {
        NativeApi.Accessibility.remove(motionSubscription)
        NativeApi.Accessibility.remove(readerSubscription)
      },
    )
  })
  let ctx = React.useMemo2(() => {
    // RN Web always reports screen-reader support as true; the app uses this flag for mobile a11y.
    {reduceMotionEnabled, screenReaderEnabled: AppEnv.isWeb ? false : screenReaderEnabled}
  }, (reduceMotionEnabled, screenReaderEnabled))
  <ContextProvider value=ctx>{children->Option.getOr(ReactElements.undefined)}</ContextProvider>
}

let \"Provider" = make
