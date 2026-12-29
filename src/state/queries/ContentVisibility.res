module Client = RescriptAtproto.Client

type record = {
  @as("$type") tag: [#"app.bsky.actor.contentVisibilityDeclaration"],
  hideFromAlgorithmicRecommendations: bool,
}

type fields = {hideFromAlgorithmicRecommendations: bool}
type queryInput = {did: string}
type snapshot = {previous: Nullable.t<record>}
type visibilityMetric = {hide: bool}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external schema: Client.recordSchema<record> = "contentVisibilityDeclaration"

@send external parse: (Client.recordSchema<record>, record) => record = "$parse"
@send external build: (Client.recordSchema<record>, fields) => record = "$build"

let contentVisibilityQueryKey = did =>
  StructuredQueryKey.createQueryKey("content-visibility", ({did: did}: queryInput), None)

let buildRecord = hideFromAlgorithmicRecommendations =>
  schema->build({hideFromAlgorithmicRecommendations: hideFromAlgorithmicRecommendations})

let useContentVisibilityQuery = () => {
  let client = SessionContexts.usePdsClient()
  let {currentAccount} = SessionContexts.useSession()
  let did = currentAccount->Option.map(account => account.did)
  let queryKey = contentVisibilityQueryKey(did->Option.getOr(""))
  // Keep the one native await and raw rejection/parse exception semantics.
  let queryFn = NativeControl.createPreparedAwaitRecovery(
    _ => (),
    _ => None,
    (_, _) => (),
    _ => client->Client.get(schema, {repo: Option.getUnsafe(did), rkey: "self"}),
    (_, response) => schema->parse(response.value),
    (_, reason) =>
      if XrpcErrorPolicy.isRecordNotFoundError(JsValue.toUnknown(reason)) {
        buildRecord(false)
      } else {
        JsExn.throw(reason)
      },
  )
  ReactQuery.useEnabledQuery({
    queryKey,
    queryFn,
    enabled: did->Option.mapOr(false, value => value !== ""),
  })
}

let useContentVisibilityMutation = () => {
  let analytics = Analytics.useAnalytics()
  let client = SessionContexts.usePdsClient()
  let {currentAccount} = SessionContexts.useSession()
  let queryClient = ReactQuery.useQueryClient()
  let did = currentAccount->Option.map(account => account.did)
  let queryKey = contentVisibilityQueryKey(did->Option.getOr(""))
  ReactQuery.useOptimisticMutation({
    mutationFn: async hideFromAlgorithmicRecommendations => {
      let did = switch did {
      | Some(did) if did != "" => did
      | _ => JsExn.throw(JsError.make("Not signed in"))
      }
      let record = buildRecord(hideFromAlgorithmicRecommendations)
      let _ = await client->Client.put(schema, record, {repo: did, rkey: "self"})
      record
    },
    onMutate: async hide => {
      await ReactQuery.cancelQueries(queryClient, {queryKey: queryKey})
      let previous: Nullable.t<record> = ReactQuery.getQueryData(queryClient, queryKey)
      ReactQuery.setQueryData(queryClient, queryKey, buildRecord(hide))->ignore
      {previous: previous}
    },
    onError: (_error, _variables, context: Nullable.t<snapshot>) => {
      let previous = switch context {
      | Nullable.Value(context) => context.previous
      | _ => Nullable.undefined
      }
      ReactQuery.setQueryData(queryClient, queryKey, previous)->ignore
      Toast.show(React.string(Lingui.t`Failed to update content visibility`), None)
    },
    onSuccess: (_record, hide) =>
      Analytics.metricWithoutMetadata(
        analytics :> Analytics.baseContext,
        "contentVisibility:algorithmicRecommendations:change",
        {hide: hide},
      ),
    onSettled: _ => ReactQuery.invalidateQueries(queryClient, {queryKey: queryKey})->ignore,
  })
}
