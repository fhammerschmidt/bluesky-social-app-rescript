module Client = RescriptAtproto.Client
module Profile = ProfileModeration

type followLogContext = [
  | #RecommendedFollowsItem
  | #PostThreadItem
  | #ProfileCard
  | #ProfileHeader
  | #ProfileHeaderSuggestedFollows
  | #ProfileMenu
  | #ProfileHoverCard
  | #AvatarButton
  | #StarterPackProfilesList
  | #FeedInterstitial
  | #PostOnboardingFindFollows
  | #ImmersiveVideo
  | #ExploreSuggestedAccounts
  | #OnboardingSuggestedAccounts
  | #FindContacts
  | #GroupChat
  | #NotificationExpandedProfileCard
  | #NotificationFollowRow
  | #NotificationFollowersTabRow
  | #NotificationContactMatchRow
]

type followMetric = {
  logContext: followLogContext,
  didBecomeMutual: option<bool>,
  followeeClout: option<float>,
  followeeDid: string,
  followerClout: option<float>,
  position: option<float>,
  contextProfileDid: option<string>,
}

@send
external profileFollowMetric: (PostUi.analytics, @as("profile:follow") _, followMetric) => unit =
  "metric"

type unfollowMetric = {logContext: followLogContext}

@send
external profileUnfollowMetric: (
  PostUi.analytics,
  @as("profile:unfollow") _,
  unfollowMetric,
) => unit = "metric"

@module("#/analytics/metrics") external toClout: Nullable.t<float> => option<float> = "toClout"

@module("#/state/userActionHistory") external recordFollow: array<string> => unit = "follow"
@module("#/state/userActionHistory") external recordUnfollow: array<string> => unit = "unfollow"

@module("#/state/userActionHistory")
external recordFollowSuggestion: array<string> => unit = "followSuggestion"

type toggle<'state> = (unit => promise<'state>, unit => promise<'state>)

type toggleOptions<'state> = {
  initialState: 'state,
  runMutation: ('state, bool) => promise<'state>,
  onSuccess: 'state => unit,
}

@module("#/lib/hooks/useToggleMutationQueue")
external useToggleMutationQueue: toggleOptions<'state> => bool => promise<'state> =
  "useToggleMutationQueue"

@module("#/state/queries/profile-follows")
external profileFollowsKey: string => array<string> = "RQKEY"

@module("#/state/queries/post-feed")
external resetProfilePostsQueries: (ReactQuery.client, string, float) => unit =
  "resetProfilePostsQueries"

type didParams = {did: string}
type unfollowParams = {did: string, followUri: string}

let useProfileFollowMutation = (logContext, profile, position, contextProfileDid) => {
  let ax = PostUi.useAnalytics()
  let {currentAccount} = ListQueryContext.useSession()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = ReactQuery.useQueryClient()
  let {captureAction} = ProgressGuide.useProgressGuideControls()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: async ({did}: didParams) => {
      let ownProfile =
        currentAccount
        ->Nullable.toOption
        ->Option.flatMap(account =>
          ProfileQueryCache.findProfileQueryData(queryClient, account.did)->Nullable.toOption
        )
      captureAction(#follow, None)
      profileFollowMetric(
        ax,
        {
          logContext,
          didBecomeMutual: Profile.viewer(profile)
          ->Nullable.toOption
          ->Option.map(viewer => JsValue.isTruthy(Profile.followedBy(viewer))),
          followeeClout: JsObject.hasProperty(profile, "followersCount")
            ? toClout(Profile.followersCount(profile))
            : None,
          followeeDid: did,
          followerClout: toClout(
            ownProfile->Option.mapOr(Nullable.Undefined, Profile.followersCount),
          ),
          position,
          contextProfileDid,
        },
      )
      await pdsClient->Client.call(GraphActions.follow, {did: did})
    },
  })
}

let useProfileUnfollowMutation = logContext => {
  let ax = PostUi.useAnalytics()
  let pdsClient = ListQueryContext.usePdsClient()
  ReactQuery.useMutationWithVariables({
    ReactQuery.mutationFn: async ({followUri}: unfollowParams) => {
      profileUnfollowMetric(ax, {logContext: logContext})
      await pdsClient->Client.call(GraphActions.deleteFollow, followUri)
    },
  })
}

