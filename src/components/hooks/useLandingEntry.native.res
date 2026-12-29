type analytics
type installMetric = {context: AppQrUrls.openType}
@module("#/analytics") external useAnalyticsBase: unit => analytics = "useAnalyticsBase"

@send
external metricInstall: (analytics, @as("appQrCard:install") _, installMetric) => unit = "metric"

@module("#/storage") @scope("device")
external isInstallLogged: array<string> => option<bool> = "get"

@module("#/storage") @scope("device")
external setInstallLogged: (array<string>, bool) => unit = "set"

let invite = () => {
  let? Some(linkingUrl) = ExpoLinking.getLinkingUrl()->Null.toOption
  if linkingUrl === "" {
    None
  } else {
    let pathname = ParseLinkingUrl.parseLinkingUrl(linkingUrl)->Url.pathname
    let? Some(result) = UrlHelpers.chatInviteCodeRegex->RegExp.exec(pathname)
    switch result->RegExp.Result.matches {
    | [Some(code)] => Some(Landing.GroupChat({uri: linkingUrl, code}))
    | _ => None
    }
  }
}

let useLandingEntry = () => {
  let (ready, setReady) = ReactState.useBoolState(false)
  let setActiveStarterPack = Landing.useSetActiveStarterPack()
  let setActiveLanding = Landing.useSetActiveLanding()
  let hasCheckedForStarterPack = UsedStarterPacks.useHasCheckedForStarterPack()
  let analytics = useAnalyticsBase()
  // Google Play retains the install referrer until sign-in; log the install only once.
  let logAppQrInstall = ReactState.useStringEffectEvent(referrer => {
    switch AppQrUrls.getAppQrInstallType(referrer) {
    | Null.Value(context) if !(isInstallLogged(["appQrCardInstallLogged"])->Option.getOr(false)) =>
      setInstallLogged(["appQrCardInstallLogged"], true)
      metricInstall(analytics, {context: context})
    | _ => ()
    }
  })
  React.useEffect4(() => {
    if ready {
      None
    } else {
      switch invite() {
      | Some(landing) =>
        ReactState.dispatchValue(setActiveLanding)(Some(landing))
        setReady(true)
        None
      // Android referral links cannot be cleared and remain readable for 90 days.
      | None if hasCheckedForStarterPack->Option.getOr(false) =>
        setReady(true)
        None
      | None =>
        let timeout = Timer.setTimeout(() => setReady(true), 500.0)
        let initialize = async () => {
          let uri = if AppEnv.isAndroid {
            try {
              switch await ExpoSwissArmy.getGooglePlayReferrerInfoAsync() {
              | Null.Value({installReferrer: ?Some(referrer)}) if referrer !== "" =>
                let uri = StarterPack.createStarterPackLinkFromAndroidReferrer(referrer)
                logAppQrInstall(referrer)
                uri
              | _ => Null.null
              }
            } catch {
            | _ => Null.null
            }
          } else {
            switch ExpoSwissArmy.getString("starterPackUri") {
            | Some(starterPackUri) if starterPackUri !== "" =>
              let uri = StarterPack.httpStarterPackUriToAtUri(Nullable.make(starterPackUri))
              ExpoSwissArmy.setValueNull("starterPackUri", Null.null)
              uri
            | _ => Null.null
            }
          }
          switch uri {
          | Null.Value(uri) if uri !== "" => setActiveStarterPack(Some({uri: uri}))
          | _ => ()
          }
          setReady(true)
        }
        initialize()->ignore
        Some(() => Timer.clearTimeout(timeout))
      }
    }
  }, (ready, setActiveStarterPack, setActiveLanding, hasCheckedForStarterPack))
  ready
}
