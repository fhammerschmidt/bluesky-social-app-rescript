module Style = NativeStyle

type props = {did: string, enabled?: bool}
type loadedProps = {profile: ProfileModeration.view}

let isFollowing = profile =>
  switch ProfileModeration.viewer(profile) {
  | Nullable.Value(viewer) => JsValue.isTruthy(viewer.following)
  | _ => false
  }

let isFollowedBy = profile =>
  switch ProfileModeration.viewer(profile) {
  | Nullable.Value(viewer) => JsValue.isTruthy(ProfileModeration.followedBy(viewer))
  | _ => false
  }

let onFollowFailure = (translate, message, reason) => {
  let name = if reason === JsPromise.Null || reason === JsPromise.Undefined {
    Nullable.undefined
  } else {
    JsPromise.rawName(reason)
  }
  if name !== Nullable.make("AbortError") {
    ThreadHeaderUi.logFollowError(message, {message: JsValue.toString(reason)})
    RescriptUi.Toast.showRaw(
      JsValue.toUnknown(
        translate(Lingui.msgTag`There was an issue! ${Lingui.Text(JsPromise.rawToString(reason))}`),
      ),
      {kind: #error},
    )
  }
}

// The original loaded component is not auto-memoized (native catch branches).
// Keep explicit hook caches without caching reads from mutable profile shadow objects.
let \"PostThreadFollowBtnLoaded" = React.component(@directive("'use no memo'") (
  {profile: profileUnshadowed}: loadedProps,
) => {
  let navigation = ReactNavigation.useNavigation()
  let {translate} = Lingui.useLingui()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let profile = ProfileShadow.useProfileShadow(profileUnshadowed)
  let queues =
    ProfileHeaderActionsUi.useProfileFollowMutationQueue(
      profile,
      #PostThreadItem,
    )->JsArray.babelPair
  let queueFollow = JsArray.pairFirst(queues)
  let queueUnfollow = JsArray.pairSecond(queues)
  let requireAuth = SessionAuth.useRequireAuth()
  let feedItem = FeedFeedback.useFeedItemFeedback()
  let isFollowing = isFollowing(profile)
  let isFollowedBy = isFollowedBy(profile)
  let followingState = ReactState.useBoolState(isFollowing)
  let wasFollowing = JsArray.pairFirst(followingState)
  let setWasFollowing = JsArray.pairSecond(followingState)
  let showFollowBtn = React.useMemo2(
    () => !isFollowing || !wasFollowing,
    (isFollowing, wasFollowing),
  )
  // Keep the action available after following. Refresh it on either
  // navigation focus or blur, including the web transition.
  React.useEffect3(() => {
    let updateWasFollowing = () => {
      if wasFollowing !== isFollowing {
        setWasFollowing(isFollowing)
      }
    }
    let unsubscribeFocus = ReactNavigation.addLifecycleListener(
      navigation,
      #focus,
      updateWasFollowing,
    )
    let unsubscribeBlur = ReactNavigation.addLifecycleListener(
      navigation,
      #blur,
      updateWasFollowing,
    )
    Some(
      () => {
        unsubscribeFocus()
        unsubscribeBlur()
      },
    )
  }, (isFollowing, wasFollowing, navigation))

  let onPress = React.useCallback7(() => {
    if !isFollowing {
      requireAuth(
        NativeControl.createAwaitGuard(
          () => queueFollow(),
          () => {
            let authorDid = switch feedItem.item {
            | Nullable.Value(item) => Nullable.make(item.authorDid)
            | _ => Nullable.undefined
            }
            if authorDid === Nullable.make(ProfileModeration.did(profile)) {
              PostActionUtils.sendRaw(
                feedItem,
                Nullable.make("app.bsky.feed.defs#interactionFollow"),
              )->ignore
            }
          },
          reason => onFollowFailure(translate, "Failed to follow", reason),
        ),
      )->ignore
    } else {
      requireAuth(
        NativeControl.createAwaitGuard(
          () => queueUnfollow(),
          () => (),
          reason => onFollowFailure(translate, "Failed to unfollow", reason),
        ),
      )->ignore
    }
  }, (
    isFollowing,
    requireAuth,
    queueFollow,
    translate,
    queueUnfollow,
    feedItem,
    ProfileModeration.did(profile),
  ))

  if !showFollowBtn {
    React.null
  } else {
    <ThreadHeaderUi.FollowButton
      testID="followBtn"
      label={translate(Lingui.msgTag`Follow ${Lingui.Text(ProfileModeration.handle(profile))}`)}
      onPress
      size=#small
      color={isFollowing ? #secondary : #secondary_inverted}
      style={Style.Array([RescriptUi.roundedFull])}
    >
      {gtMobile
        ? <ThreadHeaderUi.FollowIcon
            icon={isFollowing
              ? SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
              : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"}
            size=#sm
          />
        : ReactElements.falseNode}
      <ComposerSettingsUi.ButtonText maxFontSizeMultiplier=2.0>
        {switch (isFollowing, isFollowedBy) {
        | (true, _) => Lingui.trans(Lingui.msgTag`Following`)
        | (false, true) => Lingui.trans(Lingui.msgTag`Follow back`)
        | (false, false) => Lingui.trans(Lingui.msgTag`Follow`)
        }}
      </ComposerSettingsUi.ButtonText>
    </ThreadHeaderUi.FollowButton>
  }
})

module Loaded = {
  let make = \"PostThreadFollowBtnLoaded"
}

let \"ThreadItemAnchorFollowButtonInner" = React.component(({did, ?enabled}: props) => {
  let enabled = enabled->Option.getOr(true)
  let query = ProfileQueries.useProfileQuery({did: Some(did)})
  let profile = query->ReactQuery.fullDataObserved
  let isLoading = query->ReactQuery.fullLoadingObserved
  if !enabled || isLoading {
    React.null
  } else {
    switch profile {
    | Nullable.Value(profile) if JsValue.isTruthy(profile) => <Loaded profile />
    | _ => React.null
    }
  }
})

module Inner = {
  let make = \"ThreadItemAnchorFollowButtonInner"
}

let \"ThreadItemAnchorFollowButton" = React.component(@directive("'use memo'") (
  {did, ?enabled}: props,
) => {
  let enabled = enabled->Option.getOr(true)
  if ThreadHeaderUi.isIos {
    <GrowthHack>
      <Inner did enabled />
    </GrowthHack>
  } else {
    <Inner did enabled />
  }
})

let make = \"ThreadItemAnchorFollowButton"
