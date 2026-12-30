type client
@module("@tanstack/react-query") external useQueryClient: unit => client = "useQueryClient"

type queryKey
// A homogeneous root-prefix array is a valid native TanStack query key.
external prefixKey: array<string> => queryKey = "%identity"
type queryCache
type query
type findOptions = {queryKey: queryKey}
@send external getQueryCache: client => queryCache = "getQueryCache"
@send @return(nullable) external find: (queryCache, findOptions) => option<query> = "find"
@send external getObserversCount: query => int = "getObserversCount"
@send external fetch: query => promise<unknown> = "fetch"

// Standard string-array query keys with a typed result and a Promise query fn.
type queryOptions<'data> = {queryKey: array<string>, queryFn: unit => promise<'data>}
type queryResult<'data> = {data: option<'data>, isSuccess: bool}

@module("@tanstack/react-query")
external useQuery: queryOptions<'data> => queryResult<'data> = "useQuery"

// A mutation with no caller-supplied variables and unmodified JS rejection values.
type actionMutationOptions<'result> = {
  onMutate: unit => unit,
  mutationFn: unit => promise<'result>,
  onSuccess: 'result => unit,
  onError: JsPromise.reason => unit,
}

type actionMutationResult = {mutate: unit => unit, isPending: bool}

@module("@tanstack/react-query")
external useActionMutation: actionMutationOptions<'result> => actionMutationResult = "useMutation"

// An existing mutation hook with a per-invocation raw rejection callback.
type errorCallback = {onError: JsPromise.reason => unit}

type callbackMutationResult<'variables> = {
  mutate: ('variables, errorCallback) => unit,
  isPending: bool,
}

type keyOptions<'key> = {queryKey: 'key}
@send external resetQueries: (client, keyOptions<'key>) => promise<unit> = "resetQueries"
@send external refetchQueries: (client, keyOptions<'key>) => promise<unit> = "refetchQueries"
@send external invalidateQueries: (client, keyOptions<'key>) => promise<unit> = "invalidateQueries"

type nullableQueryOptions<'data> = {
  queryKey: array<string>,
  queryFn: unit => promise<Nullable.t<'data>>,
}

type refetchResult<'data> = {data: Nullable.t<'data>, refetch: unit => promise<unknown>}

@module("@tanstack/react-query")
external useNullableQueryWithRefetch: nullableQueryOptions<'data> => refetchResult<'data> =
  "useQuery"

@send external setQueryData: (client, 'key, 'data) => Nullable.t<'data> = "setQueryData"

type simpleActionOptions<'result> = {
  mutationFn: unit => promise<'result>,
  onSuccess: 'result => unit,
}

@module("@tanstack/react-query")
external useSimpleActionMutation: simpleActionOptions<'result> => actionMutationResult =
  "useMutation"

type queryWithStatus<'data> = {
  data: option<'data>,
  isPending: bool,
  isFetching: bool,
  isError: bool,
  refetch: unit => promise<unknown>,
}

@module("@tanstack/react-query")
external useQueryWithStatus: queryOptions<'data> => queryWithStatus<'data> = "useQuery"

type actionWithErrorOptions<'result> = {
  mutationFn: unit => promise<'result>,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useActionWithErrorMutation: actionWithErrorOptions<'result> => actionMutationResult =
  "useMutation"

@module("@tanstack/react-query") @new external makeClient: unit => client = "QueryClient"

type pollingQueryOptions<'data> = {
  staleTime: float,
  queryKey: array<string>,
  refetchInterval: float,
  queryFn: unit => promise<Null.t<'data>>,
}

@module("@tanstack/react-query")
external usePollingQuery: (pollingQueryOptions<'data>, client) => refetchResult<'data> = "useQuery"

type variableMutationOptions<'variables, 'result> = {
  onSettled: (Nullable.t<'result>, unknown, 'variables) => unit,
  mutationFn: 'variables => promise<'result>,
}

type variableMutationResult<'variables, 'result> = {
  mutate: 'variables => unit,
  mutateAsync: 'variables => promise<'result>,
  data: Nullable.t<'result>,
  variables: Nullable.t<'variables>,
  isPending: bool,
  isSuccess: bool,
  isError: bool,
  error: Nullable.t<unknown>,
}

@module("@tanstack/react-query")
external useVariableMutation: variableMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

@send external resetMutation: variableMutationResult<'variables, 'result> => unit = "reset"

@send external invalidateKey: (client, findOptions) => promise<unit> = "invalidateQueries"

type asyncActionOptions<'result> = {
  mutationFn: unit => promise<'result>,
  onSuccess: unit => unit,
  onError: unit => unit,
}

@module("@tanstack/react-query")
external useAsyncAction: asyncActionOptions<'result> => actionMutationResult = "useMutation"

type enabledQueryOptions<'key, 'result> = {
  enabled: bool,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
}

type fullQueryResult<'result>

@module("@tanstack/react-query")
external useEnabledQuery: enabledQueryOptions<'key, 'result> => fullQueryResult<'result> =
  "useQuery"

type settledActionOptions<'result> = {
  mutationFn: unit => promise<'result>,
  onError: JsPromise.reason => unit,
  onSuccess: unit => unit,
}

type fullMutationResult<'result>
@get external fullMutationMutate: fullMutationResult<'result> => unit => unit = "mutate"
@get external fullMutationPending: fullMutationResult<'result> => bool = "isPending"
@get external fullMutationError: fullMutationResult<'result> => Nullable.t<unknown> = "error"

@module("@tanstack/react-query")
external useSettledAction: settledActionOptions<'result> => fullMutationResult<'result> =
  "useMutation"

@send
external setStructuredQueryData: (client, queryKey, 'data) => Nullable.t<'data> = "setQueryData"

@module("@tanstack/react-query")
external useIsFetching: keyOptions<'key> => int = "useIsFetching"

// Query descriptors can include structured objects, not just string arrays.
@send external resetQueriesKey: (client, findOptions) => promise<unit> = "resetQueries"

type errorQueryOptions<'data> = {
  staleTime: float,
  queryKey: array<string>,
  queryFn: unit => promise<'data>,
}

type queryResultWithError<'data> = {
  isPending: bool,
  data: Nullable.t<'data>,
  error: JsPromise.reason,
  isError: bool,
}

