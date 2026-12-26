type props = {postUri: string, rootPostUri: string}
@get external postUri: props => string = "postUri"
@get external rootPostUri: props => string = "rootPostUri"
@module("#/state/queries") @scope(("STALE", "SECONDS")) external thirtySeconds: float = "THIRTY"
type getPostInput = {uri: string}

@module("#/state/queries/post")
external useGetPost: unit => getPostInput => promise<RescriptAtproto.PostView.t> = "useGetPost"

type logger
@get external analyticsLogger: PostUi.analytics => logger = "logger"
@send external logError: (logger, string, dict<unknown>) => unknown = "error"

let nullWhenAbsent = value =>
  switch value {
  | Nullable.Value(value) => Null.Value(value)
  | _ => Null.null
  }

let usePrefetchPostInteractionSettings =
  @directive("'use no memo'") input => {
    let postUri = postUri(input)
    let rootPostUri = rootPostUri(input)
    let analytics = PostUi.useAnalytics()
    let queryClient = ReactQuery.useQueryClient()
    let pdsClient = ListQueryContext.usePdsClient()
    let getPost = useGetPost()
    React.useMemo6(() =>
      NativeControl.createAwaitGuard(
        () =>
          Promise.all([
            ReactQuery.prefetchQuery(
              queryClient,
              ReactQuery.prefetchOptions(
                ~queryKey=Postgate.createPostgateQueryKey(postUri),
                ~queryFn=() =>
                  Postgate.getPostgateRecord({pdsClient, postUri})->JsPromise.thenMap(
                    nullWhenAbsent,
                  ),
                ~staleTime=thirtySeconds,
              ),
            ),
            ReactQuery.prefetchQuery(
              queryClient,
              ReactQuery.prefetchOptions(
                ~queryKey=Threadgate.createThreadgateViewQueryKey(rootPostUri),
                ~queryFn=async () => {
                  let post = await getPost({uri: rootPostUri})
                  PostPresentationUi.threadgate(post)->nullWhenAbsent
                },
                ~staleTime=thirtySeconds,
              ),
            ),
          ]),
        () => (),
        reason =>
          logError(
            analyticsLogger(analytics),
            "Failed to prefetch post interaction settings",
            dict{"safeMessage": JsPromise.rawMessage(reason)},
          )->ignore,
      )
    , (analytics, queryClient, pdsClient, postUri, rootPostUri, getPost))
  }
