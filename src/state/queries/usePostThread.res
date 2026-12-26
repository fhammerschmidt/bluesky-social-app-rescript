type options = {anchor: Nullable.t<string>}

@get external rawAnchor: options => Nullable.t<string> = "anchor"
@get external preferencesLoaded: UseThreadPreferences.result => bool = "isLoaded"
@get external preferencesSort: UseThreadPreferences.result => HeaderDropdown.sort = "sort"
@get external preferencesSetSort: UseThreadPreferences.result => string => unit = "setSort"
@get external preferencesView: UseThreadPreferences.result => HeaderDropdown.view = "view"

@get
external preferencesSetView: UseThreadPreferences.result => HeaderDropdown.view => unit = "setView"

@module("#/state/threadgate-hidden-replies")
external useMergeThreadgateHiddenReplies: unit => Nullable.t<
  PostPresentationUi.threadgateRecord,
> => Set.t<string> = "useMergeThreadgateHiddenReplies"

@module("#/env") external isWeb: bool = "IS_WEB"

@get external responseThread: ThreadQueryFetch.result => array<ThreadQueryModel.apiItem> = "thread"

@get
external responseGate: ThreadQueryFetch.result => Nullable.t<PostPresentationUi.threadgateView> =
  "threadgate"

@get external responseHasOther: ThreadQueryFetch.result => bool = "hasOtherReplies"

@get
external otherThread: ThreadQueryFetch.otherResponse => Nullable.t<
  array<ThreadQueryModel.apiItem>,
> = "thread"

let rawThread = query =>
  switch ReactQuery.fullDataObserved(query) {
  | Nullable.Value(data) => Nullable.make(responseThread(data))
  | _ => Nullable.undefined
  }

let rawGate = query =>
  switch ReactQuery.fullDataObserved(query) {
  | Nullable.Value(data) => responseGate(data)
  | _ => Nullable.undefined
  }

let rawHasOther = query =>
  switch ReactQuery.fullDataObserved(query) {
  | Nullable.Value(data) => Nullable.make(responseHasOther(data))
  | _ => Nullable.undefined
  }

let rawOtherThread = query =>
  switch ReactQuery.fullDataObserved(query) {
  | Nullable.Value(data) => otherThread(data)
  | _ => Nullable.undefined
  }

let gateRecord = gate =>
  switch gate {
  | Nullable.Value(gate) => Nullable.make(PostPresentationUi.checkedThreadgateRecord(gate))
  | _ => Nullable.undefined
  }

@obj
external mainTraversalOptions: (
  ~view: HeaderDropdown.view,
  ~threadgateHiddenReplies: Set.t<string>,
  ~moderationOpts: ProfileModeration.options,
) => Traversal.options = ""

// The public screen consumes the common key/type projection of this row union,
// and the selected gate's record is typed by the query result contract. Keep
// their actual objects and arrays rather than reconstructing either.
external screenRows: array<ThreadQueryViews.row> => array<ThreadPaging.item> = "%identity"

external screenGate: Nullable.t<PostPresentationUi.threadgateView> => Nullable.t<
  PostThreadModel.threadgate,
> = "%identity"

@obj
external serverTraversalOptions: (
  ~view: HeaderDropdown.view,
  ~skipModerationHandling: bool,
  ~threadgateHiddenReplies: Set.t<string>,
  ~moderationOpts: ProfileModeration.options,
) => Traversal.options = ""

@obj
external mutatorOptions: (
  ~params: ThreadQueryCacheMutation.params,
  ~postThreadQueryKey: ThreadQueryKeys.key,
  ~postThreadOtherQueryKey: ThreadQueryKeys.otherKey,
  ~queryClient: ReactQuery.client,
) => ThreadQueryCacheMutation.options = ""

// Additional reply fetching is independent of the main placeholder phase.
type serverRowsPhase =
  | Hidden
  | Waiting
  | Failed
  | Missing
  | Ready(array<ThreadQueryModel.apiItem>)

let serverRowsPhase = (enabled, query) =>
  if !enabled {
    Hidden
  } else if ReactQuery.fullLoadingObserved(query) {
    Waiting
  } else if ReactQuery.fullErrorFlagObserved(query) {
    Failed
  } else {
    let thread = rawOtherThread(query)
    JsValue.isTruthy(thread) ? Ready(Nullable.getUnsafe(thread)) : Missing
  }