@module("@tanstack/react-query")
external useQueryWithError: errorQueryOptions<'data> => queryResultWithError<'data> = "useQuery"

type infiniteData<'page> = {pages: array<'page>}
@get external infinitePages: infiniteData<'page> => array<'page> = "pages"

type infiniteQueryResult<'page> = {
  data: Nullable.t<infiniteData<'page>>,
  isFetching: bool,
  isFetched: bool,
  isLoading: bool,
  isPending: bool,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
  isError: bool,
  error: Nullable.t<unknown>,
  refetch: unit => promise<unknown>,
  isRefetching: bool,
  isRefetchError: bool,
  isFetchNextPageError: bool,
}

@get @return(nullable)
external infiniteData: infiniteQueryResult<'page> => option<infiniteData<'page>> = "data"

@get external infiniteIsFetching: infiniteQueryResult<'page> => bool = "isFetching"
@get external infiniteHasNextPage: infiniteQueryResult<'page> => bool = "hasNextPage"
@send external fetchNextPage: infiniteQueryResult<'page> => promise<unknown> = "fetchNextPage"
type pageParam<'param> = {pageParam: 'param}
@get external pageParamSignal: pageParam<'param> => Abort.signal = "signal"

type infiniteQueryOptions<'key, 'page, 'param> = {
  enabled?: bool,
  queryKey: 'key,
  queryFn: pageParam<'param> => promise<'page>,
  initialPageParam: 'param,
  getNextPageParam: 'page => 'param,
  placeholderData?: option<infiniteData<'page>> => option<infiniteData<'page>>,
  select?: infiniteData<'page> => infiniteData<'page>,
  staleTime?: float,
  gcTime?: float,
}

@module("@tanstack/react-query")
external useInfiniteQuery: infiniteQueryOptions<'key, 'page, 'param> => infiniteQueryResult<'page> =
  "useInfiniteQuery"

// Infinite queries whose pagination decision also depends on all cached pages.
type pagedInfiniteQueryOptions<'key, 'page, 'param, 'data> = {
  enabled: bool,
  staleTime: float,
  queryKey: 'key,
  queryFn: pageParam<Nullable.t<'param>> => promise<'page>,
  initialPageParam: Nullable.t<'param>,
  getNextPageParam: ('page, array<'page>) => Nullable.t<'param>,
  select?: 'data => 'data,
}

type pagedFetchResult<'data> = {data: Nullable.t<'data>, error: Nullable.t<JsPromise.reason>}

type pagedInfiniteQueryResult<'data> = {
  data: Nullable.t<'data>,
  isFetching: bool,
  fetchNextPage: unit => promise<pagedFetchResult<'data>>,
}

@module("@tanstack/react-query")
external usePagedInfiniteQuery: pagedInfiniteQueryOptions<
  'key,
  'page,
  'param,
  'data,
> => pagedInfiniteQueryResult<'data> = "useInfiniteQuery"

@get external pagedData: pagedInfiniteQueryResult<'data> => Nullable.t<'data> = "data"
@get external pagedIsFetching: pagedInfiniteQueryResult<'data> => bool = "isFetching"

@get
external pagedFetchNextPage: pagedInfiniteQueryResult<'data> => unit => promise<
  pagedFetchResult<'data>,
> = "fetchNextPage"

@get external inputPageParam: pageParam<'param> => 'param = "pageParam"

type previousData<'page> = option<infiniteData<'page>> => option<infiniteData<'page>>

@module("@tanstack/react-query")
external keepPreviousData: previousData<'page> = "keepPreviousData"

type mutationWithVariables<'variables, 'result> = {mutationFn: 'variables => promise<'result>}

@module("@tanstack/react-query")
external useMutationWithVariables: mutationWithVariables<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

type storedQueryOptions<'key, 'result> = {
  queryKey: 'key,
  gcTime: float,
  staleTime: float,
  enabled: bool,
  placeholderData?: Nullable.t<'result> => 'result,
  queryFn: unit => promise<'result>,
}

@obj
external storedOptions: (
  ~queryKey: 'key,
  ~queryFn: unit => promise<'result>,
  ~staleTime: float,
  ~gcTime: float,
  ~enabled: bool,
) => storedQueryOptions<'key, 'result> = ""

@module("@tanstack/react-query")
external useStoredQuery: storedQueryOptions<'key, 'result> => fullQueryResult<'result> = "useQuery"

type staleQueryOptions<'key, 'result> = {
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
}

@module("@tanstack/react-query")
external useStaleQuery: staleQueryOptions<'key, 'result> => fullQueryResult<'result> = "useQuery"

type enabledStaleQueryOptions<'key, 'result> = {
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
  enabled: bool,
}

type observedQueryResult<'result> = {
  isPending: bool,
  isLoading: bool,
  data: Nullable.t<'result>,
  error: Nullable.t<unknown>,
  isFetching: bool,
  isFetched: bool,
  isError: bool,
  refetch: unit => promise<unknown>,
}

@module("@tanstack/react-query")
external useEnabledStaleQuery: enabledStaleQueryOptions<'key, 'result> => observedQueryResult<
  'result,
> = "useQuery"

type multiQueryOptions<'key, 'result> = {queries: array<enabledStaleQueryOptions<'key, 'result>>}

@module("@tanstack/react-query")
external useQueries: multiQueryOptions<'key, 'result> => array<observedQueryResult<'result>> =
  "useQueries"

@get external observedReason: observedQueryResult<'result> => Nullable.t<JsPromise.reason> = "error"

type optimisticMutationOptions<'variables, 'result, 'context> = {
  mutationFn: 'variables => promise<'result>,
  onMutate: 'variables => promise<'context>,
  onSuccess: ('result, 'variables) => unit,
  onError: (JsPromise.reason, 'variables, Nullable.t<'context>) => unit,
  onSettled: Nullable.t<'result> => unit,
}

@module("@tanstack/react-query")
external useOptimisticMutation: optimisticMutationOptions<
  'variables,
  'result,
  'context,
> => variableMutationResult<'variables, 'result> = "useMutation"

