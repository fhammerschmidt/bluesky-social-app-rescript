module Types = AtmosphereMetricTypes
let scopeContext = React.createContext((Null.null: Null.t<Types.scope>))
ReactState.setContextDisplayName(scopeContext, "AtmosphereMetricsScopeContext")
let itemContext = React.createContext((Null.null: Null.t<Types.item>))
ReactState.setContextDisplayName(itemContext, "AtmosphereMetricsItemContext")

module ScopeProvider = {
  let make = React.Context.provider(scopeContext)
}

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}

module Scope = {
  type props = {...Types.scope, children: React.element}

  @react.componentWithProps
  let make = ({?tab, surface, isActive, children}: props) =>
    <ScopeProvider value={Null.make({?Types.tab, surface, isActive})}>{children}</ScopeProvider>
}

let \"AtmosphereMetricsScope" = Scope.make

let useAtmosphereIsActive = () =>
  React.useContext(scopeContext)->Null.toOption->Option.mapOr(false, scope => scope.isActive)

let useAtmosphereMetricContext = (): option<Types.context> =>
  React.useContext(scopeContext)
  ->Null.toOption
  ->Option.map((scope): Types.context => {tab: ?scope.tab, surface: scope.surface})

let useAtmosphereContentContext = (): option<Types.contentContext> => {
  let scope = React.useContext(scopeContext)
  let item = React.useContext(itemContext)
  switch (scope, item) {
  | (Null.Value(scope), Null.Value(item)) =>
    Some(Types.withContext({tab: ?scope.tab, surface: scope.surface}, item))
  | _ => None
  }
}

let useLogContentPress = () => {
  let analytics = PostUi.useAnalytics()
  let content = useAtmosphereContentContext()
  () =>
    content->Option.forEach(content =>
      PostUi.metricEvent(analytics, MetricEvent.atmosphereContentPress, content)
    )
}

let useLogProfilePress = source => {
  let analytics = PostUi.useAnalytics()
  let context = useAtmosphereMetricContext()
  profileDid =>
    context->Option.forEach(context =>
      PostUi.metricEvent(
        analytics,
        MetricEvent.atmosphereProfilePress,
        {tab: ?context.tab, surface: context.surface, source, profileDid},
      )
    )
}

let useLogContentAction = () => {
  let analytics = PostUi.useAnalytics()
  let content = useAtmosphereContentContext()
  action =>
    content->Option.forEach(content =>
      PostUi.metricEvent(
        analytics,
        MetricEvent.atmosphereContentAction,
        Types.withAction(content, action),
      )
    )
}

type snapshot = {scope: Null.t<Types.scope>, item: Null.t<Types.item>}

let useAtmosphereMetricsSnapshot = () => {
  scope: React.useContext(scopeContext),
  item: React.useContext(itemContext),
}

module Restore = {
  type props = {snapshot: snapshot, surface: Types.surface, children: React.element}

  @react.componentWithProps
  let make = ({snapshot: {scope, item}, surface, children}: props) =>
    <ScopeProvider
      value={switch scope {
      | Null.Value(scope) => Null.make({...scope, surface})
      | Null => Null.null
      }}
    >
      <ItemProvider value=item>{children}</ItemProvider>
    </ScopeProvider>
}

let \"AtmosphereMetricsRestore" = Restore.make

module ContentItem = {
  @react.component
  let make = (~children, ~item: option<Types.item>) =>
    <ItemProvider value={Null.fromOption(item)}>{children}</ItemProvider>
}

let \"AtmosphereContentItem" = ContentItem.make

// Count once while mounted. Inactive notifications form a queue, not a
// visibility map; activation reconciles it against the current list.
let useLogSeen = (items, getEntries, getKey, emit) => {
  let scope = React.useContext(scopeContext)->Null.toOption
  let isActive = scope->Option.map(scope => scope.isActive)
  let seen = React.useRef(Set.make())
  let pending = React.useRef(Set.make())
  let mounted = React.useRef(false)
  React.useEffect0(() => {
    mounted.current = true
    Some(() => mounted.current = false)
  })
  let log = FeedRootUi.useNonReactiveCallback(entry =>
    switch scope {
    | Some(scope) if mounted.current && scope.isActive =>
      let key = getKey(entry)
      Set.delete(pending.current, key)->ignore
      if !Set.has(seen.current, key) {
        Set.add(seen.current, key)->ignore
        emit(scope, entry)
      }
    | _ => ()
    }
  )
  let isPending = FeedRootUi.useNonReactiveCallback(entry =>
    Set.has(pending.current, getKey(entry))
  )
  React.useEffect5(() => {
    if isActive === Some(true) && Set.size(pending.current) > 0 {
      for position in 0 to Array.length(items) - 1 {
        let row = items[position]->Option.getOrThrow
        for entry of getEntries(row, position)->Array.asIterable {
          if isPending(entry) {
            log(entry)
          }
        }
      }
      Set.clear(pending.current)
    }
    None
  }, (isActive, items, getEntries, isPending, log))
  FeedRootUi.useNonReactiveCallback((row, position) =>
    switch (scope, position) {
    | (Some(scope), Some(position)) if mounted.current && items[position] === Some(row) =>
      for entry of getEntries(row, position)->Array.asIterable {
        if scope.isActive {
          log(entry)
        } else if !Set.has(seen.current, getKey(entry)) {
          Set.add(pending.current, getKey(entry))->ignore
        }
      }
    | _ => ()
    }
  )
}

@unboxed
type impressions =
  | @as(undefined) NoItem
  | One(Types.item)
  | Many(array<Types.item>)

let useLogContentImpression = (items, getItems) => {
  let analytics = PostUi.useAnalytics()
  useLogSeen(
    items,
    (item, position) =>
      switch getItems(item, position) {
      | NoItem => []
      | One(item) => [item]
      | Many(items) => items
      },
    (item: Types.item) => item.uri,
    (scope, item) =>
      PostUi.metricEvent(
        analytics,
        MetricEvent.atmosphereContentImpression,
        Types.withContext({tab: ?scope.tab, surface: scope.surface}, item),
      ),
  )
}

type slot = {key: string, interstitial: Types.feedInterstitial}
type seenSlot = {...slot, position: int}

let useLogInterstitialSeen = (items, getSlot) => {
  let analytics = PostUi.useAnalytics()
  useLogSeen(
    items,
    (row, position) =>
      getSlot(row, position)->Option.mapOr([], (slot: slot) => [
        {key: slot.key, interstitial: slot.interstitial, position},
      ]),
    (slot: seenSlot) => slot.key,
    (scope, slot) =>
      PostUi.metricEvent(
        analytics,
        MetricEvent.atmosphereInterstitialSeen,
        {
          tab: ?scope.tab,
          surface: scope.surface,
          interstitial: slot.interstitial,
          position: slot.position,
        },
      ),
  )
}
