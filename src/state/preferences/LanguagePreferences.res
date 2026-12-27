type state = {
  primaryLanguage: string,
  contentLanguages: array<string>,
  postLanguage: string,
  postLanguageHistory: array<string>,
  appLanguage: string,
}

type api = {
  setPrimaryLanguage: string => unit,
  setPostLanguage: string => unit,
  setContentLanguages: array<string> => unit,
  savePostLanguageToHistory: string => unit,
  setAppLanguage: string => unit,
}

type preferenceMetadata = {appLanguage: string, contentLanguages: array<string>}
type metadata = {preferences: preferenceMetadata}

module AnalyticsContext = {
  type props = {metadata: metadata, children: React.element}
  @module("#/analytics") external make: React.component<props> = "AnalyticsContext"
}

@module("#/analytics") @scope("utils") external useMeta: metadata => metadata = "useMeta"
@module("#/state/persisted") @scope("defaults") external defaultValue: state = "languagePrefs"
@module("#/state/persisted") external get: [#languagePrefs] => state = "get"
@module("#/state/persisted") external write: ([#languagePrefs], state) => promise<unit> = "write"

@module("#/state/persisted")
external onUpdate: ([#languagePrefs], state => unit) => unit => unit = "onUpdate"

let stateContext = PreferenceBooleans.createContext("LanguagePrefsStateContext", defaultValue)

let apiContext = PreferenceBooleans.createContext(
  "LanguagePrefsApiContext",
  {
    setPrimaryLanguage: _ => (),
    setPostLanguage: _ => (),
    setContentLanguages: _ => (),
    savePostLanguageToHistory: _ => (),
    setAppLanguage: _ => (),
  },
)

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module ApiProvider = {
  let make = React.Context.provider(apiContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (state, dispatcher) = ReactState.useLazyDataDispatchState(() => get(#languagePrefs))
  let setState = ReactState.dispatchValue(dispatcher)
  let update = React.useCallback1(change => {
    let next = change(get(#languagePrefs))
    setState(next)
    write(#languagePrefs, next)->ignore
  }, [setState])
  React.useEffect1(() => Some(onUpdate(#languagePrefs, setState)), [update])
  let api = React.useMemo1(() => {
    setPrimaryLanguage: primaryLanguage => update(value => {...value, primaryLanguage}),
    setPostLanguage: postLanguage => update(value => {...value, postLanguage}),
    setContentLanguages: contentLanguages => update(value => {...value, contentLanguages}),
    savePostLanguageToHistory: postLanguage =>
      update(value => {
        let postLanguageHistory =
          [postLanguage]
          ->Array.concat(
            value.postLanguageHistory->Array.filter(previous => previous !== postLanguage),
          )
          ->Array.slice(~start=0, ~end=6)
        {...value, postLanguageHistory}
      }),
    setAppLanguage: appLanguage => update(value => {...value, appLanguage}),
  }, [update])
  let metadata = React.useMemo2(() => {
    preferences: {
      appLanguage: state.appLanguage,
      contentLanguages: state.contentLanguages,
    },
  }, (state.appLanguage, state.contentLanguages))
  let metadata = useMeta(metadata)
  // Language history changes must not invalidate the analytics metadata subtree.
  let content = React.useMemo3(() =>
    <ApiProvider value=api>
      <AnalyticsContext metadata>{children->Option.getOr(React.null)}</AnalyticsContext>
    </ApiProvider>
  , (api, metadata, children))
  <StateProvider value=state>{content}</StateProvider>
}

let \"Provider" = make
let useLanguagePrefs = () => React.useContext(stateContext)
let useLanguagePrefsApi = () => React.useContext(apiContext)
let getContentLanguages = () => get(#languagePrefs).contentLanguages

// PWI uses two-letter content language rather than the regional UI language.
let getAppLanguageAsContentLanguage = () =>
  get(#languagePrefs).appLanguage->String.split("-")->Array.getUnsafe(0)

let toPostLanguages = language => language->String.split(",")->Array.filter(code => code !== "")
let fromPostLanguages = languages => languages->Array.filter(code => code !== "")->Array.join(",")
let hasPostLanguage = (postLanguage, code) => postLanguage->toPostLanguages->Array.includes(code)