@send external cancelQueries: (client, keyOptions<'key>) => promise<unit> = "cancelQueries"
@send external getQueryData: (client, 'key) => Nullable.t<'result> = "getQueryData"

@send
external updateQueryData: (
  client,
  'key,
  Nullable.t<'result> => Nullable.t<'result>,
) => Nullable.t<'result> = "setQueryData"

type refetchTypeOptions<'key> = {queryKey: 'key, refetchType: [#none | #active | #all]}

@send
external invalidateWithRefetchType: (client, refetchTypeOptions<'key>) => promise<unit> =
  "invalidateQueries"

type successMutationOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => unit,
}

@module("@tanstack/react-query")
external useSuccessMutation: successMutationOptions<'variables, 'result> => variableMutationResult<
  'variables,
  'result,
> = "useMutation"

@send
external getQueriesData: (client, keyOptions<'key>) => array<(queryKey, Nullable.t<'result>)> =
  "getQueriesData"

type successErrorMutationOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => unit,
  onError: option<JsPromise.reason => unit>,
}

@module("@tanstack/react-query")
external useSuccessErrorMutation: successErrorMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

// Native TanStack Query waits for the Promise returned by onSuccess.
type asyncSuccessErrorMutationOptions<'variables, 'result, 'error> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => promise<unit>,
  onError: 'error => unit,
}

@module("@tanstack/react-query")
external useAsyncSuccessErrorMutation: asyncSuccessErrorMutationOptions<
  'variables,
  'result,
  'error,
> => variableMutationResult<'variables, 'result> = "useMutation"

@get external fullOptionalData: fullQueryResult<option<'result>> => Nullable.t<'result> = "data"
// An optional query payload is represented by its raw undefined-only data field.
@get external fullOptionalDataOption: fullQueryResult<option<'result>> => option<'result> = "data"
@get @return(nullable) external fullData: fullQueryResult<'result> => option<'result> = "data"
@get external isFetchedAfterMount: fullQueryResult<'result> => bool = "isFetchedAfterMount"

@get external isLoadingObserved: observedQueryResult<'result> => bool = "isLoading"
@get external observedError: observedQueryResult<'result> => Nullable.t<unknown> = "error"
@get external observedDataNullable: observedQueryResult<'result> => Nullable.t<'result> = "data"
@get external observedRefetch: observedQueryResult<'result> => unit => promise<unknown> = "refetch"
@get external isRefetchingObserved: observedQueryResult<'result> => bool = "isRefetching"

// Initial cache data and selected observations preserve the original query
// options object's field shape. TanStack queryOptions is an identity helper.
type initialQueryOptions<'key, 'result> = {
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
  initialData: unit => option<'result>,
  enabled: bool,
}

type selectedInitialQueryOptions<'key, 'result, 'selected> = {
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
  initialData: unit => option<'result>,
  enabled: bool,
  select: 'result => 'selected,
}

@module("@tanstack/react-query")
external defineQueryOptions: initialQueryOptions<'key, 'result> => initialQueryOptions<
  'key,
  'result,
> = "queryOptions"

@module("@tanstack/react-query")
external useInitialQuery: initialQueryOptions<'key, 'result> => observedQueryResult<'result> =
  "useQuery"

@module("@tanstack/react-query")
external useSelectedInitialQuery: selectedInitialQueryOptions<
  'key,
  'result,
  'selected,
> => observedQueryResult<'selected> = "useQuery"

@module("@tanstack/react-query")
external defineStaleQueryOptions: staleQueryOptions<'key, 'result> => staleQueryOptions<
  'key,
  'result,
> = "queryOptions"

@send
external fetchStaleQuery: (client, staleQueryOptions<'key, 'result>) => promise<'result> =
  "fetchQuery"

type retryStaleQueryOptions<'key, 'result> = {
  queryKey: 'key,
  queryFn: unit => promise<'result>,
  retry: int,
  enabled: bool,
  staleTime: float,
}

@module("@tanstack/react-query")
external useRetryStaleQuery: retryStaleQueryOptions<'key, 'result> => observedQueryResult<'result> =
  "useQuery"

@get external fullNullableData: fullQueryResult<'result> => Nullable.t<'result> = "data"

type callbackMutationOptions<'result> = {
  mutationFn: unit => promise<'result>,
  onError: unknown => unit,
  onSuccess: unit => unit,
}

type callbackMutation = {mutate: unit => unit, isPending: bool}

@module("@tanstack/react-query")
external useMutationCallbacks: callbackMutationOptions<'result> => callbackMutation = "useMutation"

type errorVariableMutationOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useErrorVariableMutation: errorVariableMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

type simpleOptimisticMutationOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onMutate: unit => promise<unit>,
  onSuccess: 'result => unit,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useSimpleOptimisticMutation: simpleOptimisticMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

@send
external setQueriesData: (
  client,
  keyOptions<'key>,
  Nullable.t<'result> => Nullable.t<'result>,
) => array<(queryKey, Nullable.t<'result>)> = "setQueriesData"

type bareActionOptions<'result> = {mutationFn: unit => promise<'result>}

type bareActionMutationResult<'error> = {
  mutate: unit => unit,
  error: Nullable.t<'error>,
  isPending: bool,
}

@module("@tanstack/react-query")
external useBareActionMutation: bareActionOptions<'result> => bareActionMutationResult<'error> =
  "useMutation"

@get external fullRawError: fullQueryResult<'result> => unknown = "error"

type keyedActionOptions<'result> = {
  mutationKey: array<string>,
  mutationFn: unit => promise<'result>,
}

type keyedActionMutationResult<'error> = {
  mutate: unit => unit,
  isPending: bool,
  isSuccess: bool,
  error: 'error,
  reset: unit => unit,
}

@module("@tanstack/react-query")
external useKeyedActionMutation: keyedActionOptions<'result> => keyedActionMutationResult<'error> =
  "useMutation"

type actionSuccessErrorOptions<'result> = {
  mutationFn: unit => promise<'result>,
  onSuccess: 'result => unit,
  onError: JsPromise.reason => unit,
}

type actionSuccessResult = {mutate: unit => unit, isPending: bool, isSuccess: bool}

@module("@tanstack/react-query")
external useActionWithSuccessAndError: actionSuccessErrorOptions<'result> => actionSuccessResult =
  "useMutation"

type optimisticErrorOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onMutate: 'variables => promise<unit>,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useOptimisticErrorMutation: optimisticErrorOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

@get @return(nullable)
external optionalInfinitePages: infiniteData<'page> => option<array<'page>> = "pages"

