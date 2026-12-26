type patch = {
  followingUri?: Nullable.t<string>,
  muted?: Nullable.t<bool>,
  mutedOnlyReposts?: Nullable.t<bool>,
  blockingUri?: Nullable.t<string>,
  activitySubscription?: Nullable.t<ProfileModeration.activitySubscription>,
  verification?: Nullable.t<ProfileModeration.verification>,
  status?: Nullable.t<LiveStatusTypes.status>,
}

type feedItem = {post: RescriptAtproto.PostView.t}
type feedSlice = {items: array<feedItem>}
type feedPage = {slices: array<feedSlice>}
type updateEvent = {did: string, shadow: patch}

let shadows: WeakMap.t<ProfileModeration.view, patch> = WeakMap.make()
let emitter = EventEmitter3.make()

@get external shadowFollowingUri: patch => Nullable.t<string> = "followingUri"
@get external shadowMuted: patch => Nullable.t<bool> = "muted"
@get external shadowMutedOnlyReposts: patch => Nullable.t<bool> = "mutedOnlyReposts"
@get external shadowBlockingUri: patch => Nullable.t<string> = "blockingUri"

@get
external shadowActivitySubscription: patch => Nullable.t<ProfileModeration.activitySubscription> =
  "activitySubscription"

@get
external shadowVerification: patch => Nullable.t<ProfileModeration.verification> = "verification"

@get external shadowStatus: patch => Nullable.t<LiveStatusTypes.status> = "status"
@get external profileStatus: ProfileModeration.view => Nullable.t<LiveStatusTypes.status> = "status"

let fromViewer = (profile, getter) =>
  switch ProfileModeration.viewer(profile) {
  | Nullable.Value(viewer) => getter(viewer)
  | _ => Nullable.undefined
  }

let listenProfileShadowUpdate = listener => {
  emitter->EventEmitter3.addListener("shadow-update", listener)->ignore
  () => emitter->EventEmitter3.removeListener("shadow-update", listener)->ignore
}

let isProfileShadowApplied = (profile, shadow) =>
  (!JsObject.hasProperty(shadow, "followingUri") ||
  fromViewer(profile, ProfileModeration.following) === shadowFollowingUri(shadow)) &&
  (!JsObject.hasProperty(shadow, "muted") ||
  fromViewer(profile, ProfileModeration.muted) === shadowMuted(shadow)) &&
  (!JsObject.hasProperty(shadow, "mutedOnlyReposts") ||
  fromViewer(profile, ProfileModeration.mutedOnlyReposts) === shadowMutedOnlyReposts(shadow)) &&
  (!JsObject.hasProperty(shadow, "blockingUri") ||
  fromViewer(profile, ProfileModeration.blocking) === shadowBlockingUri(shadow)) &&
  (!JsObject.hasProperty(shadow, "activitySubscription") ||
  fromViewer(profile, ProfileModeration.activitySubscription) ===
    shadowActivitySubscription(shadow)) &&
  (!JsObject.hasProperty(shadow, "verification") ||
  ProfileModeration.verification(profile) === shadowVerification(shadow)) &&
  (!JsObject.hasProperty(shadow, "status") ||
  (JsObject.hasProperty(profile, "status") ? profileStatus(profile) : Nullable.undefined) ===
    shadowStatus(shadow))

type viewerOverrides = {
  following: Nullable.t<string>,
  muted: Nullable.t<bool>,
  mutedOnlyReposts: Nullable.t<bool>,
  blocking: Nullable.t<string>,
  activitySubscription: Nullable.t<ProfileModeration.activitySubscription>,
}

type profileOverrides = {
  viewer: dict<unknown>,
  verification: Nullable.t<ProfileModeration.verification>,
  status: Nullable.t<LiveStatusTypes.status>,
}

external copiedProfile: dict<unknown> => ProfileModeration.view = "%identity"

