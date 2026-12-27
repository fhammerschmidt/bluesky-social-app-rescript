type colorMode = PersistedSchema.colorMode
type darkTheme = PersistedSchema.darkTheme
type state = {colorMode: colorMode, darkTheme: option<darkTheme>}
type setters = {setColorMode?: colorMode => unit, setDarkTheme?: option<darkTheme> => unit}

let stateContext = React.createContext(({colorMode: #system, darkTheme: Some(#dark)}: state))
ReactState.setContextDisplayName(stateContext, "ColorModeStateContext")
// The original unprovided setter context is an empty object, not no-op
// callbacks. Model the genuinely absent methods instead of asserting them.
let setContext = React.createContext(({}: setters))
ReactState.setContextDisplayName(setContext, "ColorModeSetContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (colorMode, setColorMode) = ReactState.useLazyVariantState(() =>
    PersistedStore.get(PersistedSchema.Key.colorMode)
  )
  let (darkTheme, setDarkTheme) = ReactState.useLazyOptionalVariantState(() =>
    PersistedStore.get(PersistedSchema.Key.darkTheme)
  )
  let stateValue = React.useMemo2(() => {colorMode, darkTheme}, (colorMode, darkTheme))
  let setValue = React.useMemo0((): setters => {
    setColorMode: value => {
      setColorMode(value)
      PersistedStore.write(PersistedSchema.Key.colorMode, value)->ignore
    },
    setDarkTheme: value => {
      setDarkTheme(value)
      PersistedStore.write(PersistedSchema.Key.darkTheme, value)->ignore
    },
  })
  React.useEffect0(() => {
    let unsub1 = PersistedStore.onUpdate(PersistedSchema.Key.darkTheme, setDarkTheme)
    let unsub2 = PersistedStore.onUpdate(PersistedSchema.Key.colorMode, setColorMode)
    Some(
      () => {
        unsub1()
        unsub2()
      },
    )
  })
  <StateProvider value=stateValue>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useThemePrefs = () => React.useContext(stateContext)
let useSetThemePrefs = () => React.useContext(setContext)
