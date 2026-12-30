module Client = RescriptAtproto.Client

type input = {postUri: string, postCid: string, action: [#pin | #unpin]}
type failureDetails = {message: string}

type transaction = {
  postUri: string,
  postCid: string,
  pinCurrentPost: bool,
  prevPinnedPost: ref<option<string>>,
}

let pinnedUri = profile => profile->ProfileModeration.pinnedPost->Option.map(post => post.uri)

let usePinnedPostMutation = () => {
  let {translate} = Lingui.useLingui()
  let {currentAccount} = SessionContexts.useSession()
  let client = SessionContexts.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  let profileMutation = ProfileUpdate.useProfileUpdateMutation()
  let show = message => Toast.show(React.string(translate(message)), None)
  let signedInAccount = () =>
    switch currentAccount {
    | Some(account) => account
    | None => JsExn.throw(JsError.make("Not signed in"))
    }

  // This route needs the original native catch around both awaited SDK actions,
  // including raw rejection identity and the already-applied optimistic state.
  let mutationFn = NativeControl.createAwaitTransformGuard(
    ({postUri, postCid, action}: input): transaction => {
      postUri,
      postCid,
      pinCurrentPost: action == #pin,
      prevPinnedPost: ref(None),
    },
    context => {
      PostShadow.updatePostShadow(queryClient, context.postUri, {pinned: context.pinCurrentPost})
      let account = signedInAccount()
      client->Client.call(ProfileQueries.getProfile, {actor: account.did})
    },
    (context, profile) => {
      let prevPinnedPost = pinnedUri(profile)
      context.prevPinnedPost.contents = prevPinnedPost
      switch prevPinnedPost {
      | Some(uri) if uri != "" && uri != context.postUri =>
        PostShadow.updatePostShadow(queryClient, uri, {pinned: false})
      | _ => ()
      }
      let pending = profileMutation.mutateAsync({
        profile,
        updates: ProfileUpdate.Update(
          existing => {
            existing.pinnedPost = context.pinCurrentPost
              ? Some({uri: context.postUri, cid: context.postCid})
              : None
            existing
          },
        ),
        checkCommitted: (profile, _reason) =>
          switch profile {
          | Nullable.Value(profile) =>
            if context.pinCurrentPost {
              pinnedUri(profile) === Some(context.postUri)
            } else {
              profile->ProfileModeration.pinnedPost->Option.isNone
            }
          | _ => false
          },
      })
      {pending, value: ()}
    },
    (context, _) => {
      if context.pinCurrentPost {
        show(Lingui.msg({message: "Post pinned", context: "toast"}))
      } else {
        show(Lingui.msg({message: "Post unpinned", context: "toast"}))
      }
      let did = signedInAccount().did
      ReactQuery.invalidateQueries(
        queryClient,
        {
          queryKey: LegacyPostFeedQuery.\"RQKEY"(`author|${did}|posts_and_author_threads`, None),
        },
      )->ignore
      ReactQuery.invalidateQueries(
        queryClient,
        {
          queryKey: LegacyPostFeedQuery.\"RQKEY"(`author|${did}|posts_and_replies_only`, None),
        },
      )->ignore
    },
    (context, reason) => {
      show(Lingui.msgTag`Failed to pin post`)
      Logger.logger.error(
        LoggerTypes.Text("Failed to pin post"),
        Some({message: JsValue.toString(reason)}),
      )
      PostShadow.updatePostShadow(queryClient, context.postUri, {pinned: !context.pinCurrentPost})
      switch context.prevPinnedPost.contents {
      | Some(uri) if uri != "" && uri != context.postUri =>
        PostShadow.updatePostShadow(queryClient, uri, {pinned: true})
      | _ => ()
      }
    },
    _ => (),
  )
  ReactQuery.useMutationWithVariables({mutationFn: mutationFn})
}