let mergeShadow = (profile, shadow) => {
  // Match the existing production Babel object's native Object.assign evaluation order.
  let viewer = ProfileModeration.viewer(profile)
  let source = JsValue.isTruthy(viewer) ? JsValue.toUnknown(viewer) : JsValue.toUnknown(dict{})
  let viewer = JsObject.assignTwo(
    dict{},
    source,
    (
      {
        following: JsObject.hasProperty(shadow, "followingUri")
          ? shadowFollowingUri(shadow)
          : fromViewer(profile, ProfileModeration.following),
        muted: JsObject.hasProperty(shadow, "muted")
          ? shadowMuted(shadow)
          : fromViewer(profile, ProfileModeration.muted),
        mutedOnlyReposts: JsObject.hasProperty(shadow, "mutedOnlyReposts")
          ? shadowMutedOnlyReposts(shadow)
          : fromViewer(profile, ProfileModeration.mutedOnlyReposts),
        blocking: JsObject.hasProperty(shadow, "blockingUri")
          ? shadowBlockingUri(shadow)
          : fromViewer(profile, ProfileModeration.blocking),
        activitySubscription: JsObject.hasProperty(shadow, "activitySubscription")
          ? shadowActivitySubscription(shadow)
          : fromViewer(profile, ProfileModeration.activitySubscription),
      }: viewerOverrides
    ),
  )
  JsObject.assignTwo(
    dict{},
    profile,
    (
      {
        viewer,
        verification: JsObject.hasProperty(shadow, "verification")
          ? shadowVerification(shadow)
          : ProfileModeration.verification(profile),
        status: JsObject.hasProperty(shadow, "status")
          ? shadowStatus(shadow)
          : JsObject.hasProperty(profile, "status")
          ? profileStatus(profile)
          : Nullable.undefined,
      }: profileOverrides
    ),
  )->copiedProfile
}

let shadowOf = profile => shadows->JsMap.weakGetRaw(profile)

let applyWithShadow = (profile, shadow) =>
  switch shadow {
  | Nullable.Value(shadow) if JsValue.isTruthy(shadow) => mergeShadow(profile, shadow)
  | _ => profile
  }

let applyProfileShadow = profile => applyWithShadow(profile, shadowOf(profile))

// Read did on each render, even when the SDK object identity is unchanged.
// The production React compiler otherwise caches the lowered nullable getter
// by object identity, unlike the original optional property read.
let useShadowOf =
  @directive("'use no memo'") profile => {
    let did = switch profile {
    | Nullable.Value(profile) => Nullable.make(ProfileModeration.did(profile))
    | _ => Nullable.undefined
    }
    let subscribe = React.useCallback1(onChange =>
      switch did {
      | Nullable.Value(did) if JsValue.isTruthy(did) =>
        emitter->EventEmitter3.addListener(did, onChange)->ignore
        () => emitter->EventEmitter3.removeListener(did, onChange)->ignore
      | _ => () => ()
      }
    , [did])
    let getSnapshot = React.useCallback1(() =>
      switch profile {
      | Nullable.Value(profile) if JsValue.isTruthy(profile) => shadowOf(profile)
      | _ => Nullable.undefined
      }
    , [profile])
    React.useSyncExternalStore(~subscribe, ~getSnapshot)
  }

let useProfileShadow = profile => {
  let shadow = useShadowOf(Nullable.make(profile))
  React.useMemo2(() =>
    switch shadow {
    | Nullable.Value(shadow) if JsValue.isTruthy(shadow) => mergeShadow(profile, shadow)
    | _ => profile
    }
  , (profile, shadow))
}

let useMaybeProfileShadow = profile => {
  let shadow = useShadowOf(profile)
  React.useMemo2(() =>
    switch (profile, shadow) {
    | (Nullable.Value(profile), Nullable.Value(shadow))
      if JsValue.isTruthy(profile) && JsValue.isTruthy(shadow) =>
      Nullable.make(mergeShadow(profile, shadow))
    | (Nullable.Value(profile), _) if JsValue.isTruthy(profile) => Nullable.make(profile)
    | _ => Nullable.undefined
    }
  , (profile, shadow))
}

let currentApplyProfileShadow = ref(applyProfileShadow)

