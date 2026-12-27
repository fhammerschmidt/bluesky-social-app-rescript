type colorMode = [#system | #light | #dark]
type darkTheme = [#dim | #dark]
type state = {colorMode: colorMode, darkTheme: option<darkTheme>}
type setters = {setColorMode?: colorMode => unit, setDarkTheme?: option<darkTheme> => unit}

@module("#/state/persisted") external getColorMode: [#colorMode] => colorMode = "get"
@module("#/state/persisted") external getDarkTheme: [#darkTheme] => option<darkTheme> = "get"
@module("#/state/persisted") external writeColorMode: ([#colorMode], colorMode) => unit = "write"

@module("#/state/persisted")
external writeDarkTheme: ([#darkTheme], option<darkTheme>) => unit = "write"

@module("#/state/persisted")
external onColorMode: ([#colorMode], colorMode => unit) => unit => unit = "onUpdate"

@module("#/state/persisted")
external onDarkTheme: ([#darkTheme], option<darkTheme> => unit) => unit => unit = "onUpdate"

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
  let (colorMode, setColorMode) = ReactState.useLazyVariantState(() => getColorMode(#colorMode))
  let (darkTheme, setDarkTheme) = ReactState.useLazyOptionalVariantState(() =>
    getDarkTheme(#darkTheme)
  )
  let stateValue = React.useMemo2(() => {colorMode, darkTheme}, (colorMode, darkTheme))
  let setValue = React.useMemo0((): setters => {
    setColorMode: value => {
      setColorMode(value)
      writeColorMode(#colorMode, value)
    },
    setDarkTheme: value => {
      setDarkTheme(value)
      writeDarkTheme(#darkTheme, value)
    },
  })
  React.useEffect0(() => {
    let unsub1 = onDarkTheme(#darkTheme, setDarkTheme)
    let unsub2 = onColorMode(#colorMode, setColorMode)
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
