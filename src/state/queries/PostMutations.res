module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView
module Profile = ProfileModeration

type logContext = [#FeedItem | #PostThreadItem | #Post | #ImmersiveVideo]
type via = PostActions.reference
type toggle<'state> = (unit => promise<'state>, unit => promise<'state>)

@module("#/analytics/metrics") external toClout: Nullable.t<float> => option<float> = "toClout"
@module("#/state/userActionHistory") external recordLike: array<string> => unit = "like"
@module("#/state/userActionHistory") external recordUnlike: array<string> => unit = "unlike"

type reaction = Like | Repost
type reactionInput = {uri: string, cid: string, via: option<via>}
type unlikeInput = {postUri: string, likeUri: string}
type unrepostInput = {postUri: string, repostUri: string}
type uriInput = {uri: string}

type likeMetric = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  doesPosterFollowLiker: option<bool>,
  doesLikerFollowPoster: option<bool>,
  likerClout: option<float>,
  postClout: option<float>,
  feedDescriptor: option<string>,
}

type reactionMetric = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  feedDescriptor: option<string>,
}

@send external postLikeMetric: (PostUi.analytics, @as("post:like") _, likeMetric) => unit = "metric"
@send external postReactionMetric: (PostUi.analytics, string, reactionMetric) => unit = "metric"

let postClout = post =>
  switch (Post.likeCount(post), Post.repostCount(post), Post.replyCount(post)) {
  | (Nullable.Value(likes), Value(reposts), Value(replies)) =>
    toClout(Nullable.make(likes + reposts + replies))
  | _ => None
  }

let usePostLikeMutation = (feedDescriptor, logContext, post) => {
  let {currentAccount} = ListQueryContext.useSession()
  let queryClient = ReactQuery.useQueryClient()
  let author = PostModeration.author(post)
  let client = ListQueryContext.usePdsClient()
  let ax = PostUi.useAnalytics()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: ({uri, cid, via}: reactionInput) => {
      let ownProfile =
        currentAccount
        ->Nullable.toOption
        ->Option.flatMap(account =>
          ProfileQueryCache.findProfileQueryData(queryClient, account.did)->Nullable.toOption
        )
      let viewer = Profile.viewer(author)->Nullable.toOption
      postLikeMetric(
        ax,
        {
          uri,
          authorDid: Profile.did(author),
          logContext,
          doesPosterFollowLiker: viewer->Option.map(viewer =>
            JsValue.isTruthy(Profile.followedBy(viewer))
          ),
          doesLikerFollowPoster: viewer->Option.map(viewer => JsValue.isTruthy(viewer.following)),
          likerClout: toClout(ownProfile->Option.mapOr(Nullable.Undefined, Profile.followersCount)),
          postClout: postClout(post),
          feedDescriptor,
        },
      )
      client->Client.call(
        PostActions.like,
        {uri, cid, via: via->Option.map(({uri, cid}: via): via => {uri, cid})},
      )
    },
  })
}

let usePostRepostMutation = (feedDescriptor, logContext, post) => {
  let client = ListQueryContext.usePdsClient()
  let ax = PostUi.useAnalytics()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: ({uri, cid, via}: reactionInput) => {
      postReactionMetric(
        ax,
        "post:repost",
        {uri, authorDid: Post.authorDid(post), logContext, feedDescriptor},
      )
      client->Client.call(
        PostActions.repost,
        {uri, cid, via: via->Option.map(({uri, cid}: via): via => {uri, cid})},
      )
    },
  })
}

let usePostUnlikeMutation = (feedDescriptor, logContext, post) => {
  let client = ListQueryContext.usePdsClient()
  let ax = PostUi.useAnalytics()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: ({postUri, likeUri}: unlikeInput) => {
      postReactionMetric(
        ax,
        "post:unlike",
        {uri: postUri, authorDid: Post.authorDid(post), logContext, feedDescriptor},
      )
      client->Client.call(PostActions.deleteLike, likeUri)
    },
  })
}

let usePostUnrepostMutation = (feedDescriptor, logContext, post) => {
  let client = ListQueryContext.usePdsClient()
  let ax = PostUi.useAnalytics()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: ({postUri, repostUri}: unrepostInput) => {
      postReactionMetric(
        ax,
        "post:unrepost",
        {uri: postUri, authorDid: Post.authorDid(post), logContext, feedDescriptor},
      )
      client->Client.call(PostActions.deleteRepost, repostUri)
    },
  })
}

let reactionPatch = (reaction, uri) =>
  switch reaction {
  | Like => PostShadow.likePatch(~likeUri=Nullable.fromOption(uri))
  | Repost => PostShadow.repostPatch(~repostUri=Nullable.fromOption(uri))
  }