@get external cachedPages: ReactQuery.infiniteData<'page> => Nullable.t<array<'page>> = "pages"
type followsPage = {follows: array<Profile.view>}
type followsOverride = {follows: array<Profile.view>}
type pagesOverride = {pages: array<followsPage>}

let updateFollowsCache = (queryClient, accountDid, profile, followingUri) =>
  queryClient
  ->ReactQuery.updateQueryData(profileFollowsKey(accountDid), (
    old: Nullable.t<ReactQuery.infiniteData<followsPage>>,
  ) =>
    switch old {
    | Nullable.Value(data) =>
      switch cachedPages(data)->Nullable.toOption {
      | Some(pages) =>
        switch pages->Array.get(0) {
        | Some(first) =>
          switch followingUri {
          | Some(uri) if uri !== "" =>
            if first.follows->Array.some(f => Profile.did(f) === Profile.did(profile)) {
              old
            } else {
              let page = GroupChatQueryTypes.copyUpdate(first, (): followsOverride => {
                follows: Array.concat([profile], first.follows),
              })
              Nullable.make(
                GroupChatQueryTypes.copyUpdate(data, (): pagesOverride => {
                  pages: Array.concat(
                    [page],
                    pages->Array.slice(~start=1, ~end=pages->Array.length),
                  ),
                }),
              )
            }
          | _ =>
            Nullable.make(
              GroupChatQueryTypes.copyUpdate(data, (): pagesOverride => {
                pages: pages->Array.map(
                  page =>
                    GroupChatQueryTypes.copyUpdate(
                      page,
                      (): followsOverride => {
                        follows: page.follows->Array.filter(
                          f => Profile.did(f) !== Profile.did(profile),
                        ),
                      },
                    ),
                ),
              }),
            )
          }
        | None => old
        }
      | None => old
      }
    | _ => old
    }
  )
  ->ignore

let useProfileFollowMutationQueue = (profile, logContext, position, contextProfileDid) => {
  let client = ListQueryContext.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  let {currentAccount} = ListQueryContext.useSession()
  let did = Profile.did(profile)
  let initialFollowingUri =
    Profile.viewer(profile)
    ->Nullable.toOption
    ->Option.flatMap(viewer => viewer.following->Nullable.toOption)
  let followMutation = useProfileFollowMutation(logContext, profile, position, contextProfileDid)
  let unfollowMutation = useProfileUnfollowMutation(logContext)
  let queueToggle = useToggleMutationQueue({
    initialState: initialFollowingUri,
    runMutation: async (previous, shouldFollow) =>
      if shouldFollow {
        let {uri} = await followMutation.mutateAsync({did: did})
        recordFollow([did])
        Some(RescriptAtproto.AtUri.uriStringToString(uri))
      } else {
        switch previous {
        | Some(followUri) if followUri !== "" =>
          await unfollowMutation.mutateAsync({did, followUri})
          recordUnfollow([did])
        | _ => ()
        }
        None
      },
    onSuccess: finalFollowingUri => {
      ProfileShadow.updateProfileShadow(
        queryClient,
        did,
        ProfileShadow.followingPatch(~followingUri=Nullable.fromOption(finalFollowingUri)),
      )
      switch currentAccount {
      | Nullable.Value(account) if account.did !== "" =>
        updateFollowsCache(queryClient, account.did, profile, finalFollowingUri)
      | _ => ()
      }
      switch finalFollowingUri {
      | Some(uri) if uri !== "" =>
        client
        ->Client.call(SuggestedFollowsQueries.getSuggestedFollowsByActor, {actor: did})
        ->JsPromise.thenDo(response => {
          let dids =
            response.suggestions
            ->Array.filter(profile =>
              !(
                Profile.viewer(profile)
                ->Nullable.toOption
                ->Option.mapOr(false, viewer => JsValue.isTruthy(viewer.following))
              )
            )
            ->Array.map(Profile.did)
            ->Array.slice(~start=0, ~end=8)
          recordFollowSuggestion(dids)
        })
        ->ignore
      | _ => ()
      }
    },
  })
  let queueFollow = React.useCallback3(() => {
    ProfileShadow.updateProfileShadow(queryClient, did, {followingUri: Nullable.make("pending")})
    queueToggle(true)
  }, (queryClient, did, queueToggle))
  let queueUnfollow = React.useCallback3(() => {
    ProfileShadow.updateProfileShadow(
      queryClient,
      did,
      ProfileShadow.followingPatch(~followingUri=Nullable.Undefined),
    )
    queueToggle(false)
  }, (queryClient, did, queueToggle))
  (queueFollow, queueUnfollow)
}