type focusStaleOptions<'key, 'result> = {
  refetchOnWindowFocus: bool,
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
}

@module("@tanstack/react-query")
external useFocusStaleQuery: focusStaleOptions<'key, 'result> => fullQueryResult<'result> =
  "useQuery"

type syncQueryOptions<'key, 'result> = {queryKey: 'key, queryFn: unit => 'result}

@module("@tanstack/react-query")
external useSyncQuery: syncQueryOptions<'key, 'result> => fullQueryResult<'result> = "useQuery"

@get external fullRefetch: fullQueryResult<'result> => unit => promise<unknown> = "refetch"
@get external fullRawReason: fullQueryResult<'result> => JsPromise.reason = "error"

@get
external mutationRawReason: variableMutationResult<'vars, 'result> => JsPromise.reason = "error"

type lifecycleMutationOptions<'variables, 'result, 'success> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => 'success,
  onMutate: unit => unit,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useLifecycleMutation: lifecycleMutationOptions<
  'variables,
  'result,
  'success,
> => variableMutationResult<'variables, 'result> = "useMutation"

type variableLifecycleOptions<'variables, 'result> = {
  onMutate: 'variables => unit,
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => unit,
  onError: (JsPromise.reason, 'variables) => unit,
}

@module("@tanstack/react-query")
external useVariableLifecycleMutation: variableLifecycleOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

// These getter projections preserve the original eager reads of TanStack tracked
// query/mutation fields, and capture callback values rather than rebinding this.
@get external fullDataObserved: fullQueryResult<'result> => Nullable.t<'result> = "data"
// TanStack query data is undefined until available; do not normalize the raw option.
@get external fullDataOption: fullQueryResult<'result> => option<'result> = "data"
@get external fullPlaceholderObserved: fullQueryResult<'result> => bool = "isPlaceholderData"
@get external fullErrorObserved: fullQueryResult<'result> => Nullable.t<unknown> = "error"
@get external fullRefetchObserved: fullQueryResult<'result> => unit => promise<unknown> = "refetch"

@get
external infiniteDataObserved: infiniteQueryResult<'page> => Nullable.t<infiniteData<'page>> =
  "data"

@get external infiniteErrorObserved: infiniteQueryResult<'page> => Nullable.t<unknown> = "error"

@get
external infiniteRefetchObserved: infiniteQueryResult<'page> => unit => promise<unknown> = "refetch"

@get
external infiniteFetchNextObserved: infiniteQueryResult<'page> => unit => promise<unknown> =
  "fetchNextPage"

@get
external infiniteFetchingNextObserved: infiniteQueryResult<'page> => bool = "isFetchingNextPage"

@get
external variableDataObserved: variableMutationResult<'variables, 'result> => Nullable.t<'result> =
  "data"

@get
external variableMutateObserved: variableMutationResult<'variables, 'result> => 'variables => unit =
  "mutate"

@get
external variableResetObserved: variableMutationResult<'variables, 'result> => unit => unknown =
  "reset"

@get
external variablePendingObserved: variableMutationResult<'variables, 'result> => bool = "isPending"

@get
external variableErrorObserved: variableMutationResult<'variables, 'result> => Nullable.t<unknown> =
  "error"

@get external fullLoadingObserved: fullQueryResult<'result> => bool = "isLoading"

// Unlike onMutate, these optional lifecycle stages need not create a preceding
// awaited preparation step. The callbacks receive the original variables.
type mutationWithVariableCallbacks<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => unit,
  onError: (JsPromise.reason, 'variables) => unit,
}

@module("@tanstack/react-query")
external useMutationWithVariableCallbacks: mutationWithVariableCallbacks<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

// A mutation filter may compare the actual submitted variables by identity.
type pendingMutationState<'variables> = {variables: Nullable.t<'variables>}
type pendingMutation<'variables> = {state: pendingMutationState<'variables>}

type pendingMutationFilter<'variables> = {
  mutationKey: array<string>,
  predicate: pendingMutation<'variables> => bool,
}

@module("@tanstack/react-query")
external useIsMutating: pendingMutationFilter<'variables> => float = "useIsMutating"

@get
external callbackMutate: callbackMutationResult<'variables> => ('variables, errorCallback) => unit =
  "mutate"

@get external callbackMutationPending: callbackMutationResult<'variables> => bool = "isPending"

@get
external variableMutateRawObserved: variableMutationResult<
  'variables,
  'result,
> => 'variables => unknown = "mutate"

type queryContext<'meta>
@get external queryMeta: queryContext<'meta> => Nullable.t<'meta> = "meta"
@set external setQueryMeta: (queryContext<'meta>, 'meta) => unit = "meta"

type contextualQueryOptions<'key, 'result, 'meta> = {
  enabled: bool,
  queryKey: 'key,
  queryFn: queryContext<'meta> => promise<'result>,
  placeholderData: unit => option<'result>,
  select: 'result => 'result,
}

@module("@tanstack/react-query")
external useContextualQuery: contextualQueryOptions<'key, 'result, 'meta> => fullQueryResult<
  'result,
> = "useQuery"

@get external fullFetchingObserved: fullQueryResult<'result> => bool = "isFetching"
@get external fullErrorFlagObserved: fullQueryResult<'result> => bool = "isError"
@get external fullSuccessObserved: fullQueryResult<'result> => bool = "isSuccess"

@get
external fullStatusObserved: fullQueryResult<'result> => [#pending | #error | #success] = "status"

@get
external fullNullableReasonObserved: fullQueryResult<'result> => Nullable.t<JsPromise.reason> =
  "error"

type nullablePlaceholderOptions<'key, 'record> = {
  enabled: bool,
  queryKey: 'key,
  placeholderData: Nullable.t<'record>,
  staleTime: float,
  queryFn: unit => promise<Null.t<'record>>,
}

@module("@tanstack/react-query")
external useNullablePlaceholderQuery: nullablePlaceholderOptions<'key, 'record> => fullQueryResult<
  Null.t<'record>,
> = "useQuery"

@get external fullNullResultData: fullQueryResult<Null.t<'a>> => Nullable.t<'a> = "data"

type asyncSuccessMutationOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => promise<unit>,
}

@module("@tanstack/react-query")
external useAsyncSuccessMutation: asyncSuccessMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

type variableSuccessErrorOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: unit => unit,
  onError: (JsPromise.reason, 'variables) => unit,
}

@module("@tanstack/react-query")
external useVariableSuccessErrorMutation: variableSuccessErrorOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

type asyncSuccessVariableErrorSettledOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: ('result, 'variables) => promise<unit>,
  onError: (JsPromise.reason, 'variables) => unit,
  onSettled: unit => unit,
}

@module("@tanstack/react-query")
external useAsyncSuccessVariableErrorSettledMutation: asyncSuccessVariableErrorSettledOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

@get
external variableMutateAsyncObserved: variableMutationResult<
  'variables,
  'result,
> => 'variables => promise<'result> = "mutateAsync"

@send
external prefetchQuery: (client, staleQueryOptions<'key, 'result>) => promise<unit> =
  "prefetchQuery"

@obj
external prefetchOptions: (
  ~queryKey: 'key,
  ~queryFn: unit => promise<'result>,
  ~staleTime: float,
) => staleQueryOptions<'key, 'result> = ""

type optionalEnabledQueryOptions<'key, 'data> = {
  queryKey: 'key,
  queryFn: unit => promise<'data>,
  @as("enabled") optionalEnabled: option<bool>,
}

@module("@tanstack/react-query")
external useOptionalEnabledQuery: optionalEnabledQueryOptions<'key, 'data> => queryResultWithError<
  'data,
> = "useQuery"

type syncOptimisticErrorOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onMutate: 'variables => unit,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useSyncOptimisticErrorMutation: syncOptimisticErrorOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

type syncOptionalSuccessMutationOptions<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onMutate: 'variables => unit,
  @as("onSuccess") optionalSuccess: Nullable.t<unit => unit>,
  onError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useSyncOptionalSuccessMutation: syncOptionalSuccessMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

type retryVariableOptions<'variables, 'result> = {
  mutationKey?: array<string>,
  retry: int,
  mutationFn: 'variables => promise<'result>,
}

@module("@tanstack/react-query")
external useRetryVariableMutation: retryVariableOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

module Dedicated = {
  // A custom query client with manually managed garbage collection.
  type gcOptions = {gcTime: float}
  type defaultQueryOptions = {queries: gcOptions}
  type clientOptions = {defaultOptions: defaultQueryOptions}

  @module("@tanstack/react-query") @new
  external makeConfiguredClient: clientOptions => client = "QueryClient"

  type cachedQueryState = {dataUpdatedAt: float}
  @send external getQueryState: (client, 'key) => option<cachedQueryState> = "getQueryState"
  @send external getQueryDataOptional: (client, 'key) => option<'data> = "getQueryData"
  type exactKeyOptions<'key> = {queryKey: 'key, exact: bool}
  @send external removeQueries: (client, exactKeyOptions<'key>) => unit = "removeQueries"
  @send external clear: client => unit = "clear"

  type customQueryResult<'data> = {
    data: option<'data>,
    refetch: unit => promise<unknown>,
    status: [#pending | #error | #success],
    errorUpdatedAt: float,
  }

  type customInitialValueOptions<'key, 'data> = {
    staleTime: float,
    initialData: option<'data>,
    initialDataUpdatedAt: unit => option<float>,
    queryKey: 'key,
    queryFn: unit => promise<'data>,
  }

  @module("@tanstack/react-query")
  external useCustomInitialValueQuery: (
    customInitialValueOptions<'key, 'data>,
    client,
  ) => customQueryResult<'data> = "useQuery"

  type customInitialQueryOptions<'key, 'data> = {
    enabled: bool,
    initialData: unit => option<'data>,
    queryKey: 'key,
    queryFn: unit => promise<'data>,
  }

  @module("@tanstack/react-query")
  external useCustomInitialQuery: (
    customInitialQueryOptions<'key, 'data>,
    client,
  ) => customQueryResult<'data> = "useQuery"

  type customRetryOptions<'key, 'data> = {
    retry: (float, JsPromise.reason) => bool,
    enabled: bool,
    initialData: unit => option<'data>,
    queryKey: 'key,
    retryOnMount: bool,
    queryFn: unit => promise<'data>,
  }

  @module("@tanstack/react-query")
  external useCustomRetryQuery: (
    customRetryOptions<'key, 'data>,
    client,
  ) => customQueryResult<'data> = "useQuery"

  type fetchRetryOptions<'key, 'data> = {
    retry: (float, JsPromise.reason) => bool,
    queryKey: 'key,
    queryFn: unit => promise<'data>,
  }

  @send
  external fetchRetryQuery: (client, fetchRetryOptions<'key, 'data>) => promise<'data> =
    "fetchQuery"

  type customSelectedOptions<'key, 'data, 'selected> = {
    enabled: bool,
    initialData: option<'data>,
    queryKey: 'key,
    queryFn: unit => option<'data>,
    select: 'data => option<'selected>,
  }

  @module("@tanstack/react-query")
  external useCustomSelectedQuery: (
    customSelectedOptions<'key, 'data, 'selected>,
    client,
  ) => customQueryResult<'selected> = "useQuery"

  @module("@tanstack/react-query") @scope("focusManager")
  external subscribeFocus: (unit => unit) => unit => unit = "subscribe"

  @module("@tanstack/react-query") @scope("focusManager")
  external isFocused: unit => bool = "isFocused"
}

@get external fullPendingObserved: fullQueryResult<'result> => bool = "isPending"

// A successful null value is valid data; undefined still represents no data.
@module("@tanstack/react-query")
external useEnabledNullableStaleQuery: enabledStaleQueryOptions<
  'key,
  Null.t<'record>,
> => observedQueryResult<'record> = "useQuery"

@send
external ensureStaleQueryData: (client, staleQueryOptions<'key, 'result>) => promise<'result> =
  "ensureQueryData"

// The explicit undefined enabled flag is observable when TanStack defaults are merged.
type optionalEnabledStaleQueryOptions<'key, 'result> = {
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
  enabled: option<bool>,
}

@module("@tanstack/react-query")
external useOptionalEnabledStaleQuery: optionalEnabledStaleQueryOptions<
  'key,
  'result,
> => fullQueryResult<'result> = "useQuery"

@get external fullDefaultError: fullQueryResult<'result> => Null.t<JsError.t> = "error"

// Native TanStack selection, with optional focus behavior kept as raw undefined.
type selectedStaleQueryOptions<'key, 'response, 'data> = {
  enabled: bool,
  refetchOnWindowFocus: option<bool>,
  staleTime: float,
  queryKey: 'key,
  queryFn: unit => promise<'response>,
  select: 'response => 'data,
}