let useApplyProfileShadow = () =>
  React.useSyncExternalStore(
    ~subscribe=onChange => listenProfileShadowUpdate(onChange),
    ~getSnapshot=() => currentApplyProfileShadow.contents,
  )

type authorPolicy = {blocked: bool, muted: bool}

let rawSlices = data =>
  switch data {
  | Nullable.Value(data) => data->Array.flatMap(page => page.slices)
  | _ => []
  }

let boolOrPrevious = (value, previous) =>
  JsValue.isTruthy(
    switch value {
    | Nullable.Value(value) => JsValue.toUnknown(value)
    | _ => previous()
    },
  )

@get external previousBlocked: authorPolicy => bool = "blocked"
@get external previousMuted: authorPolicy => bool = "muted"

let previousValue = (previous, getter) =>
  switch previous {
  | Some(previous) => JsValue.toUnknown(getter(previous))
  | None => JsValue.toUnknown(false)
  }

let usePostAuthorShadowFilter = data => {
  let (trackedDids, setTrackedDids) = React.useState(() =>
    switch data {
    | Nullable.Value(data) =>
      data->Array.flatMap(page =>
        page.slices->Array.flatMap(
          slice => slice.items->Array.map(item => RescriptAtproto.PostView.authorDid(item.post)),
        )
      )
    | _ => []
    }
  )
  let (authors, setAuthors) = React.useState(() => Map.make())
  React.useEffect1(() => {
    setTrackedDids(previous => {
      let currentDids = Set.fromArray(previous)
      let hasNew = ref(false)
      for slice of rawSlices(data) {
        for item of slice.items {
          let author = RescriptAtproto.PostView.author(item.post)
          if !(currentDids->Set.has(author.did)) {
            hasNew := true
            currentDids->Set.add(author.did)->ignore
          }
        }
      }
      hasNew.contents ? currentDids->Set.toArray : previous
    })
    None
  }, [data])
  React.useEffect1(() => {
    let unsubs = []
    for did of trackedDids {
      let onUpdate = (value: patch) =>
        setAuthors(previous => {
          let prevValue = previous->Map.get(did)
          let next = previous->Map.asIterable->Map.fromIterable
          next
          ->Map.set(
            did,
            {
              blocked: boolOrPrevious(
                shadowBlockingUri(value),
                () => previousValue(prevValue, previousBlocked),
              ),
              muted: boolOrPrevious(
                shadowMuted(value),
                () => previousValue(prevValue, previousMuted),
              ),
            },
          )
          ->ignore
          next
        })
      emitter->EventEmitter3.addListener(did, onUpdate)->ignore
      unsubs->Array.push(() => emitter->EventEmitter3.removeListener(did, onUpdate)->ignore)->ignore
    }
    Some(() => unsubs->Array.map(fn => fn())->ignore)
  }, [trackedDids])
  React.useMemo1(() => {
    let dids = []
    for entry of authors->Map.entries->IteratorObject.asIterable {
      let (did, value) = entry
      if value.blocked || value.muted {
        dids->Array.push(did)->ignore
      }
    }
    dids
  }, [authors])
}

@module("#/lib/batchedUpdates") external batchedUpdates: (unit => unit) => unit = "batchedUpdates"