// A full mute replaces the server's repost-only mute scope. Repost-only and
// full mute share the same SDK unmute operation and muted accounts query.
type muteScope = EntireAccount | RepostsOnly

let useMuteMutation = scope => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useSuccessMutation({
    mutationFn: async ({did}: didParams) => {
      let params: GraphActions.actorMute = switch scope {
      | EntireAccount => {actor: did}
      | RepostsOnly => {actor: did, onlyReposts: true}
      }
      await client->Client.call(GraphActions.muteActor, params)
    },
    onSuccess: (_, _) =>
      queryClient->ReactQuery.invalidateQueries({queryKey: MyMutedAccounts.\"RQKEY"()})->ignore,
  })
}

let useUnmuteMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useSuccessMutation({
    mutationFn: async ({did}: didParams) =>
      await client->Client.call(GraphActions.unmuteActor, {actor: did}),
    onSuccess: (_, _) =>
      queryClient->ReactQuery.invalidateQueries({queryKey: MyMutedAccounts.\"RQKEY"()})->ignore,
  })
}

type mutePolicy<'state> = {
  scope: muteScope,
  readInitial: Profile.view => 'state,
  confirmed: bool => 'state,
  finalPatch: 'state => ProfileShadow.patch,
}

let entireMutePolicy = {
  scope: EntireAccount,
  readInitial: profile =>
    Profile.viewer(profile)
    ->Nullable.toOption
    ->Option.flatMap(viewer => Profile.muted(viewer)->Nullable.toOption),
  confirmed: muted => Some(muted),
  finalPatch: muted => ProfileShadow.mutedPatch(~muted=Nullable.fromOption(muted)),
}

let repostMutePolicy = {
  scope: RepostsOnly,
  readInitial: profile =>
    Profile.viewer(profile)
    ->Nullable.toOption
    ->Option.mapOr(false, viewer => JsValue.isTruthy(Profile.mutedOnlyReposts(viewer))),
  confirmed: muted => muted,
  finalPatch: muted => {ProfileShadow.mutedOnlyReposts: Nullable.make(muted)},
}

let mutePatch = (scope, muted): ProfileShadow.patch =>
  switch scope {
  | EntireAccount => {muted: Nullable.make(muted), mutedOnlyReposts: Nullable.make(false)}
  | RepostsOnly => {mutedOnlyReposts: Nullable.make(muted)}
  }

let muteMetric = (scope, mute) =>
  switch (scope, mute) {
  | (EntireAccount, true) => "profile:mute"
  | (EntireAccount, false) => "profile:unmute"
  | (RepostsOnly, true) => "profile:muteReposts"
  | (RepostsOnly, false) => "profile:unmuteReposts"
  }

let useMuteQueue = (policy, profile) => {
  let scope = policy.scope
  let ax = PostUi.useAnalytics()
  let queryClient = ReactQuery.useQueryClient()
  let did = Profile.did(profile)
  let initialState = policy.readInitial(profile)
  let muteMutation = useMuteMutation(scope)
  let unmuteMutation = useUnmuteMutation()
  let queueToggle = useToggleMutationQueue({
    initialState,
    runMutation: async (_, shouldMute) => {
      if shouldMute {
        await muteMutation.mutateAsync({did: did})
      } else {
        await unmuteMutation.mutateAsync({did: did})
      }
      PostUi.metric(ax, muteMetric(scope, shouldMute), dict{})
      policy.confirmed(shouldMute)
    },
    onSuccess: finalMuted => {
      ProfileShadow.updateProfileShadow(queryClient, did, policy.finalPatch(finalMuted))
    },
  })
  let queueMute = React.useCallback3(() => {
    ProfileShadow.updateProfileShadow(queryClient, did, mutePatch(scope, true))
    queueToggle(true)
  }, (queryClient, did, queueToggle))
  let queueUnmute = React.useCallback3(() => {
    ProfileShadow.updateProfileShadow(queryClient, did, mutePatch(scope, false))
    queueToggle(false)
  }, (queryClient, did, queueToggle))
  (queueMute, queueUnmute)
}

