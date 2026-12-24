let qc = Bindings.ReactQuery.makeClient()
let liveEventsQueryKey = ["live-events"]
let \"DEFAULT_LIVE_EVENTS": LiveEventTypes.events = {feeds: []}

let fetchLiveEvents = async () =>
  try {
    let res = await Bindings.Fetch.fetchUrl(`${LiveEventContextUi.liveEventsUrl}/config`)
    if res->Bindings.Fetch.ok {
      await LiveEventContextUi.json(res)
    } else {
      Null.null
    }
  } catch {
  | _ => Null.null
  }

// Worker JSON may include new enumerable string/symbol fields. Preserve them
// when replacing the feed list, just as the original object spread does.
external eventsView: LiveEventTypes.events => dict<unknown> = "%identity"
external closeEvents: dict<unknown> => LiveEventTypes.events = "%identity"

let withFeeds = (events, feeds) =>
  closeEvents(dict{...eventsView(events), "feeds": Bindings.JsValue.toUnknown(feeds)})

// Native async functions assimilate returned Promises. Keep the original
// queryFn's return (not return-await) and its observable microtask order.
external nativeQuery: (unit => promise<promise<Null.t<LiveEventTypes.events>>>) => unit => promise<
  Null.t<LiveEventTypes.events>,
> = "%identity"

let context = React.createContext(Null.make(\"DEFAULT_LIVE_EVENTS"))

let mutedWordsValue = (preferences: Nullable.t<LiveEventContextUi.preferences>) =>
  switch preferences {
  | Value(preferences) =>
    switch preferences.moderationPrefs {
    | Value(modPrefs) => modPrefs.mutedWords
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }

let layoutTitle = (layouts, select) =>
  switch layouts {
  | Nullable.Value(layouts) =>
    switch select(layouts) {
    | Nullable.Value(layout) => LiveEventContextUi.title(layout)
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }

let eventText = (f: LiveEventTypes.feed) => {
  let layouts = LiveEventContextUi.layouts(f)
  [
    LiveEventContextUi.feedTitle(f),
    layoutTitle(layouts, LiveEventContextUi.wide),
    layoutTitle(layouts, LiveEventContextUi.compact),
  ]
  ->Array.filterMap(value =>
    switch value {
    | Value(v) if Bindings.JsValue.isTruthy(v) => Some(v)
    | _ => None
    }
  )
  ->Array.join(" ")
}

type props = {children?: React.element}

let \"Provider" = React.component(({?children}: props) => {
  let (isDevMode, _) = LiveEventContextUi.useDevMode()
  let isBskyTeam = LiveEventContextUi.useIsBskyTeam()
  let {data: preferences} = LiveEventContextUi.usePreferencesQuery()
  let rawMutedWords = mutedWordsValue(preferences)
  let mutedWords = React.useMemo1(
    () => rawMutedWords->Nullable.toOption->Option.getOr([]),
    [rawMutedWords],
  )
  let {data, refetch} = Bindings.ReactQuery.usePollingQuery(
    {
      // Prefetching handles initial load.
      staleTime: 1000. *. 15.,
      queryKey: liveEventsQueryKey,
      refetchInterval: 1000. *. 60. *. 5.,
      queryFn: nativeQuery(async () => fetchLiveEvents()),
    },
    qc,
  )
  LiveEventContextUi.useOnAppStateChange(state => {
    if state == #active {
      refetch()->ignore
    }
  })
  let ctx = React.useMemo4(() =>
    switch data {
    | Nullable.Value(data) if Bindings.JsValue.isTruthy(data) =>
      let skipMuteFilter = isBskyTeam || LiveEventContextUi.isDev
      let feeds = data.feeds->Array.filter(
        f => {
          if f.preview && !isBskyTeam {
            false
          } else if !skipMuteFilter && mutedWords->Array.length > 0 {
            !Bindings.MutedWords.hasMutedWord({mutedWords, text: eventText(f)})
          } else {
            true
          }
        },
      )
      // Only one at a time, except team members with dev mode.
      withFeeds(data, isBskyTeam && isDevMode ? feeds : feeds->Array.slice(~start=0, ~end=1))
    | _ => \"DEFAULT_LIVE_EVENTS"
    }
  , (data, isBskyTeam, isDevMode, mutedWords))
  React.jsx(
    context->React.Context.provider,
    {value: Null.make(ctx), children: children->Option.getOr(Bindings.ReactElements.undefined)},
  )
})

let prefetchLiveEvents = async () => {
  switch await fetchLiveEvents() {
  | Value(data) if Bindings.JsValue.isTruthy(data) =>
    qc->Bindings.ReactQuery.setQueryData(liveEventsQueryKey, data)->ignore
  | _ => ()
  }
}

let useLiveEvents = () =>
  switch React.useContext(context) {
  | Null.Value(ctx) if Bindings.JsValue.isTruthy(ctx) => ctx
  | _ => JsError.throwWithMessage("useLiveEventsContext must be used within a Provider")
  }

let useUserPreferencedLiveEvents = () => {
  let events = useLiveEvents()
  let {data, isLoading} = LiveEventPreferences.useLiveEventPreferences()
  if isLoading {
    \"DEFAULT_LIVE_EVENTS"
  } else {
    withFeeds(
      events,
      data.hideAllFeeds
        ? []
        : events.feeds->Array.filter(f =>
            if Bindings.JsValue.isTruthy(f) {
              switch LiveEventContextUi.feedId(f) {
              | Nullable.Value(id) if Bindings.JsValue.isTruthy(id) =>
                !(data.hiddenFeedIds->Array.includes(id))
              | _ => true
              }
            } else {
              true
            }
          ),
    )
  }
}

let useActiveLiveEventFeedUris = () => {
  let {feeds} = useLiveEvents()
  feeds
  ->Array.filter(f => UrlHelpers.isBskyCustomFeedUrl(f.url))
  ->Array.map(f => {
    let uri = UrlHelpers.convertBskyAppUrlIfNeeded(f.url)
    let parts = uri->String.split("/")->Array.filter(Bindings.JsValue.isTruthy)
    // Match the source's JS destructuring, including absent raw entries.
    let did = parts->Array.getUnsafe(1)
    let rkey = parts->Array.getUnsafe(3)
    UrlHelpers.makeRecordUri(
      did,
      "app.bsky.feed.generator",
      rkey,
    )->RescriptAtproto.AtUri.uriStringToString
  })
  ->Set.fromArray
}