// Cache each branch independently as the original production compiler did.
// Distinct empty arrays preserve the original branch identity; the Ready
// payload is the original raw array rather than the unstable query result.
let useServerRows =
  @directive("'use memo'") (phase, record, mergeThreadgateHiddenReplies, moderationOpts, view) => {
    let hiddenRows = React.useMemo0(() => [])
    let failedRows = React.useMemo0(() => [])
    let missingRows = React.useMemo0(() => [])
    switch phase {
    | Hidden => hiddenRows
    | Waiting => [
        ThreadQueryViews.skeleton({key: "other-reply-0", item: #reply}),
        ThreadQueryViews.skeleton({key: "other-reply-1", item: #reply}),
      ]
    | Failed => failedRows
    | Missing => missingRows
    | Ready(thread) =>
      Traversal.sortAndAnnotateThreadItems(
        thread,
        serverTraversalOptions(
          ~view,
          ~skipModerationHandling=true,
          ~threadgateHiddenReplies=mergeThreadgateHiddenReplies(record),
          ~moderationOpts=Nullable.getUnsafe(moderationOpts),
        ),
      ).threadItems
    }
  }

// The original production compiler groups this hook by individual query fields.
// Preserve those memo boundaries explicitly rather than depend on the unstable
// TanStack result object or the lowered ReScript property-helper calls.
let usePostThread =
  @directive("'use no memo'") (options: options): PostThreadModel.thread => {
    let anchor = rawAnchor(options)
    let qc = ReactQuery.useQueryClient()
    let client = ListQueryContext.useAppviewClient()
    let hasSession = ListQueryContext.sessionHasSession(ListQueryContext.useSession())
    let gtPhone = RescriptUi.useBreakpoints().gtPhone
    let moderationOpts = ListQueryContext.useModerationOpts()
    let mergeThreadgateHiddenReplies = useMergeThreadgateHiddenReplies()
    let preferences = UseThreadPreferences.useThreadPreferences(None)
    let isThreadPreferencesLoaded = preferencesLoaded(preferences)
    let sort = preferencesSort(preferences)
    let baseSetSort = preferencesSetSort(preferences)
    let view = preferencesView(preferences)
    let baseSetView = preferencesSetView(preferences)
    let below = switch view {
    | #linear => ThreadQueryConstants.\"LINEAR_VIEW_BELOW"
    | #tree if isWeb && gtPhone => ThreadQueryConstants.\"TREE_VIEW_BELOW_DESKTOP"
    | #tree => ThreadQueryConstants.\"TREE_VIEW_BELOW"
    }
    let postThreadQueryKey = React.useMemo3(
      () => ThreadQueryKeys.createPostThreadQueryKey({anchor, sort, view}),
      (anchor, sort, view),
    )
    let postThreadOtherQueryKey = React.useMemo1(
      () => ThreadQueryKeys.createPostThreadOtherQueryKey({anchor: anchor}),
      [anchor],
    )
    let enabled =
      isThreadPreferencesLoaded && JsValue.isTruthy(anchor) && JsValue.isTruthy(moderationOpts)
    let queryOptions = ReactState.useMemo8(() => {
      ReactQuery.enabled,
      queryKey: postThreadQueryKey,
      queryFn: ctx => ThreadQueryFetch.fetch(qc, client, anchor, view, below, sort, ctx),
      placeholderData: () => ThreadQueryFetch.placeholderData(qc, anchor),
      select: ThreadQueryFetch.makeSelect(),
    }, (anchor, below, client, postThreadQueryKey, qc, sort, enabled, view))
    let query = ReactQuery.useContextualQuery(queryOptions)
    let threadValue = rawThread(query)
    let thread = React.useMemo1(
      () => JsValue.isTruthy(threadValue) ? Nullable.getUnsafe(threadValue) : [],
      [threadValue],
    )
    let threadgate = rawGate(query)
    let hasOtherThreadItems = JsValue.isTruthy(rawHasOther(query))
    let state = ReactState.useBoolState(false)
    let otherItemsVisible = JsArray.pairFirst(state)
    let setOtherItemsVisible = JsArray.pairSecond(state)
    let mutator = React.useMemo5(
      () =>
        QueryCache.createCacheMutator(
          mutatorOptions(
            ~params={view, below},
            ~postThreadQueryKey,
            ~postThreadOtherQueryKey,
            ~queryClient=qc,
          ),
        ),
      (qc, view, below, postThreadQueryKey, postThreadOtherQueryKey),
    )
    let additionalQueryEnabled = hasOtherThreadItems && otherItemsVisible
    let additionalOptions = React.useMemo4(() => {
      ReactQuery.enabled: additionalQueryEnabled,
      queryKey: postThreadOtherQueryKey,
      queryFn: () => ThreadQueryFetch.fetchOther(client, anchor),
    }, (additionalQueryEnabled, anchor, client, postThreadOtherQueryKey))
    let additionalItemsQuery = ReactQuery.useEnabledQuery(additionalOptions)
    let record = gateRecord(threadgate)
    let serverOtherThreadItems = useServerRows(
      serverRowsPhase(additionalQueryEnabled, additionalItemsQuery),
      record,
      mergeThreadgateHiddenReplies,
      moderationOpts,
      view,
    )

    let setSort = React.useCallback2((nextSort: HeaderDropdown.sort) => {
      setOtherItemsVisible(false)
      baseSetSort(nextSort :> string)
    }, (baseSetSort, setOtherItemsVisible))
    let setView = React.useCallback2(nextView => {
      setOtherItemsVisible(false)
      baseSetView(nextView)
    }, (baseSetView, setOtherItemsVisible))
    let annotated = React.useMemo5(
      () =>
        Traversal.sortAndAnnotateThreadItems(
          thread,
          mainTraversalOptions(
            ~view,
            ~threadgateHiddenReplies=mergeThreadgateHiddenReplies(record),
            ~moderationOpts=Nullable.getUnsafe(moderationOpts),
          ),
        ),
      (thread, record, mergeThreadgateHiddenReplies, moderationOpts, view),
    )
    let threadItems = annotated.threadItems
    let otherThreadItems = annotated.otherThreadItems
    let showOtherItems = React.useCallback0(() => setOtherItemsVisible(true))
    let placeholder = ReactQuery.fullPlaceholderObserved(query)
    let items = React.useMemo7(() => {
      let mode = JsValue.isTruthy(placeholder)
        ? ThreadQueryAssembly.PlaceholderRows
        : ThreadQueryAssembly.RegularRows
      ThreadQueryAssembly.buildRows({
        threadItems,
        otherThreadItems,
        serverOtherThreadItems,
        mode,
        hasSession,
        hasOtherThreadItems,
        otherItemsVisible,
        showOtherItems,
      })->screenRows
    }, (
      threadItems,
      otherThreadItems,
      serverOtherThreadItems,
      placeholder,
      hasSession,
      hasOtherThreadItems,
      otherItemsVisible,
    ))
    let context = React.useMemo2(() => {
      Context.postThreadQueryKey,
      postThreadOtherQueryKey,
    }, (postThreadQueryKey, postThreadOtherQueryKey))
    let isFetching = ReactQuery.fullFetchingObserved(query)
    let isPlaceholderData = ReactQuery.fullPlaceholderObserved(query)
    let error = ReactQuery.fullNullableReasonObserved(query)
    let state = React.useMemo6(() => {
      PostThreadModel.isFetching,
      isPlaceholderData,
      error,
      sort,
      view,
      otherItemsVisible,
    }, (isFetching, isPlaceholderData, error, sort, view, otherItemsVisible))
    let data = React.useMemo2(() => {
      PostThreadModel.items,
      threadgate: screenGate(threadgate),
    }, (items, threadgate))
    let insertReplies = mutator.insertReplies
    let refetch = ReactQuery.fullRefetchObserved(query)
    let actions = React.useMemo4(() => {
      PostThreadModel.insertReplies,
      refetch,
      setSort,
      setView,
    }, (insertReplies, refetch, setSort, setView))
    React.useMemo4(
      () => {PostThreadModel.context, state, data, actions},
      (context, state, data, actions),
    )
  }

let \"PostThreadContextProvider" = Context.\"PostThreadContextProvider"
let usePostThreadContext = Context.usePostThreadContext
let useUpdatePostThreadThreadgateQueryCache = QueryCache.useUpdatePostThreadThreadgateQueryCache
let createPostThreadOtherQueryKey = ThreadQueryKeys.createPostThreadOtherQueryKey
let createPostThreadQueryKey = ThreadQueryKeys.createPostThreadQueryKey
let postThreadQueryKeyRoot = ThreadQueryKeys.postThreadQueryKeyRoot
