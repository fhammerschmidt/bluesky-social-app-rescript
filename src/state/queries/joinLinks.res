module Types = GroupChatQueryTypes
module Client = RescriptAtproto.Client
module Lex = LexiconBindings

type previewData = Types.previewData
type keyArgs = {codes: array<string>, hasSession: bool}
type persisted = {persistedVersion: int}
let joinLinkPreviewQueryKeyRoot = "join-link-preview"

@module("#/state/queries/util")
external createQueryKey: (string, keyArgs, persisted) => (string, keyArgs, persisted) =
  "createQueryKey"

let createJoinLinkPreviewQueryKey = (args: keyArgs) =>
  createQueryKey(joinLinkPreviewQueryKeyRoot, args, {persistedVersion: 1})

let isKnownJoinLinkPreview = preview =>
  Lex.isType(Types.activePreviewSchema, preview) ||
  Lex.isType(DmLexicon.disabledJoinLinkPreview, preview) ||
  Lex.isType(DmLexicon.invalidJoinLinkPreview, preview)

let hasRoot = query =>
  JsArray.getNullable(ReactQuery.queryKey(query), 0) ===
    Nullable.make(JsValue.toUnknown(joinLinkPreviewQueryKeyRoot))

let matchesCode = (code, query) => {
  if !hasRoot(query) {
    false
  } else {
    let args = JsArray.getNullable(ReactQuery.queryKey(query), 1)
    switch args {
    | Nullable.Value(args) =>
      let codes = JsObject.get(args, "codes")
      JsObject.isArray(codes) && JsArray.includesUnknown(codes, code)
    | _ => false
    }
  }
}

let invalidateJoinLinkPreviewsForCode = (queryClient, code) =>
  ReactQuery.invalidateMatching(queryClient, {predicate: matchesCode(code, _)})

let setJoinLinkPreviewRequestedForCode = (queryClient, code, requested) => {
  ReactQuery.updateMatching(queryClient, {predicate: matchesCode(code, _)}, (
    old: Nullable.t<previewData>,
  ) =>
    switch old {
    | Nullable.Value(old) =>
      Types.copyUpdate(old, () => {
        Types.joinLinkPreviews: old.joinLinkPreviews->JsArray.map(
          preview =>
            switch Lex.asType(Types.activePreviewSchema, preview) {
            | Nullable.Value(active) if active.code == code =>
              Types.copyUpdate(
                active,
                () => {
                  Types.updatedViewer: Types.copyUpdate(
                    active.viewer->Option.getOr({Types.requestedAt: None}),
                    () => {
                      Types.requestedAt: requested
                        ? Some(RescriptAtproto.Syntax.toDatetimeString(Date.make()))
                        : None,
                    },
                  ),
                },
              )->JsValue.toUnknown
            | _ => preview
            },
        ),
      })->Nullable.make
    | _ => old
    }
  )->ignore
}

let invalidateJoinLinkPreviewsForConvo = (queryClient, convoId) =>
  ReactQuery.invalidateMatching(
    queryClient,
    {
      predicate: query => {
        if !hasRoot(query) {
          false
        } else {
          let state: ReactQuery.cacheState<previewData> = ReactQuery.queryState(query)
          switch state.cacheData {
          | Nullable.Value(data) =>
            data.joinLinkPreviews->Array.some(preview =>
              switch Lex.asType(Types.activePreviewSchema, preview) {
              | Nullable.Value(active) => active.convoId == convoId
              | _ => false
              }
            )
          | _ => false
          }
        }
      },
    },
  )

let invalidateAllJoinLinkPreviews = queryClient =>
  ReactQuery.invalidateQueries(queryClient, {queryKey: [joinLinkPreviewQueryKeyRoot]})

type service = {service: string}
type clientOptions = {validateResponse: bool}
@module("#/lib/constants") external chatService: string = "CHAT_SERVICE"

@module("#/lib/lexClient")
external createPublicClient: (service, clientOptions) => Client.t = "createLexClient"

let publicChatClient = ref(None)

// Logged-out resolution talks directly to chat, without moving the session network signal.
let getPublicChatClient = () =>
  switch publicChatClient.contents {
  | Some(client) => client
  | None =>
    let client = createPublicClient({service: chatService}, {validateResponse: false})
    publicChatClient := Some(client)
    client
  }

let fetchJoinLinkPreviews = async (client, {codes, hasSession}: keyArgs) =>
  await Client.call(
    hasSession ? client : getPublicChatClient(),
    Types.getJoinLinkPreviews,
    {codes: codes},
  )

@module("#/state/queries/index") @scope(("STALE", "SECONDS"))
external fifteenSeconds: float = "FIFTEEN"

type queryProps = {
  codes?: array<string>,
  hasSession: bool,
  staleTime?: float,
  initialData?: previewData,
}

let useJoinLinkPreviewsQuery = (props: queryProps) => {
  let codes = props.codes
  let hasSession = props.hasSession
  let staleTime = props.staleTime
  let initialData = props.initialData
  let client = ListQueryContext.useChatClient()
  ReactQuery.useInitialValueQuery({
    initialValueKey: createJoinLinkPreviewQueryKey({codes: codes->Option.getOr([]), hasSession}),
    initialValueRun: React.useMemo3(() =>
      NativeControl.createPreparedAwaitRecovery(
        () => {
          if !JsValue.isTruthy(codes) {
            JsError.throwWithMessage("No invite code")
          }
          ({codes: codes->Option.getUnsafe, hasSession}: keyArgs)
        },
        _ => None,
        (_, _) => (),
        args => fetchJoinLinkPreviews(client, args),
        (_, data) => data,
        (_, reason) => {
          Types.logError("Failed to fetch join link preview", {safeMessage: reason})
          JsExn.throw(reason)
        },
      )
    , (client, codes, hasSession)),
    initialValueEnabled: codes->Option.map(items => items->Array.length > 0)->Option.getOr(false),
    initialValueStaleTime: staleTime->Option.getOr(ListQueryContext.oneMinute),
    initialValue: initialData,
  })
}

let usePrefetchJoinLinkPreviews = () => {
  let client = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  ({codes, hasSession}: keyArgs) =>
    ReactQuery.prefetchQuery(
      queryClient,
      {
        queryKey: createJoinLinkPreviewQueryKey({codes, hasSession}),
        queryFn: () => fetchJoinLinkPreviews(client, {codes, hasSession}),
        staleTime: fifteenSeconds,
      },
    )
}

type singleArgs = {code: string, hasSession: bool}

let useGetJoinLinkPreview = () => {
  let client = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  React.useMemo2(() =>
    NativeControl.createPreparedAwaitRecovery(
      (args: singleArgs) => args,
      _ => None,
      (_, _) => (),
      args =>
        ReactQuery.fetchStaleQuery(
          queryClient,
          {
            queryKey: createJoinLinkPreviewQueryKey({
              codes: [args.code],
              hasSession: args.hasSession,
            }),
            queryFn: () =>
              fetchJoinLinkPreviews(client, {codes: [args.code], hasSession: args.hasSession}),
            staleTime: fifteenSeconds,
          },
        ),
      (_, data) => {
        let found = JsArray.getNullable(data.joinLinkPreviews, 0)
        isKnownJoinLinkPreview(found) ? found->Nullable.toOption : None
      },
      (_, error) => {
        Types.logError("Failed to fetch join link preview", {safeMessage: error})
        None
      },
    )
  , (client, queryClient))
}
