module Sdk = Bindings.BskyLiveEvents
module Query = Bindings.ReactQuery

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"

@module("#/state/queries/preferences")
external preferencesQueryKey: Query.queryKey = "preferencesQueryKey"

@module("#/env") external isWeb: bool = "IS_WEB"

type logger
@get external logger: PostUi.analytics => logger = "logger"
type actionDetails = {action: Sdk.action}
@send external logError: (logger, string, actionDetails) => unit = "error"

type window
@val external window: window = "window"

@set
external setDebugUpdate: (window, Sdk.action => promise<unit>) => unit =
  "__updateLiveEventPreferences"

let useWebOnlyDebugLiveEventPreferences = () => {
  let queryClient = Query.useQueryClient()
  let pdsClient = usePdsClient()
  React.useEffect2(() => {
    if LiveEventContextUi.isDev && isWeb && Type.typeof(window) != #undefined {
      window->setDebugUpdate(async action => {
        await pdsClient->RescriptAtproto.Client.call(Sdk.updateLiveEventPreferences, action)
        let _ = await queryClient->Query.invalidateKey({queryKey: preferencesQueryKey})
      })
    }
    None
  }, (pdsClient, queryClient))
}

// The query result is an open JS object, including its methods and metadata.
// Copy its enumerable fields and only replace the data projection.
external queryView: LiveEventContextUi.query => dict<unknown> = "%identity"
external closeQuery: dict<unknown> => LiveEventContextUi.eventPrefsQuery = "%identity"

let useLiveEventPreferences = () => {
  let query = LiveEventContextUi.usePreferencesQuery()
  useWebOnlyDebugLiveEventPreferences()
  let defaultPrefs = (): Sdk.preferences => {hideAllFeeds: false, hiddenFeedIds: []}
  let data = switch query.data {
  | Nullable.Value(prefs) =>
    switch prefs.liveEventPreferences {
    | Nullable.Value(data) if Bindings.JsValue.isTruthy(data) => data
    | _ => defaultPrefs()
    }
  | _ => defaultPrefs()
  }
  closeQuery(dict{...queryView(query), "data": Bindings.JsValue.toUnknown(data)})
}

type success = {undoAction: Null.t<Sdk.action>}

type updateOptions = {
  feed?: LiveEventTypes.feed,
  metricContext: LiveEventTypes.metricContext,
  onUpdateSuccess?: success => unit,
}

@get external onUpdateSuccess: updateOptions => Nullable.t<success => unit> = "onUpdateSuccess"

// Extra __canUndo belongs to this controller, not the SDK action contract.
// The SDK receives the exact original object, including that flag.
@get external canUndoFlag: Sdk.action => option<bool> = "__canUndo"

@obj
external feedUndo: (
  ~\"type": [#hideFeed | #unhideFeed],
  ~id: string,
  ~__canUndo: bool,
) => Sdk.action = ""

@obj external toggleUndo: (~\"type": [#toggleHideAllFeeds], ~__canUndo: bool) => Sdk.action = ""

let useUpdateLiveEventPreferences = (props: updateOptions) => {
  let ax = PostUi.useAnalytics()
  let queryClient = Query.useQueryClient()
  let pdsClient = usePdsClient()
  Query.useVariableMutation({
    onSettled: (data, error, variables) => {
      // Only a first mutation can be undone; the undo action carries the
      // private flag so its completion doesn't offer another undo.
      let canUndo = variables->canUndoFlag->Option.isNone
      let undoAction = switch Sdk.kind(variables) {
      | "hideFeed" =>
        feedUndo(~\"type"=#unhideFeed, ~id=Sdk.id(variables), ~__canUndo=false)->Null.make
      | "unhideFeed" =>
        feedUndo(~\"type"=#hideFeed, ~id=Sdk.id(variables), ~__canUndo=false)->Null.make
      | "toggleHideAllFeeds" =>
        toggleUndo(~\"type"=#toggleHideAllFeeds, ~__canUndo=false)->Null.make
      | _ => Null.null
      }
      if Bindings.JsValue.isTruthy(data) && !Bindings.JsValue.isTruthy(error) {
        switch onUpdateSuccess(props) {
        | Nullable.Value(onUpdateSuccess) =>
          let _ = onUpdateSuccess({undoAction: canUndo ? undoAction : Null.null})
        | _ => ()
        }
      }
    },
    mutationFn: async action => {
      // The SDK updates preferences, then we read the freshly interpreted
      // value back from the SDK, rather than a raw preference-array lookup.
      await pdsClient->RescriptAtproto.Client.call(Sdk.updateLiveEventPreferences, action)
      let {liveEventPreferences: prefs} = await pdsClient->RescriptAtproto.Client.callWithoutParams(
        Sdk.getPreferences,
      )
      switch Sdk.kind(action) {
      | "hideFeed" | "unhideFeed" =>
        switch props.feed {
        | Some(feed) if Bindings.JsValue.isTruthy(feed) =>
          PostUi.metric(
            ax,
            Sdk.kind(action) == "hideFeed"
              ? "liveEvents:feedBanner:hide"
              : "liveEvents:feedBanner:unhide",
            dict{
              "feed": Bindings.JsValue.toUnknown(feed.url),
              "context": Bindings.JsValue.toUnknown(props.metricContext),
            },
          )
        | _ =>
          ax
          ->logger
          ->logError(
            "useUpdateLiveEventPreferences: feed is missing, but required for hiding/unhiding",
            {action: action},
          )
        }
      | "toggleHideAllFeeds" =>
        PostUi.metric(
          ax,
          prefs.hideAllFeeds ? "liveEvents:hideAllFeedBanners" : "liveEvents:unhideAllFeedBanners",
          dict{"context": Bindings.JsValue.toUnknown(props.metricContext)},
        )
      | _ => ()
      }
      // Intentionally don't await the refetch, as in the original mutation.
      queryClient->Query.invalidateKey({queryKey: preferencesQueryKey})->ignore
      prefs
    },
  })
}
