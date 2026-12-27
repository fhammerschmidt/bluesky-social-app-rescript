let stateContext = PreferenceBooleans.createContext(
  "KawaiiStateContext",
  PersistedStore.defaults.kawaii,
)

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useOptional(PersistedSchema.Key.kawaii)
  React.useEffect1(() => {
    if AppEnv.isWeb {
      switch Url.get(Url.params(BrowserLocation.search), "kawaii") {
      | Null.Value("true") => setValue(Some(true))
      | Null.Value("false") => setValue(Some(false))
      | _ => ()
      }
    }
    None
  }, [setValue])
  <StateProvider value>{children->Option.getOr(React.null)}</StateProvider>
}

let \"Provider" = make
let useKawaiiMode = () => React.useContext(stateContext)