let useReactionQueue = (
  reaction,
  queryClient,
  postUri,
  postCid,
  initialUri,
  via,
  mutation: ReactQuery.variableMutationResult<reactionInput, Client.writeRef>,
  undo: string => promise<unit>,
) => {
  let queueToggle = ToggleMutationQueue.useToggleMutationQueue({
    initialState: initialUri,
    runMutation: async (previous, shouldReact) =>
      if shouldReact {
        let {uri} = await mutation.mutateAsync({uri: postUri, cid: postCid, via})
        if reaction === Like {
          recordLike([postUri])
        }
        Some(RescriptAtproto.AtUri.uriStringToString(uri))
      } else {
        switch previous {
        | Some(reactionUri) if reactionUri !== "" =>
          await undo(reactionUri)
          if reaction === Like {
            recordUnlike([postUri])
          }
        | _ => ()
        }
        None
      },
    onSuccess: finalUri =>
      PostShadow.updatePostShadow(queryClient, postUri, reactionPatch(reaction, finalUri)),
  })
  let queueReact = React.useCallback3(() => {
    PostShadow.updatePostShadow(queryClient, postUri, reactionPatch(reaction, Some("pending")))
    queueToggle(true)
  }, (queryClient, postUri, queueToggle))
  let queueUndo = React.useCallback3(() => {
    PostShadow.updatePostShadow(queryClient, postUri, reactionPatch(reaction, None))
    queueToggle(false)
  }, (queryClient, postUri, queueToggle))
  (queueReact, queueUndo)
}

let usePostLikeMutationQueue = (post, via, feedDescriptor, logContext) => {
  let queryClient = ReactQuery.useQueryClient()
  let uri = Post.uri(post)
  let cid = Post.cid(post)
  let initial =
    Post.viewer(post)
    ->Nullable.toOption
    ->Option.flatMap(viewer => Post.like(viewer)->Nullable.toOption)
  let mutation = usePostLikeMutation(feedDescriptor, logContext, post)
  let undo = usePostUnlikeMutation(feedDescriptor, logContext, post)
  useReactionQueue(Like, queryClient, uri, cid, initial, via, mutation, likeUri =>
    undo.mutateAsync({postUri: uri, likeUri})
  )
}

let usePostRepostMutationQueue = (post, via, feedDescriptor, logContext) => {
  let queryClient = ReactQuery.useQueryClient()
  let uri = Post.uri(post)
  let cid = Post.cid(post)
  let initial =
    Post.viewer(post)
    ->Nullable.toOption
    ->Option.flatMap(viewer => Post.repost(viewer)->Nullable.toOption)
  let mutation = usePostRepostMutation(feedDescriptor, logContext, post)
  let undo = usePostUnrepostMutation(feedDescriptor, logContext, post)
  useReactionQueue(Repost, queryClient, uri, cid, initial, via, mutation, repostUri =>
    undo.mutateAsync({postUri: uri, repostUri})
  )
}

let usePostDeleteMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  ReactQuery.useSuccessMutation({
    mutationFn: async ({uri}: uriInput) => await client->Client.call(PostActions.deletePost, uri),
    onSuccess: (_, {uri}) => PostShadow.updatePostShadow(queryClient, uri, {isDeleted: true}),
  })
}

type muteResult = {}

let useThreadMutation = method => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: async ({uri}: uriInput) => {
      await client->Client.call(method, {ThreadMutes.root: uri})
      ({}: muteResult)
    },
  })
}

let useThreadMuteMutationQueue = (post, rootUri) => {
  let threadMuteMutation = useThreadMutation(ThreadMutes.muteThread)
  let threadUnmuteMutation = useThreadMutation(ThreadMutes.unmuteThread)
  let isThreadMuted = ThreadMutes.useIsThreadMuted(
    rootUri,
    Post.viewer(post)
    ->Nullable.toOption
    ->Option.flatMap(viewer => Post.threadMuted(viewer)->Nullable.toOption),
  )
  let setThreadMute = ThreadMutes.useSetThreadMute()
  let queueToggle = ToggleMutationQueue.useToggleMutationQueue({
    initialState: isThreadMuted,
    runMutation: async (_, shouldMute) => {
      if shouldMute {
        (await threadMuteMutation.mutateAsync({uri: rootUri}))->ignore
      } else {
        (await threadUnmuteMutation.mutateAsync({uri: rootUri}))->ignore
      }
      shouldMute
    },
    onSuccess: finalIsMuted => setThreadMute(rootUri, finalIsMuted),
  })
  let queueMute = React.useCallback3(() => {
    setThreadMute(rootUri, true)
    queueToggle(true)
  }, (setThreadMute, rootUri, queueToggle))
  let queueUnmute = React.useCallback3(() => {
    setThreadMute(rootUri, false)
    queueToggle(false)
  }, (rootUri, setThreadMute, queueToggle))
  (isThreadMuted, queueMute, queueUnmute)
}
