type trending = {enabled: bool}
@val external dev: bool = "__DEV__"

@get @return(nullable)
external checkEmailConfirmedValue: ServiceConfig.serviceConfig => option<bool> =
  "checkEmailConfirmed"

let trendingContext = React.createContext({enabled: false})
ReactState.setContextDisplayName(trendingContext, "TrendingContext")
let checkEmailConfirmedContext = React.createContext(Null.null)

// The existing device store owns this app-specific persisted key.
@module("#/storage") @scope("device")
external cachedTrendingEnabled: array<string> => unknown = "get"

@module("#/storage") @scope("device")
external setCachedTrendingEnabled: (array<string>, bool) => unit = "set"

module TrendingProvider = {
  let make = React.Context.provider(trendingContext)
}

module CheckEmailProvider = {
  let make = React.Context.provider(checkEmailConfirmedContext)
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let {contentLanguages} = LanguagePreferences.useLanguagePrefs()
  let query = ServiceConfig.useServiceConfigQuery()
  let config = query->ReactQuery.fullDataObserved
  let isInitialLoad = query->ReactQuery.fullLoadingObserved
  let trending = React.useMemo3(() => {
    if dev {
      {enabled: true}
    } else if Array.length(contentLanguages) > 0 && !Array.includes(contentLanguages, "en") {
      // Only English during the beta period.
      {enabled: false}
    } else {
      let cachedEnabled = cachedTrendingEnabled(["trendingBetaEnabled"])
      if isInitialLoad {
        {enabled: JsValue.isTruthy(cachedEnabled)}
      } else {
        let enabled = switch config {
        | Nullable.Value(config) => JsValue.isTruthy(config.topicsEnabled)
        | _ => false
        }
        setCachedTrendingEnabled(["trendingBetaEnabled"], enabled)
        {enabled: enabled}
      }
    }
  }, (isInitialLoad, config, contentLanguages))
  // Default true while loading; the query supplies false on failure.
  let checkEmailConfirmed = switch config {
  | Nullable.Value(config) => config->checkEmailConfirmedValue->Option.getOr(true)
  | _ => true
  }
  <TrendingProvider value=trending>
    <CheckEmailProvider value={Null.make(checkEmailConfirmed)}>{children}</CheckEmailProvider>
  </TrendingProvider>
}

let \"Provider" = make
let useTrendingConfig = () => React.useContext(trendingContext)

let useCheckEmailConfirmed = () =>
  switch React.useContext(checkEmailConfirmedContext) {
  | Null.Value(value) => value
  | Null.Null =>
    JsExn.throw(JsError.make("useCheckEmailConfirmed must be used within a ServiceConfigManager"))
  }