let useProfileMuteMutationQueue = profile => useMuteQueue(entireMutePolicy, profile)
let useProfileMuteRepostsMutationQueue = profile => useMuteQueue(repostMutePolicy, profile)

type blockRecord = {subject: string, createdAt: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external blockRecord: Client.recordSchema<blockRecord> = "block"

type unblockParams = {did: string, blockUri: string}

let useProfileBlockMutation = () => {
  let {currentAccount} = ListQueryContext.useSession()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useSuccessMutation({
    mutationFn: async ({did}: didParams) => {
      if currentAccount->Nullable.toOption->Option.isNone {
        JsExn.throw(JsError.make("Not signed in"))
      }
      await pdsClient->Client.createDefault(
        blockRecord,
        {subject: did, createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make())},
      )
    },
    onSuccess: (_, {did}) => {
      queryClient->ReactQuery.invalidateQueries({queryKey: MyBlockedAccounts.\"RQKEY"()})->ignore
      resetProfilePostsQueries(queryClient, did, 1000.0)
    },
  })
}

let useProfileUnblockMutation = () => {
  let {currentAccount} = ListQueryContext.useSession()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useSuccessMutation({
    mutationFn: async ({blockUri}: unblockParams) => {
      let account = switch currentAccount {
      | Nullable.Value(account) => account
      | _ => JsExn.throw(JsError.make("Not signed in"))
      }
      let rkey = RescriptAtproto.AtUri.make(blockUri)->RescriptAtproto.AtUri.rkeySafe
      (await pdsClient->Client.delete(blockRecord, {repo: account.did, rkey}))->ignore
    },
    onSuccess: (_, {did}) => resetProfilePostsQueries(queryClient, did, 1000.0),
  })
}

let useProfileBlockMutationQueue = profile => {
  let ax = PostUi.useAnalytics()
  let queryClient = ReactQuery.useQueryClient()
  let did = Profile.did(profile)
  let initialBlockingUri =
    Profile.viewer(profile)
    ->Nullable.toOption
    ->Option.flatMap(viewer => Profile.blocking(viewer)->Nullable.toOption)
  let blockMutation = useProfileBlockMutation()
  let unblockMutation = useProfileUnblockMutation()
  let queueToggle = useToggleMutationQueue({
    initialState: initialBlockingUri,
    runMutation: async (previous, shouldBlock) =>
      if shouldBlock {
        let {uri} = await blockMutation.mutateAsync({did: did})
        PostUi.metric(ax, "profile:block", dict{})
        Some(RescriptAtproto.AtUri.uriStringToString(uri))
      } else {
        switch previous {
        | Some(blockUri) if blockUri !== "" =>
          await unblockMutation.mutateAsync({did, blockUri})
          PostUi.metric(ax, "profile:unblock", dict{})
        | _ => ()
        }
        None
      },
    onSuccess: finalBlockingUri => {
      ProfileShadow.updateProfileShadow(
        queryClient,
        did,
        ProfileShadow.blockingPatch(~blockingUri=Nullable.fromOption(finalBlockingUri)),
      )
      // Raw convo cache consumers also need a refresh; blocks emit no chat log event.
      queryClient
      ->ReactQuery.invalidateQueries({queryKey: [ListConversations.\"RQKEY_ROOT"]})
      ->ignore
    },
  })
  let queueBlock = React.useCallback3(() => {
    ProfileShadow.updateProfileShadow(queryClient, did, {blockingUri: Nullable.make("pending")})
    queueToggle(true)
  }, (queryClient, did, queueToggle))
  let queueUnblock = React.useCallback3(() => {
    ProfileShadow.updateProfileShadow(
      queryClient,
      did,
      ProfileShadow.blockingPatch(~blockingUri=Nullable.Undefined),
    )
    queueToggle(false)
  }, (queryClient, did, queueToggle))
  (queueBlock, queueUnblock)
}
