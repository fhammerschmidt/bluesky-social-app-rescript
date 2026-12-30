type key = [#playSoundChat]
type setter = (key, bool) => promise<unit>

type context = {
  preferences?: Null.t<NotificationHandlerTypes.preferences>,
  setPref?: setter,
}

let context = React.createContext(({}: context))
let useBackgroundNotificationPreferences = () => React.useContext(context)

module Provider = {
  let make = React.Context.provider(context)
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let (preferences, setPreferences) = Bindings.ReactState.useDataDispatchState(
    Nullable.fromOption(Some(dict{"playSoundChat": Bindings.JsValue.toUnknown(true)})),
  )
  let native = ExpoBackgroundNotificationHandlerModule.backgroundNotificationHandler
  React.useEffect0(() => {
    let load = async () => {
      let prefs = await native.getAllPrefsAsync()
      Bindings.ReactState.dispatchValue(setPreferences)(prefs)
    }
    load()->ignore
    None
  })
  // The original production React Compiler preserves this callback across
  // preference changes; MessagesSettings uses it as a callback dependency.
  let setPref = React.useCallback1(async (key: key, value: bool) => {
    let key = (key :> string)
    // The native API supports more values than the currently exposed UI.
    switch Type.Classify.classify(value) {
    | Type.Classify.Bool(value) => await native.setBoolAsync(key, value)
    | String(value) => await native.setStringAsync(key, value)
    | _ => JsError.throwWithMessage("Invalid type for value: " ++ (Type.typeof(value) :> string))
    }
    Bindings.ReactState.dispatchUpdate(setPreferences)(prev => {
      let fields = dict{}
      Bindings.JsObject.copyOwnEnumerableTo(fields, prev)
      fields->Dict.set(key, Bindings.JsValue.toUnknown(value))
      Nullable.fromOption(Some(fields))
    })
  }, [setPreferences])
  let value = React.useMemo2(
    (): context => {preferences: ?Bindings.ReactElements.optionalNullProp(preferences), setPref},
    (preferences, setPref),
  )
  <Provider value>{children}</Provider>
}

let \"BackgroundNotificationPreferencesProvider" = make