@module("#/screens/Atmosphere/ActivityList/useActivityListQuery")
external atmosphereActivityListProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/screens/Atmosphere/ActivityTab/data/useActivityFeedQuery")
external atmosphereActivityFeedProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/screens/Atmosphere/ActivityTab/data/useRecommendedPublicationsQuery")
external atmospherePublicationsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/listMembersQueries")
external listMembersProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/my-blocked-accounts")
external myBlockedAccountsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/my-muted-accounts")
external myMutedAccountsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/post-liked-by")
external postLikedByProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/post-reposted-by")
external postRepostedByProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/post-quotes")
external postQuotesProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/profile")
external profileProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/profile-followers")
external profileFollowersProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/profile-follows")
external profileFollowsProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/trending/useGetSuggestedOnboardingUsersQuery")
external suggestedOnboardingUsersProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/trending/useGetSuggestedUsersForDiscoverQuery")
external suggestedUsersForDiscoverProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/trending/useGetSuggestedUsersForExploreQuery")
external suggestedUsersForExploreProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/trending/useGetSuggestedUsersForSeeMoreQuery")
external suggestedUsersForSeeMoreProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/suggested-follows")
external suggestedFollowsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/actorSearchQueries")
external actorSearchProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/messages/list-conversations")
external listConvosProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/messages/list-conversation-requests")
external listConvoRequestsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/post-feed")
external feedsProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/usePostThread/queryCache")
external postThreadV2Profiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/known-followers")
external knownFollowersProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/explore-feed-previews")
external exploreFeedPreviewsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/activity-subscriptions")
external activitySubscriptionsProfiles: (
  ReactQuery.client,
  string,
) => Iterable.t<ProfileModeration.view> = "findAllProfilesInQueryData"

@module("#/state/queries/notifications/grouped")
external notifsProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/findContactsQueries")
external contactMatchesProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/messages/list-convo-members")
external messagesProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

@module("#/state/queries/messages/conversation")
external getConvoProfiles: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view> =
  "findAllProfilesInQueryData"

external mergedPatch: dict<unknown> => patch = "%identity"

let updateProfileShadow = (queryClient, did, value) => {
  let updateProfiles = profiles => {
    for profile of profiles {
      shadows
      ->WeakMap.set(profile, mergedPatch(JsObject.assignTwo(dict{}, shadowOf(profile), value)))
      ->ignore
    }
  }
  updateProfiles(atmosphereActivityListProfiles(queryClient, did))
  updateProfiles(atmosphereActivityFeedProfiles(queryClient, did))
  updateProfiles(atmospherePublicationsProfiles(queryClient, did))
  updateProfiles(listMembersProfiles(queryClient, did))
  updateProfiles(myBlockedAccountsProfiles(queryClient, did))
  updateProfiles(myMutedAccountsProfiles(queryClient, did))
  updateProfiles(postLikedByProfiles(queryClient, did))
  updateProfiles(postRepostedByProfiles(queryClient, did))
  updateProfiles(postQuotesProfiles(queryClient, did))
  updateProfiles(profileProfiles(queryClient, did))
  updateProfiles(profileFollowersProfiles(queryClient, did))
  updateProfiles(profileFollowsProfiles(queryClient, did))
  updateProfiles(suggestedOnboardingUsersProfiles(queryClient, did))
  updateProfiles(suggestedUsersForDiscoverProfiles(queryClient, did))
  updateProfiles(suggestedUsersForExploreProfiles(queryClient, did))
  updateProfiles(suggestedUsersForSeeMoreProfiles(queryClient, did))
  updateProfiles(suggestedFollowsProfiles(queryClient, did))
  updateProfiles(actorSearchProfiles(queryClient, did))
  updateProfiles(listConvosProfiles(queryClient, did))
  updateProfiles(listConvoRequestsProfiles(queryClient, did))
  updateProfiles(feedsProfiles(queryClient, did))
  updateProfiles(postThreadV2Profiles(queryClient, did))
  updateProfiles(knownFollowersProfiles(queryClient, did))
  updateProfiles(exploreFeedPreviewsProfiles(queryClient, did))
  updateProfiles(activitySubscriptionsProfiles(queryClient, did))
  updateProfiles(notifsProfiles(queryClient, did))
  updateProfiles(contactMatchesProfiles(queryClient, did))
  updateProfiles(messagesProfiles(queryClient, did))
  updateProfiles(getConvoProfiles(queryClient, did))
  // This must be a fresh closure, not an eta-reduced alias: subscribers
  // use the function identity to re-run their query select.
  currentApplyProfileShadow := profile => applyWithShadow(profile, shadowOf(profile))
  batchedUpdates(() => {
    emitter->EventEmitter3.emit(did, value)->ignore
    emitter->EventEmitter3.emit("shadow-update", ({did, shadow: value}: updateEvent))->ignore
  })
}
