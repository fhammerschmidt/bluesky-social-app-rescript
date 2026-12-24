module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph

type props = {list: Graph.listView, savedFeedConfig?: RescriptAtproto.SavedFeed.t}

let \"MoreOptionsMenu" = React.component(({list, ?savedFeedConfig}: props) => {
  let savedFeedConfig = savedFeedConfig->Option.filter(Bindings.JsValue.isTruthy)
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {currentAccount} = StarterPackCardUi.useSession()
  let editListDialogControl = BadgeUi.useDialogControl()
  let deleteListPromptControl = BadgeUi.useDialogControl()
  let reportDialogControl = ProfileLinkDialogUi.useReportDialogControl()
  let optOutDialogControl = BadgeUi.useDialogControl()
  let shareSheetControl = BadgeUi.useDialogControl()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let {mutateAsync: removeSavedFeed} = ProfileListMenuUi.useRemoveFeedMutation()
  let {mutateAsync: deleteList} = ProfileListMenuUi.useListDeleteMutation()
  let {mutateAsync: muteList} = ProfileListMenuUi.useListMuteMutation()
  let {mutateAsync: blockList} = ProfileListMenuUi.useListBlockMutation()
  let purpose = Graph.listPurpose(list)
  let isCurateList = purpose == "app.bsky.graph.defs#curatelist"
  let isModList = purpose == "app.bsky.graph.defs#modlist"
  let isReferenceList = purpose == "app.bsky.graph.defs#referencelist"
  let viewer = list->Graph.listViewer
  let isBlocking = switch viewer {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.blocked)
  | _ => false
  }
  let isMuting = switch viewer {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.muted)
  | _ => false
  }
  let isPinned = savedFeedConfig->Option.map(RescriptAtproto.SavedFeed.pinned)->Option.getOr(false)
  let creator = list->ProfileListMenuUi.creatorProfile
  let isOwner = switch currentAccount {
  | Nullable.Value(account) => account.did == creator.did
  | _ => false
  }
  let referenceListOptOut = switch viewer {
  | Nullable.Value(viewer) => viewer.referenceListOptOut
  | _ => Nullable.undefined
  }
  let optedOut = Bindings.JsValue.isTruthy(referenceListOptOut)
  let uri = Graph.listUri(list)
  let {
    mutate: setReferenceListOptOut,
    isPending: isOptOutPending,
  } = ProfileListMenuUi.useReferenceListOptOutMutation({
    list,
    onSuccess: action => {
      ax->ProfileListMenuUi.optOutMetric({starterPack: uri, action})
      ProfileListMenuUi.showToast(
        action == #optOut
          ? l(Lingui.msgTag`Opted out of Starter Pack`)
          : l(Lingui.msgTag`Opt-out undone`),
      )
    },
    onError: error => {
      ProfileListMenuUi.logSafeError("Failed to update Starter Pack opt-out", {safeMessage: error})
      ProfileListMenuUi.showErrorToast(
        l(Lingui.msgTag`Failed to update Starter Pack opt-out`),
        {kind: #error},
      )
    },
  })
  let shareLink = UrlHelpers.toShareUrl(
    "/profile/" ++
    creator.did ++
    "/lists/" ++
    RescriptAtproto.AtUri.rkey(RescriptAtproto.AtUri.make(uri)),
  )
  let onPressShare = React.useCallback2(() =>
    if ProfileFollowListUi.isNative {
      shareSheetControl->BadgeUi.openDialog
    } else {
      InviteLinkUi.shareUrl(shareLink)->ignore
    }
  , (shareSheetControl, shareLink))
  let onRemoveFromSavedFeeds = React.useCallback3(() =>
    switch savedFeedConfig {
    | None => Promise.resolve()
    | Some(config) =>
      ProfileListMenuUi.listModerationAction(
        () => removeSavedFeed(config),
        () => ProfileListMenuUi.showToast(l(Lingui.msgTag`Removed from your feeds`)),
        error => {
          ProfileListMenuUi.showErrorToast(
            l(Lingui.msgTag`There was an issue contacting the server`),
            {kind: #error},
          )
          ProfileListMenuUi.logError("Failed to remove pinned list", {message: error})
        },
      )
    }
  , (savedFeedConfig, removeSavedFeed, l))
  let onPressDelete = React.useCallback6(async () => {
    let _ = await deleteList({uri: uri})
    switch savedFeedConfig {
    | Some(config) =>
      let _ = await removeSavedFeed(config)
    | None => ()
    }
    ProfileListMenuUi.showToast(l(Lingui.msg({message: "List deleted", context: "toast"})))
    if navigation->Bindings.ReactNavigation.canGoBack {
      navigation->Bindings.ReactNavigation.goBack
    } else {
      navigation->Bindings.ReactNavigation.dispatch(
        ProfileHeaderShellUi.getHomeNavigationAction(
          navigation->Bindings.ReactNavigation.getState,
          #navigate,
        ),
      )
    }
  }, (deleteList, uri, savedFeedConfig, removeSavedFeed, l, navigation))
  let onUnpinModList = React.useCallback3(() =>
    switch savedFeedConfig {
    | None => Promise.resolve()
    | Some(config) =>
      ProfileListMenuUi.listModerationAction(
        () => removeSavedFeed(config),
        () => ProfileListMenuUi.showToast(l(Lingui.msgTag`Unpinned list`)),
        _ =>
          ProfileListMenuUi.showErrorToast(l(Lingui.msgTag`Failed to unpin list`), {kind: #error}),
      )
    }
  , (savedFeedConfig, removeSavedFeed, l))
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
  let isWeb = ProfileListScreenUi.isWeb
  <>
    <ProfileListMenuUi.MenuRoot>
      <ConvoUi.Trigger label={l(Lingui.msgTag`More options`)}>
        {({props}: DmEmojiUi.triggerChild) =>
          React.jsx(
            RescriptUi.rawButton,
            dict{
              "label": props->ConvoUi.triggerLabel,
              "testID": Bindings.JsValue.toUnknown("moreOptionsBtn"),
              "size": Bindings.JsValue.toUnknown("small"),
              "color": Bindings.JsValue.toUnknown("secondary"),
              "shape": Bindings.JsValue.toUnknown("round"),
              ...props,
              "children": Bindings.JsValue.toUnknown(
                <ProfileEditFormUi.ButtonIcon
                  icon=SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"
                />,
              ),
            },
          )}
      </ConvoUi.Trigger>
      <ProfileListMenuUi.MenuOuter showCancel=true>
        <ConvoUi.Group>
          <ConvoUi.Item
            label={isWeb ? l(Lingui.msgTag`Copy link to list`) : l(Lingui.msgTag`Share via...`)}
            onPress=onPressShare
          >
            <ConvoUi.ItemText>
              {isWeb
                ? Lingui.trans(Lingui.msgTag`Copy link to list`)
                : Lingui.trans(Lingui.msgTag`Share via...`)}
            </ConvoUi.ItemText>
            <ProfileListMenuUi.MenuItemIcon
              position=#right
              icon={isWeb
                ? SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
                : SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"}
            />
          </ConvoUi.Item>
          {switch savedFeedConfig {
          | Some(_) =>
            <ConvoUi.Item
              label={l(Lingui.msgTag`Remove from my feeds`)}
              onPress={() => onRemoveFromSavedFeeds()->ignore}
            >
              <ConvoUi.ItemText>
                {Lingui.trans(Lingui.msgTag`Remove from my feeds`)}
              </ConvoUi.ItemText>
              <ProfileListMenuUi.MenuItemIcon
                position=#right icon=SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"
              />
            </ConvoUi.Item>
          | None => Bindings.ReactElements.undefined
          }}
        </ConvoUi.Group>
        <ConvoUi.Divider />
        {isOwner
          ? <ConvoUi.Group>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Edit list details`)}
                onPress={editListDialogControl->ConvoUi.openControl}
              >
                <ConvoUi.ItemText>
                  {Lingui.trans(Lingui.msgTag`Edit list details`)}
                </ConvoUi.ItemText>
                <ProfileListMenuUi.MenuItemIcon
                  position=#right icon=SvgIconPencil.\"PencilLine_Stroke2_Corner0_Rounded"
                />
              </ConvoUi.Item>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Delete list`)}
                onPress={deleteListPromptControl->ConvoUi.openControl}
              >
                <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Delete list`)}</ConvoUi.ItemText>
                <ProfileListMenuUi.MenuItemIcon
                  position=#right icon=SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"
                />
              </ConvoUi.Item>
            </ConvoUi.Group>
          : <>
              <ConvoUi.Group>
                <ConvoUi.Item
                  label={l(Lingui.msgTag`Report list`)}
                  onPress={reportDialogControl->ConvoUi.openControl}
                >
                  <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Report list`)}</ConvoUi.ItemText>
                  <ProfileListMenuUi.MenuItemIcon
                    position=#right icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
                  />
                </ConvoUi.Item>
              </ConvoUi.Group>
              {isReferenceList
                ? <>
                    <ConvoUi.Divider />
                    <ConvoUi.Group>
                      <ConvoUi.Item
                        label={optedOut
                          ? l(Lingui.msgTag`Undo opt-out from Starter Pack`)
                          : l(Lingui.msgTag`Opt out of Starter Pack`)}
                        disabled=isOptOutPending
                        onPress={optOutDialogControl->ConvoUi.openControl}
                      >
                        <ConvoUi.ItemText>
                          {optedOut
                            ? Lingui.trans(Lingui.msgTag`Undo opt-out`)
                            : Lingui.trans(Lingui.msgTag`Opt out of Starter Pack`)}
                        </ConvoUi.ItemText>
                      </ConvoUi.Item>
                    </ConvoUi.Group>
                  </>
                : React.null}
            </>}
        {isModList && isPinned
          ? <>
              <ConvoUi.Divider />
              <ConvoUi.Group>
                <ConvoUi.Item
                  label={l(Lingui.msgTag`Unpin moderation list`)}
                  onPress={() => onUnpinModList()->ignore}
                >
                  <ConvoUi.ItemText>
                    {Lingui.trans(Lingui.msgTag`Unpin moderation list`)}
                  </ConvoUi.ItemText>
                  <ProfileListMenuUi.MenuItemIcon icon=SvgIconPin.\"Pin_Stroke2_Corner0_Rounded" />
                </ConvoUi.Item>
              </ConvoUi.Group>
            </>
          : Bindings.ReactElements.falseNode}
        {isCurateList && (isBlocking || isMuting)
          ? <>
              <ConvoUi.Divider />
              <ConvoUi.Group>
                {isBlocking
                  ? <ConvoUi.Item
                      label={l(Lingui.msgTag`Unblock list`)}
                      onPress={() => onUnsubscribeBlock()->ignore}
                    >
                      <ConvoUi.ItemText>
                        {Lingui.trans(Lingui.msgTag`Unblock list`)}
                      </ConvoUi.ItemText>
                      <ProfileListMenuUi.MenuItemIcon
                        icon=SvgIconPerson.\"PersonCheck_Stroke2_Corner0_Rounded"
                      />
                    </ConvoUi.Item>
                  : Bindings.ReactElements.falseNode}
                {isMuting
                  ? <ConvoUi.Item
                      label={l(Lingui.msgTag`Unmute list`)}
                      onPress={() => onUnsubscribeMute()->ignore}
                    >
                      <ConvoUi.ItemText>
                        {Lingui.trans(Lingui.msgTag`Unmute list`)}
                      </ConvoUi.ItemText>
                      <ProfileListMenuUi.MenuItemIcon
                        icon=SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded"
                      />
                    </ConvoUi.Item>
                  : Bindings.ReactElements.falseNode}
              </ConvoUi.Group>
            </>
          : Bindings.ReactElements.falseNode}
      </ProfileListMenuUi.MenuOuter>
    </ProfileListMenuUi.MenuRoot>
    <ProfileListMenuUi.CreateOrEditListDialog control=editListDialogControl list />
    <ConversationSettingsUi.PromptBasic
      control=deleteListPromptControl
      title={l(Lingui.msgTag`Delete this list?`)}
      description={l(Lingui.msgTag`If you delete this list, you won't be able to recover it.`)}
      onConfirm={() => onPressDelete()->ignore}
      confirmButtonCta={l(Lingui.msgTag`Delete`)}
      confirmButtonColor=#negative
    />
    {isReferenceList
      ? <ConversationSettingsUi.PromptOuter control=optOutDialogControl>
          <ConversationSettingsUi.PromptTitleText>
            {optedOut
              ? Lingui.trans(Lingui.msgTag`Undo opt-out?`)
              : Lingui.trans(Lingui.msgTag`Opt out of this Starter Pack?`)}
          </ConversationSettingsUi.PromptTitleText>
          <ConversationSettingsUi.PromptDescriptionText>
            {optedOut
              ? Lingui.trans(
                  Lingui.msgTag`You will be eligible to appear in this Starter Pack again.`,
                )
              : Lingui.trans(
                  Lingui.msgTag`You will no longer appear in this Starter Pack. The creator will be able to see that you've opted out and remove you if they wish.`,
                )}
          </ConversationSettingsUi.PromptDescriptionText>
          <ConversationSettingsUi.PromptActions>
            <ConversationSettingsUi.PromptAction
              cta={optedOut
                ? l(Lingui.msgTag`Undo opt-out`)
                : l(Lingui.msgTag`Opt out of Starter Pack`)}
              color={optedOut ? #primary : #negative}
              disabled=isOptOutPending
              onPress={() =>
                setReferenceListOptOut({referenceListOptOut: referenceListOptOut})->ignore}
            />
            <ConversationSettingsUi.PromptCancel />
          </ConversationSettingsUi.PromptActions>
        </ConversationSettingsUi.PromptOuter>
      : React.null}
    <ProfileListMenuUi.ReportDialog
      control=reportDialogControl
      showSuccessToast=true
      subject={dict{
        ...Bindings.JsObject.omitOwnEnumerable(list, []),
        "$type": Bindings.JsValue.toUnknown("app.bsky.graph.defs#listView"),
      }}
    />
    {ProfileFollowListUi.isNative
      ? <ProfileListMenuUi.ShareSheet
          control=shareSheetControl
          subject={{
            kind: #list,
            uri,
            authorDid: creator.did,
            url: shareLink,
            title: l(
              Lingui.msg({
                message: Lingui.macroTemplate`“${Lingui.Text(
                  Graph.listName(list),
                )}” list by @${Lingui.Text(
                  ProfileListMenuUi.creatorProfile(list).handle,
                )} on Bluesky`,
                comment: "Prefilled subject line when sharing a list to email or Reddit",
              }),
            ),
          }}
        />
      : Bindings.ReactElements.falseNode}
  </>
})

let make = \"MoreOptionsMenu"
