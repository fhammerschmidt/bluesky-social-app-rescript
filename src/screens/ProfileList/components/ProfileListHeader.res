module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph

type props = {rkey: string, list: Graph.listView, preferences: ProfileListScreenUi.preferences}

let \"Header" = React.component(({rkey, list, preferences}: props) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {currentAccount} = StarterPackCardUi.useSession()
  let purpose = list->Graph.listPurpose
  let isCurateList = purpose == "app.bsky.graph.defs#curatelist"
  let isModList = purpose == "app.bsky.graph.defs#modlist"
  let viewer = list->Graph.listViewer
  let isBlocking = switch viewer {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.blocked)
  | _ => false
  }
  let isMuting = switch viewer {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.muted)
  | _ => false
  }
  let haptics = ProfileListMenuUi.useHaptics()
  let {mutateAsync: muteList, isPending: isMutePending} = ProfileListMenuUi.useListMuteMutation()
  let {mutateAsync: blockList, isPending: isBlockPending} = ProfileListMenuUi.useListBlockMutation()
  let {
    mutateAsync: addSavedFeeds,
    isPending: isAddSavedFeedPending,
  } = ProfileListMenuUi.useAddSavedFeedsMutation()
  let {
    mutateAsync: updateSavedFeeds,
    isPending: isUpdatingSavedFeeds,
  } = ProfileListMenuUi.useUpdateSavedFeedsMutation()
  let isPending = isAddSavedFeedPending || isUpdatingSavedFeeds
  let uri = Graph.listUri(list)
  let config = Bindings.JsValue.isTruthy(preferences)
    ? preferences
      ->ProfileListMenuUi.savedFeeds
      ->Option.flatMap(feeds =>
        feeds->Array.find(feed => feed->RescriptAtproto.SavedFeed.value == uri)
      )
    : None
  let isPinned = config->Option.map(RescriptAtproto.SavedFeed.pinned)->Option.getOr(false)
  let onTogglePinned = React.useCallback7(() =>
    ProfileListMenuUi.togglePinnedList({
      confirm: () => haptics.confirm(),
      // Hoisted above the native try, preserving the original evaluation order.
      pinnedMessage: () =>
        !isPinned
          ? l(Lingui.msgTag`Pinned to your feeds`)
          : l(Lingui.msgTag`Unpinned from your feeds`),
      config,
      uri,
      updateSavedFeeds,
      addSavedFeeds,
      showPinned: message => ProfileListMenuUi.showToast(message),
      onSaved: () => ProfileListMenuUi.showToast(l(Lingui.msgTag`Saved to your feeds`)),
      onError: error => {
        ProfileListMenuUi.showErrorToast(
          l(Lingui.msgTag`There was an issue contacting the server`),
          {kind: #error},
        )
        ProfileListMenuUi.logError("Failed to toggle pinned feed", {message: error})
      },
    })
  , (haptics, isPinned, config, uri, updateSavedFeeds, addSavedFeeds, l))
  let failure = React.useCallback1(
    _ =>
      ProfileListMenuUi.showToast(
        l(Lingui.msgTag`There was an issue. Please check your internet connection and try again.`),
      ),
    [l],
  )
  let onUnsubscribeMute = React.useCallback5(() =>
    ProfileListMenuUi.listModerationAction(
      () => muteList({uri, mute: false}),
      () => {
        ProfileListMenuUi.showToast(l(Lingui.msg({message: "List unmuted", context: "toast"})))
        ax->ProfileListMenuUi.metric(#"moderation:unsubscribedFromList", {listType: #mute})
      },
      failure,
    )
  , (muteList, uri, l, ax, failure))
  let onUnsubscribeBlock = React.useCallback5(() =>
    ProfileListMenuUi.listModerationAction(
      () => blockList({uri, block: false}),
      () => {
        ProfileListMenuUi.showToast(l(Lingui.msg({message: "List unblocked", context: "toast"})))
        ax->ProfileListMenuUi.metric(#"moderation:unsubscribedFromList", {listType: #block})
      },
      failure,
    )
  , (blockList, uri, l, ax, failure))
  let descriptionRT = React.useMemo1(() =>
    switch Graph.listDescription(list) {
    | Nullable.Value(text) if Bindings.JsValue.isTruthy(text) =>
      Some(Bindings.RichText.make({text, facets: list->ProfileListMenuUi.descriptionFacets}))
    | _ => None
    }
  , [list])
  let creator = list->ProfileListMenuUi.creatorProfile
  let isOwner = switch currentAccount {
  | Nullable.Value(account) => creator.did == account.did
  | _ => false
  }
  <>
    <ProfileSubpageHeader
      href={ProfileListMenuUi.makeListLink(
        Bindings.JsValue.isTruthy(creator.handle)
          ? creator.handle
          : Bindings.JsValue.isTruthy(creator.did)
          ? creator.did
          : "",
        rkey,
      )}
      title={Nullable.make(Graph.listName(list))}
      avatar={Graph.listAvatar(list)}
      isOwner={Nullable.make(isOwner)}
      creator={Nullable.make(creator)}
      purpose={Nullable.make(purpose)}
      avatarType=#list
    >
      {if isCurateList {
        <ProfileListMenuUi.Button
          testID={isPinned ? "unpinBtn" : "pinBtn"}
          color={isPinned ? #secondary : #primary_subtle}
          label={isPinned ? l(Lingui.msgTag`Unpin`) : l(Lingui.msgTag`Pin to home`)}
          onPress=onTogglePinned
          disabled=isPending
          size=#small
          style={Style.Array([RescriptUi.roundedFull])}
        >
          {!isPinned
            ? <ProfileEditFormUi.ButtonIcon
                icon={isPending
                  ? ProfileEditFormUi.loaderIcon
                  : SvgIconPin.\"Pin_Stroke2_Corner0_Rounded"}
              />
            : Bindings.ReactElements.falseNode}
          <ProfileListSectionUi.ButtonText>
            {isPinned
              ? Lingui.trans(Lingui.msgTag`Unpin`)
              : Lingui.trans(Lingui.msgTag`Pin to home`)}
          </ProfileListSectionUi.ButtonText>
        </ProfileListMenuUi.Button>
      } else if isModList {
        if isBlocking {
          <ProfileListMenuUi.Button
            testID="unblockBtn"
            color=#secondary
            label={l(Lingui.msgTag`Unblock`)}
            onPress=onUnsubscribeBlock
            size=#small
            style={Style.Array([RescriptUi.roundedFull])}
            disabled=isBlockPending
          >
            {isBlockPending
              ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
              : Bindings.ReactElements.falseNode}
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Unblock`)}
            </ProfileListSectionUi.ButtonText>
          </ProfileListMenuUi.Button>
        } else if isMuting {
          <ProfileListMenuUi.Button
            testID="unmuteBtn"
            color=#secondary
            label={l(Lingui.msgTag`Unmute`)}
            onPress=onUnsubscribeMute
            size=#small
            style={Style.Array([RescriptUi.roundedFull])}
            disabled=isMutePending
          >
            {isMutePending
              ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
              : Bindings.ReactElements.falseNode}
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Unmute`)}
            </ProfileListSectionUi.ButtonText>
          </ProfileListMenuUi.Button>
        } else {
          <SubscribeMenu list />
        }
      } else {
        React.null
      }}
      <ProfileListMenuUi.MoreOptionsMenu list />
    </ProfileSubpageHeader>
    {switch descriptionRT {
    | Some(value) =>
      <Bindings.NativeView
        style={Style.Array([RescriptUi.pxLg, RescriptUi.ptSm, RescriptUi.pbSm, RescriptUi.gapMd])}
      >
        <ProfileListMenuUi.RichText value style={Style.Array([RescriptUi.textMd])} />
      </Bindings.NativeView>
    | None => React.null
    }}
  </>
})

let make = \"Header"
