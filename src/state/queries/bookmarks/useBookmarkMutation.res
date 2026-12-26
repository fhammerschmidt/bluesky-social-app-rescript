module PostView = RescriptAtproto.PostView
module Client = RescriptAtproto.Client

@tag("action")
type mutationArgs =
  | @as("create") Create({post: PostView.t})
  | @as("delete") Delete({uri: string})

type createParams = {uri: string, cid: string}
type deleteParams = {uri: string}

@module("#/lexicons") @scope(("app", "bsky", "bookmark"))
external createBookmark: Client.method<createParams, unit> = "createBookmark"

@module("#/lexicons") @scope(("app", "bsky", "bookmark"))
external deleteBookmark: Client.method<deleteParams, unit> = "deleteBookmark"

type logInfo = {bookmarkAction: [#create | #delete], safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logInfo) => unit = "error"
@get external rawPost: mutationArgs => PostView.t = "post"
@get external rawUri: mutationArgs => string = "uri"
@get external rawAction: mutationArgs => [#create | #delete] = "action"

let useBookmarkMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useMutationWithVariableCallbacks({
    mutationFn: async args => {
      // The external JS options read action again on the delete branch.
      if rawAction(args) == #create {
        PostShadow.updatePostShadow(
          queryClient,
          PostView.uri(rawPost(args)),
          {bookmarked: Nullable.make(true)},
        )

        (
          await Client.call(
            client,
            createBookmark,
            {uri: PostView.uri(rawPost(args)), cid: PostView.cid(rawPost(args))},
          )
        )->ignore
      } else if rawAction(args) == #delete {
        PostShadow.updatePostShadow(queryClient, rawUri(args), {bookmarked: Nullable.make(false)})
        (await Client.call(client, deleteBookmark, {uri: rawUri(args)}))->ignore
      }
    },
    onSuccess: (_, args) => {
      if rawAction(args) == #create {
        UseBookmarksQuery.optimisticallySaveBookmark(queryClient, rawPost(args))->ignore
      } else if rawAction(args) == #delete {
        UseBookmarksQuery.optimisticallyDeleteBookmark(queryClient, {uri: rawUri(args)})->ignore
      }
    },
    onError: (error, args) => {
      if rawAction(args) == #create {
        PostShadow.updatePostShadow(
          queryClient,
          PostView.uri(rawPost(args)),
          {bookmarked: Nullable.make(false)},
        )
      } else if rawAction(args) == #delete {
        PostShadow.updatePostShadow(queryClient, rawUri(args), {bookmarked: Nullable.make(true)})
      }
      if !NetworkError.isNetworkError(JsValue.toUnknown(error)) {
        logError("bookmark mutation failed", {bookmarkAction: rawAction(args), safeMessage: error})
      }
    },
  })
}
