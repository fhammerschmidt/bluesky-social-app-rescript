let taskName = "bluesky-trending-widget-refresh"
let configKey = "bluesky-trending-widget-background-config"

@module("#/state/session/clients")
external publicAppviewClient: unit => RescriptAtproto.Client.t = "getPublicAppviewClient"

@val @scope("JSON") external parseConfig: string => TrendingWidgetTypes.backgroundConfig = "parse"

@val @scope("JSON")
external stringifyConfig: TrendingWidgetTypes.backgroundConfig => string = "stringify"

let refresh = async () => {
  let isInstalled = await ExpoWidgetInfo.isInstalled(TrendingWidgetTypes.widgetName)
  if isInstalled {
    let storedConfig = await AsyncStorage.getItem(configKey)
    switch storedConfig {
    | Null.Value(storedConfig) if storedConfig != "" =>
      let config = parseConfig(storedConfig)
      let client = publicAppviewClient()
      let headers = FeedRequestHeaders.createBskyTopicsHeader(Some(config.interests))
      headers->Dict.set("Accept-Language", config.contentLanguages->Array.join(","))
      let data = await RescriptAtproto.Client.callWithHeaders(
        client,
        UseGetTrendsQuery.getTrends,
        {limit: UseGetTrendsQuery.\"DEFAULT_FETCH_LIMIT"},
        {headers: headers},
      )
      let trends = UseGetTrendsQuery.filterTrends(
        data.trends->Nullable.toOption->Option.getOr([]),
        config.mutedWords,
        10.0,
      )
      Snapshot.updateTrendingWidgetSnapshot(trends, config.copy, data.recIdStr)->ignore
    | _ => ()
    }
  }
}

ExpoBackgroundTask.defineTask(
  taskName,
  NativeControl.createAwaitResultGuard(
    () => refresh(),
    () => ExpoBackgroundTask.Success,
    reason => {
      TrendingWidgetTypes.logError(
        "Failed to refresh the trending widget in the background",
        {"safeMessage": reason},
      )
      ExpoBackgroundTask.Failed
    },
  ),
)

let registerTrendingWidgetBackgroundTask = async () =>
  await ExpoBackgroundTask.register(taskName, {minimumInterval: 60.0})

let unregisterTrendingWidgetBackgroundTask = async () =>
  await ExpoBackgroundTask.unregister(taskName)

let saveTrendingWidgetBackgroundConfig = async config =>
  await AsyncStorage.setItem(configKey, stringifyConfig(config))

let clearTrendingWidgetBackgroundConfig = async () => await AsyncStorage.removeItem(configKey)