@module("@tanstack/react-query")
external useSelectedStaleQuery: selectedStaleQueryOptions<
  'key,
  'response,
  'data,
> => fullQueryResult<'data> = "useQuery"

@get external fullRefetchingObserved: fullQueryResult<'result> => bool = "isRefetching"

type optionalCallbackMutation<'variables, 'result> = {
  @as("mutationFn") run: 'variables => promise<'result>,
  @as("onSuccess") success?: unit => unit,
  @as("onError") failure?: unit => unit,
}

@module("@tanstack/react-query")
external useMutationWithOptionalCallbacks: optionalCallbackMutation<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

// Typed filters for cache scans driven by the existing TanStack query objects.
type predicateOptions = {predicate: query => bool}
@get external queryKey: query => array<unknown> = "queryKey"
type cacheState<'data> = {@as("data") cacheData: Nullable.t<'data>}
@get external queryState: query => cacheState<'data> = "state"
@send external invalidateMatching: (client, predicateOptions) => promise<unit> = "invalidateQueries"

@send
external updateMatching: (
  client,
  predicateOptions,
  Nullable.t<'result> => Nullable.t<'result>,
) => array<(queryKey, Nullable.t<'result>)> = "setQueriesData"

type initialValueOptions<'key, 'result> = {
  @as("queryKey") initialValueKey: 'key,
  @as("queryFn") initialValueRun: unit => promise<'result>,
  @as("initialData") initialValue: option<'result>,
  @as("staleTime") initialValueStaleTime: float,
  @as("enabled") initialValueEnabled: bool,
}

@module("@tanstack/react-query")
external useInitialValueQuery: initialValueOptions<'key, 'result> => observedQueryResult<'result> =
  "useQuery"

// onMutate can return a synchronous optional snapshot, unlike the async-prepared
// mutation options above. Keep the actual native callbacks and their results.
type syncOptimisticOptions<'variables, 'result, 'context> = {
  @as("mutationFn") runOptimistic: 'variables => promise<'result>,
  @as("onMutate") prepareOptimistic: 'variables => option<'context>,
  @as("onSuccess") commitOptimistic: 'result => unit,
  @as("onError") failOptimistic: (JsPromise.reason, 'variables, option<'context>) => unit,
}

@module("@tanstack/react-query")
external useSyncOptimisticMutation: syncOptimisticOptions<
  'variables,
  'result,
  'context,
> => variableMutationResult<'variables, 'result> = "useMutation"

type placeholderValueOptions<'key, 'result> = {
  @as("queryKey") valuePlaceholderKey: 'key,
  @as("queryFn") valuePlaceholderRun: unit => promise<'result>,
  @as("staleTime") valuePlaceholderStaleTime: float,
  @as("placeholderData") valuePlaceholder: option<'result>,
}

@module("@tanstack/react-query")
external usePlaceholderValueQuery: placeholderValueOptions<'key, 'result> => observedQueryResult<
  'result,
> = "useQuery"

type syncSnapshotErrorOptions<'variables, 'result, 'context> = {
  @as("mutationFn") runOptimisticError: 'variables => promise<'result>,
  @as("onMutate") prepareOptimisticError: 'variables => option<'context>,
  @as("onError") failOptimisticError: (JsPromise.reason, 'variables, option<'context>) => unit,
}

@module("@tanstack/react-query")
external useSyncSnapshotErrorMutation: syncSnapshotErrorOptions<
  'variables,
  'result,
  'context,
> => variableMutationResult<'variables, 'result> = "useMutation"

type syncVariableSnapshotOptions<'variables, 'result, 'context> = {
  @as("mutationFn") runVariableSnapshot: 'variables => promise<'result>,
  @as("onMutate") prepareVariableSnapshot: 'variables => option<'context>,
  @as("onSuccess") commitVariableSnapshot: ('result, 'variables) => unit,
  @as("onError") failVariableSnapshot: (JsPromise.reason, 'variables, option<'context>) => unit,
}

@module("@tanstack/react-query")
external useSyncVariableSnapshotMutation: syncVariableSnapshotOptions<
  'variables,
  'result,
  'context,
> => variableMutationResult<'variables, 'result> = "useMutation"

type syncKeyedSnapshotOptions<'key, 'variables, 'result, 'context> = {
  @as("mutationKey") snapshotMutationKey: 'key,
  @as("mutationFn") runKeyedSnapshot: 'variables => promise<'result>,
  @as("onMutate") prepareKeyedSnapshot: 'variables => option<'context>,
  @as("onSuccess") commitKeyedSnapshot: 'result => unit,
  @as("onError") failKeyedSnapshot: (JsPromise.reason, 'variables, option<'context>) => unit,
}

@module("@tanstack/react-query")
external useSyncKeyedSnapshotMutation: syncKeyedSnapshotOptions<
  'key,
  'variables,
  'result,
  'context,
> => variableMutationResult<'variables, 'result> = "useMutation"

type keyPredicateOptions<'key> = {
  @as("queryKey") matchingKey: 'key,
  @as("predicate") keyPredicate: query => bool,
}

