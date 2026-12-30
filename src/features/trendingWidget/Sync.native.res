type widgetModerationPrefs = {mutedWords: array<MutedWords.word>}

@get
external widgetModerationPrefs: FeedRequestHeaders.preferences => widgetModerationPrefs =
  "moderationPrefs"

@module("#/storage") @scope("device")
external wasInstalled: array<string> => Nullable.t<bool> = "get"

@module("#/storage") @scope("device")
external setInstalled: (array<string>, bool) => unit = "set"

let logError = (message, reason) => TrendingWidgetTypes.logError(message, {"safeMessage": reason})

@react.component
let make =
  @directive("'use no memo'") () => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let (installed, setInstalledState) = ReactState.useOptionalDispatchState()
    // Fetch independently of whether the widget is currently installed.
    let query = UseGetTrendsQuery.useGetTrendsQuery(Some({limit: 10.0, refetchOnWindowFocus: true}))
    let data = ReactQuery.fullData(query)
    let {data: preferences} = RecommendationQueries.usePreferences()
    let {contentLanguages} = LanguagePickerUi.useLanguagePrefs()
    let copy: TrendingWidgetTypes.copy = {
      emptyMessage: translate(Lingui.msgTag`No trending topics are available right now.`),
      shortTitle: translate(
        Lingui.msg({
          message: "Trending",
          comment: "Header of the small Trending Topics home screen widget, next to the Bluesky logo. Keep it short.",
        }),
      ),
      title: translate(Lingui.msgTag`Trending on Bluesky`),
    }

    React.useEffect1(() => {
      let cancelled = ref(false)
      let updateInstalledState = NativeControl.createSelectedAwaitFinallyGuard(() => Some(
        (
          {
            start: () => ExpoWidgetInfo.isInstalled(TrendingWidgetTypes.widgetName),
            onSuccess: isInstalled => {
              if !cancelled.contents {
                ReactState.dispatchValue(setInstalledState)(Some(isInstalled))
                let previouslyInstalled =
                  wasInstalled(["trendingWidgetInstalled"])->Nullable.toOption->Option.getOr(false)
                if isInstalled !== previouslyInstalled {
                  setInstalled(["trendingWidgetInstalled"], isInstalled)
                  analytics->PostUi.metricEvent(
                    isInstalled
                      ? MetricEvent.trendingWidgetInstalled
                      : MetricEvent.trendingWidgetUninstalled,
                    {},
                  )
                }
              }
            },
            onFailure: reason =>
              logError("Failed to check whether the trending widget is installed", reason),
            onFinally: () => (),
          }: NativeControl.awaitFinallySelection<bool>
        ),
      ))
      updateInstalledState()->ignore
      let subscription = NativeApi.AppState.addChangeListener(state => {
        if state === #active {
          updateInstalledState()->ignore
        }
      })
      Some(
        () => {
          cancelled := true
          subscription->NativeApi.AppState.remove
        },
      )
    }, [analytics])

    React.useEffect1(() => {
      switch installed {
      | None => ()
      | Some(isInstalled) =>
        let update = isInstalled
          ? BackgroundTask.registerTrendingWidgetBackgroundTask
          : BackgroundTask.unregisterTrendingWidgetBackgroundTask
        update()
        ->JsPromise.catchRaw(reason =>
          logError("Failed to update the trending widget background task", reason)
        )
        ->ignore
      }
      None
    }, [installed])

    React.useEffect3(() => {
      // Never refresh using a previous account's preferences.
      switch preferences {
      | None =>
        BackgroundTask.clearTrendingWidgetBackgroundConfig()
        ->JsPromise.catchRaw(reason =>
          logError("Failed to clear the trending widget background config", reason)
        )
        ->ignore
      | Some(currentPreferences) =>
        let moderationPrefs = widgetModerationPrefs(currentPreferences)
        BackgroundTask.saveTrendingWidgetBackgroundConfig({
          contentLanguages,
          interests: FeedRequestHeaders.aggregateUserInterests(preferences),
          mutedWords: moderationPrefs.mutedWords,
          copy,
        })
        ->JsPromise.catchRaw(reason =>
          logError("Failed to save the trending widget background config", reason)
        )
        ->ignore
      }
      None
    }, (copy, contentLanguages, preferences))

    React.useEffect2(() => {
      switch data {
      | None => None
      | Some(data) =>
        let sync = () =>
          NativeControl.tryCatchSync(
            () => Snapshot.updateTrendingWidgetSnapshot(data.trends, copy, data.recId),
            reason => logError("Failed to update the trending topics widget", reason),
          )
        let active = ref(NativeApi.AppState.currentState === Nullable.Value(#active))
        if !active.contents {
          sync()
        }
        let subscription = NativeApi.AppState.addChangeListener(state => {
          if active.contents && state !== #active {
            sync()
          }
          active := state === #active
        })
        Some(() => subscription->NativeApi.AppState.remove)
      }
    }, (copy, data))
    React.null
  }

let \"TrendingTopicsWidgetSync" = make
