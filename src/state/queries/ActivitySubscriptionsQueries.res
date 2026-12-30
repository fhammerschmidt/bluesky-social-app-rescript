module Client = RescriptAtproto.Client
let \"RQKEY_getActivitySubscriptions" = ProfileRelationCache.subscriptionsKey
let \"RQKEY_getNotificationDeclaration" = ["notification-declaration"]
let findAllProfilesInQueryData = ProfileRelationCache.findSubscriptions

type cursorParams = {cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external listActivitySubscriptions: Client.method<
  cursorParams,
  ProfileRelationCache.subscriptionsPage,
> = "listActivitySubscriptions"

let useActivitySubscriptionsQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY_getActivitySubscriptions",
    queryFn: async ({pageParam}) =>
      await client->Client.call(listActivitySubscriptions, {cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

type declaration = {
  @as("$type") tag: [#"app.bsky.notification.declaration"],
  allowSubscriptions: string,
}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external declaration: Client.recordSchema<declaration> = "declaration"

@module("#/lib/xrpcErrorPolicy")
external isRecordNotFoundError: JsPromise.reason => bool = "isRecordNotFoundError"

@get external requiredAccountDid: Nullable.t<ListQueryContext.account> => string = "did"
@module("#/components/Toast") external showText: string => unit = "show"

let useNotificationDeclarationQuery = () => {
  let client = ListQueryContext.usePdsClient()
  let {currentAccount} = ListQueryContext.useSession()
  ReactQuery.useQueryWithStatus({
    queryKey: \"RQKEY_getNotificationDeclaration",
    queryFn: NativeControl.createPreparedAwaitRecovery(
      () => (),
      _ => None,
      (_, _) => (),
      _ =>
        client->Client.get(declaration, {repo: requiredAccountDid(currentAccount), rkey: "self"}),
      (_, data) => data,
      (_, reason) =>
        if isRecordNotFoundError(reason) {
          {
            Client.value: {
              tag: #"app.bsky.notification.declaration",
              allowSubscriptions: "followers",
            },
          }
        } else {
          JsExn.throw(reason)
        },
    ),
  })
}

let useNotificationDeclarationMutation = () => {
  let client = ListQueryContext.usePdsClient()
  let {currentAccount} = ListQueryContext.useSession()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useSyncOptimisticErrorMutation({
    mutationFn: async value =>
      await client->Client.put(
        declaration,
        value,
        {repo: requiredAccountDid(currentAccount), rkey: "self"},
      ),
    onMutate: value =>
      queryClient
      ->ReactQuery.updateQueryData(\"RQKEY_getNotificationDeclaration", old =>
        switch old {
        | Nullable.Value(_) => Nullable.make({Client.value: value})
        | _ => old
        }
      )
      ->ignore,
    onError: _ => {
      showText(Lingui.t`Failed to update notification declaration`)
      queryClient
      ->ReactQuery.invalidateQueries({queryKey: \"RQKEY_getNotificationDeclaration"})
      ->ignore
    },
  })
}