@send
external updateMatchingKey: (
  client,
  keyPredicateOptions<'key>,
  Nullable.t<'result> => Nullable.t<'result>,
) => array<(queryKey, Nullable.t<'result>)> = "setQueriesData"

// Both native lifecycle callbacks use only the result/rejection, not variables.
type resultCallbackMutationOptions<'variables, 'result> = {
  @as("mutationFn") runResult: 'variables => promise<'result>,
  @as("onSuccess") resultSuccess: 'result => unit,
  @as("onError") resultError: JsPromise.reason => unit,
}

@module("@tanstack/react-query")
external useResultCallbackMutation: resultCallbackMutationOptions<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

// Query-cache listeners receive events for every query; inspect the key before
// reading the generic cache state for a known query family.
type cacheEvent = {@as("type") cacheEventType: string, @as("query") cacheEventQuery: query}
@send external subscribeCache: (queryCache, cacheEvent => unit) => unit => unit = "subscribe"

// Preserve optional native callbacks directly (including any additional
// arguments the real TanStack lifecycle passes at call time).
type optionalResultCallbacks<'variables, 'result> = {
  @as("mutationFn") mutationRun: 'variables => promise<'result>,
  @as("onSuccess") mutationSuccess: option<('result, 'variables) => unit>,
  @as("onError") mutationFailure: option<JsPromise.reason => unit>,
}

@module("@tanstack/react-query")
external useOptionalResultCallbacksMutation: optionalResultCallbacks<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"

// A persisted selected query with its own structural-sharing implementation.
type persistedSelectedQueryOptions<'key, 'result> = {
  @as("queryKey") persistedKey: 'key,
  @as("staleTime") persistedStaleTime: float,
  @as("gcTime") persistedGcTime: float,
  @as("refetchOnWindowFocus") persistedFocus: bool,
  @as("queryFn") persistedQuery: unit => promise<'result>,
  @as("structuralSharing") persistedSharing: (option<'result>, 'result) => 'result,
  @as("select") persistedSelect: 'result => 'result,
}

@module("@tanstack/react-query")
external usePersistedSelectedQuery: persistedSelectedQueryOptions<'key, 'result> => fullQueryResult<
  'result,
> = "useQuery"

type focusPlaceholderQueryOptions<'key, 'result> = {
  @as("staleTime") focusPlaceholderStaleTime: float,
  refetchOnWindowFocus: bool,
  @as("queryKey") focusPlaceholderKey: 'key,
  @as("queryFn") focusPlaceholderRun: unit => promise<'result>,
  @as("placeholderData") focusPlaceholder: unit => option<'result>,
  @as("enabled") focusPlaceholderEnabled: bool,
}

@module("@tanstack/react-query")
external useFocusPlaceholderQuery: focusPlaceholderQueryOptions<'key, 'result> => fullQueryResult<
  'result,
> = "useQuery"

type keepData<'result> = option<'result> => option<'result>
@module("@tanstack/react-query") external keepLatestData: keepData<'result> = "keepPreviousData"

type previousPlaceholderQueryOptions<'key, 'result> = {
  @as("enabled") previousPlaceholderEnabled: bool,
  @as("staleTime") previousPlaceholderStaleTime: float,
  @as("queryKey") previousPlaceholderKey: 'key,
  @as("queryFn") previousPlaceholderRun: unit => promise<'result>,
  @as("placeholderData") previousPlaceholder: option<keepData<'result>>,
}

@module("@tanstack/react-query")
external usePreviousPlaceholderQuery: previousPlaceholderQueryOptions<
  'key,
  'result,
> => fullQueryResult<'result> = "useQuery"

@send external fetchQuery: (client, queryOptions<'data>) => promise<'data> = "fetchQuery"

// An infinite query whose observer selection changes the complete data shape.
module SelectedInfinite = {
  type selectedInfiniteOptions<'key, 'page, 'param, 'raw, 'data> = {
    enabled: bool,
    staleTime: float,
    queryKey: 'key,
    queryFn: pageParam<'param> => promise<'page>,
    initialPageParam: 'param,
    getNextPageParam: 'page => 'param,
    select: 'raw => 'data,
  }

  type selectedInfiniteResult<'data>
  type fetchNextOptions = {cancelRefetch?: bool, throwOnError?: bool}

  @module("@tanstack/react-query")
  external useSelectedInfiniteQuery: selectedInfiniteOptions<
    'key,
    'page,
    'param,
    'raw,
    'data,
  > => selectedInfiniteResult<'data> = "useInfiniteQuery"

  @get @return(nullable)
  external selectedInfiniteData: selectedInfiniteResult<'data> => option<'data> = "data"

  @get external selectedIsLoading: selectedInfiniteResult<'data> => bool = "isLoading"
  @get external selectedError: selectedInfiniteResult<'data> => Nullable.t<unknown> = "error"

  @get external selectedIsFetching: selectedInfiniteResult<'data> => bool = "isFetching"
  @get external selectedIsFetched: selectedInfiniteResult<'data> => bool = "isFetched"
  @get external selectedIsError: selectedInfiniteResult<'data> => bool = "isError"

  @get
  external selectedRawError: selectedInfiniteResult<'data> => Nullable.t<JsPromise.reason> = "error"

  @get
  external selectedRefetch: selectedInfiniteResult<'data> => unit => promise<
    selectedInfiniteResult<'data>,
  > = "refetch"

  @get external selectedHasNextPage: selectedInfiniteResult<'data> => bool = "hasNextPage"

  @get
  external selectedIsFetchingNextPage: selectedInfiniteResult<'data> => bool = "isFetchingNextPage"

  @get
  external selectedFetchNextPage: selectedInfiniteResult<'data> => unit => promise<
    selectedInfiniteResult<'data>,
  > = "fetchNextPage"

  @get
  external selectedFetchNextPageUnknown: selectedInfiniteResult<'data> => unit => promise<unknown> =
    "fetchNextPage"

  @send
  external fetchSelectedNextPage: (
    selectedInfiniteResult<'data>,
    fetchNextOptions,
  ) => promise<selectedInfiniteResult<'data>> = "fetchNextPage"

  @send
  external fetchSelectedNextPageDefault: selectedInfiniteResult<'data> => promise<
    selectedInfiniteResult<'data>,
  > = "fetchNextPage"
}

@send external resetMatching: (client, predicateOptions) => promise<unit> = "resetQueries"

// Compare-and-swap clients inspect the native query fetch state. fetchMeta is
// explicitly null for ordinary top fetches and carries fetchMore for paging.
module FetchState = {
  type status = [#pending | #success | #error]
  type fetchStatus = [#idle | #fetching | #paused]

  type state = {
    status: status,
    fetchStatus: fetchStatus,
    fetchMeta: Nullable.t<{fetchMore?: unknown}>,
  }

  @send external get: (client, 'key) => option<state> = "getQueryState"
  type exactOptions<'key> = {queryKey: 'key, exact: bool}
  @send external cancelExact: (client, exactOptions<'key>) => promise<unit> = "cancelQueries"
}

@get external isLoadingWithError: queryResultWithError<'a> => bool = "isLoading"

@get external pagedIsFetched: pagedInfiniteQueryResult<'data> => bool = "isFetched"
@get external pagedIsError: pagedInfiniteQueryResult<'data> => bool = "isError"
@get external pagedError: pagedInfiniteQueryResult<'data> => Nullable.t<JsPromise.reason> = "error"
@get external pagedHasNextPage: pagedInfiniteQueryResult<'data> => bool = "hasNextPage"

@get
external pagedIsFetchingNextPage: pagedInfiniteQueryResult<'data> => bool = "isFetchingNextPage"

@get
external pagedRefetch: pagedInfiniteQueryResult<'data> => unit => promise<pagedFetchResult<'data>> =
  "refetch"

type signalContext = {signal: Abort.signal}

type selectedRetrySignalOptions<'key, 'response, 'data> = {
  enabled?: bool,
  staleTime?: float,
  queryKey: 'key,
  retry: int,
  queryFn: signalContext => promise<'response>,
  select: 'response => 'data,
}

@module("@tanstack/react-query")
external useSelectedRetrySignalQuery: selectedRetrySignalOptions<
  'key,
  'response,
  'data,
> => fullQueryResult<'data> = "useQuery"

@send external removeQueries: (client, keyOptions<'key>) => unit = "removeQueries"

// Native TanStack passes the prior page index as the third pagination argument.
type indexedInfiniteOptions<'key, 'page> = {
  enabled: bool,
  staleTime: float,
  queryKey: 'key,
  queryFn: pageParam<int> => promise<'page>,
  initialPageParam: int,
  getNextPageParam: ('page, array<'page>, int) => option<int>,
}

@module("@tanstack/react-query")
external useIndexedInfiniteQuery: indexedInfiniteOptions<'key, 'page> => infiniteQueryResult<
  'page,
> = "useInfiniteQuery"

type cachedQueryOptions<'key, 'result> = {
  queryKey: 'key,
  staleTime: float,
  gcTime: float,
  queryFn: unit => promise<'result>,
}

@send
external fetchCachedQuery: (client, cachedQueryOptions<'key, 'result>) => promise<'result> =
  "fetchQuery"

// Native query observer passes the prior query alongside its cached data.
type keyedQuery<'key> = {queryKey: 'key}

type previousSignalOptions<'key, 'result> = {
  @as("queryKey") previousSignalKey: 'key,
  @as("enabled") previousSignalEnabled: bool,
  @as("staleTime") previousSignalStaleTime: float,
  @as("queryFn") previousSignalRun: signalContext => promise<'result>,
  @as("placeholderData")
  previousSignalPlaceholder?: (option<'result>, option<keyedQuery<'key>>) => option<'result>,
}

@module("@tanstack/react-query")
external usePreviousSignalQuery: previousSignalOptions<'key, 'result> => observedQueryResult<
  'result,
> = "useQuery"

// Native selected query with previous-data retention and raw observer state.
type selectedPreviousOptions<'key, 'result> = {
  @as("staleTime") selectedPreviousStaleTime: float,
  @as("queryKey") selectedPreviousKey: 'key,
  @as("queryFn") selectedPreviousRun: unit => promise<'result>,
  @as("select") selectedPreviousSelect: 'result => 'result,
  @as("placeholderData") selectedPreviousPlaceholder?: option<'result> => option<'result>,
}

@module("@tanstack/react-query")
external useSelectedPreviousStaleQuery: selectedPreviousOptions<
  'key,
  'result,
> => observedQueryResult<'result> = "useQuery"

@get external observedSuccess: observedQueryResult<'result> => bool = "isSuccess"

@get external observedPlaceholder: observedQueryResult<'result> => bool = "isPlaceholderData"

@send external mount: client => unit = "mount"
@send external unmount: client => unit = "unmount"

type pollingState = {status: [#pending | #error | #success]}
type pollingQuery = {state: pollingState}

type dedicatedPollingOptions<'data> = {
  staleTime: float,
  queryKey: array<string>,
  refetchInterval: pollingQuery => float,
  queryFn: unit => promise<'data>,
}

@module("@tanstack/react-query")
external useDedicatedPollingQuery: (
  dedicatedPollingOptions<'data>,
  client,
) => fullQueryResult<'data> = "useQuery"

type applicationQueryDefaults = {refetchOnWindowFocus: bool, structuralSharing: bool, retry: bool}
type applicationDefaultOptions = {queries: applicationQueryDefaults}
type applicationClientOptions = {defaultOptions: applicationDefaultOptions}

@module("@tanstack/react-query") @new
external makeApplicationClient: applicationClientOptions => client = "QueryClient"

module Online = {
  @module("@tanstack/react-query") @scope("onlineManager")
  external setOnline: bool => unit = "setOnline"

  @module("@tanstack/react-query") @scope("onlineManager")
  external isOnline: unit => bool = "isOnline"
}

module Focus = {
  @module("@tanstack/react-query") @scope("focusManager")
  external setFocused: bool => unit = "setFocused"

  @module("@tanstack/react-query") @scope("focusManager")
  external setEventListener: ((unit => unit) => option<unit => unit>) => unit = "setEventListener"
}

type enabledFocusOptions<'key, 'result> = {
  enabled: bool,
  refetchOnWindowFocus: bool,
  queryKey: 'key,
  queryFn: unit => promise<'result>,
}

@module("@tanstack/react-query")
external useEnabledFocusQuery: enabledFocusOptions<'key, 'result> => fullQueryResult<'result> =
  "useQuery"

@get external infiniteReason: infiniteQueryResult<'page> => Nullable.t<JsPromise.reason> = "error"

@send external resetAllQueries: client => promise<unit> = "resetQueries"

// Native TanStack Query waits for invalidation after a successful mutation;
// optional observer callbacks retain their original undefined representation.
type asyncSuccessOptionalCallbacks<'variables, 'result> = {
  mutationFn: 'variables => promise<'result>,
  onSuccess: unit => promise<unit>,
  onError: option<JsPromise.reason => unit>,
  onSettled: option<unit => unit>,
}

@module("@tanstack/react-query")
external useAsyncSuccessOptionalCallbacksMutation: asyncSuccessOptionalCallbacks<
  'variables,
  'result,
> => variableMutationResult<'variables, 'result> = "useMutation"
