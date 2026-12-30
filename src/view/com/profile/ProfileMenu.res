module Profile = ProfileModeration
module Menu = InlineMenu

type props = {profile: Profile.view}
type analyticsLogger
@get external analyticsLogger: PostUi.analytics => analyticsLogger = "logger"
@send external logError: (analyticsLogger, string, {message: JsPromise.reason}) => unit = "error"

let isAbortError = reason =>
  switch reason {
  | JsPromise.Null | Undefined => false
  | _ => JsPromise.rawName(reason) === Nullable.make("AbortError")
  }

type livePhase = Disabled | Active(LiveStatusTypes.activeStatus) | Ready

let livePhase = status =>
  if LiveStatusTypes.isDisabled(status) {
    Disabled
  } else {
    switch LiveStatusTypes.asActive(status) {
    | Some(status) => Active(status)
    | None => Ready
    }
  }

module StarterPackDialog = {
  type props = {control: DialogTypes.control, targetDid: string}

  @module("#/components/dialogs/StarterPackDialog")
  external make: React.component<props> = "StarterPackDialog"
}

module ReportDialog = {
  type props = {control: PostMenuUi.reportControl, showSuccessToast: bool, subject: Profile.view}

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}

type triggerPresentation = {
  testID: string,
  label: string,
  hitSlop: NativeEvents.hitSlopInput,
  variant: Button.variant,
  color: Button.color,
  size: Button.size,
  shape: Button.shape,
  children: React.element,
}

@val @scope("Object")
external triggerButtonProps: (@as(json`{}`) _, 'trigger, triggerPresentation) => Button.nodeProps =
  "assign"

let buttonProps = (label, trigger) =>
  triggerButtonProps(
    trigger,
    {
      testID: "profileHeaderDropdownBtn",
      label,
      // Preserve the iOS 4pt row gap and left inset of the original trigger.
      hitSlop: NativeEvents.Insets({top: 6., bottom: 6., left: 2., right: 12.}),
      variant: #solid,
      color: #secondary,
      size: #small,
      shape: #round,
      children: <Button.Icon
        icon={SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"} size=#sm
      />,
    },
  )

// Return the actual Item element, not a component wrapper: InlineMenu
// inspects its direct children for section grouping and native row positions.
let item = (~testID, ~label, ~icon, ~onPress) =>
  <Menu.ItemView testID label onPress>
    <Menu.ItemTextView>{label}</Menu.ItemTextView>
    <Menu.ItemIconView icon />
  </Menu.ItemView>

let action = (analytics, translate, queue, message, logName) =>
  NativeControl.createAwaitGuard(
    _ => queue(),
    () => RescriptUi.Toast.showDefault(React.string(translate(message))),
    error => {
      if !isAbortError(error) {
        logError(analyticsLogger(analytics), logName, {message: error})
        RescriptUi.Toast.showText(
          translate(
            Lingui.msgTag`There was an issue! ${Lingui.Text(JsPromise.rawToString(error))}`,
          ),
          {kind: #error},
        )
      }
    },
  )

let readViewer = (viewer, read) =>
  viewer->Nullable.toOption->Option.map(read)->Option.getOr(Nullable.undefined)

let hasViewerValue = (viewer, read) => JsValue.isTruthy(readViewer(viewer, read))
let openDialog = DialogTypes.openControl

@react.componentWithProps
let make = ({profile}: props) => {
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let {currentAccount, hasSession} = SessionContexts.useSession()
  let reportDialogControl = PostMenuUi.useReportDialogControl()
  let queryClient = ReactQuery.useQueryClient()
  let navigation = ReactNavigation.useNavigation()
  let did = Profile.did(profile)
  let viewerDid = currentAccount->Option.map(account => account.PersistedSchema.did)
  let isSelf = viewerDid === Some(did)
  let viewer = Profile.viewer(profile)
  let following = hasViewerValue(viewer, Profile.following)
  let blocking = readViewer(viewer, Profile.blocking)
  let isBlocking = JsValue.isTruthy(blocking)
  let isBlocked = isBlocking || hasViewerValue(viewer, Profile.blockedBy)
  let muted = readViewer(viewer, Profile.muted)
  let isMuted = JsValue.isTruthy(muted)
  let mutedReposts = hasViewerValue(viewer, Profile.mutedOnlyReposts)
  let isLabeler =
    Profile.associated(profile)->Option.mapOr(false, associated =>
      JsValue.isTruthy(associated.Profile.labeler)
    )
  let (devModeEnabled, _) = LiveEventContextUi.useDevMode()
  let verification = VerificationState.useFullVerificationState({profile: profile})
  let {canGoLive} = LiveNowState.useLiveNowConfig()
  let status = LiveNowState.useActorStatus(Nullable.make(profile))
  let phase = livePhase(status)

  let (queueMute, queueUnmute) = ProfileMutations.useProfileMuteMutationQueue(profile)
  let (queueMuteReposts, queueUnmuteReposts) = ProfileMutations.useProfileMuteRepostsMutationQueue(
    profile,
  )
  let (queueBlock, queueUnblock) = ProfileMutations.useProfileBlockMutationQueue(profile)
  let (queueFollow, queueUnfollow) = ProfileMutations.useProfileFollowMutationQueue(
    profile,
    #ProfileMenu,
    None,
    None,
  )

  let blockPromptControl = DraftUi.usePromptControl()
  let loggedOutWarningPromptControl = DraftUi.usePromptControl()
  let goLiveDialogControl = Dialog.useDialogControl()
  let goLiveDisabledDialogControl = Dialog.useDialogControl()
  let addToStarterPacksDialogControl = Dialog.useDialogControl()
  let addToListsDialogControl = Dialog.useDialogControl()
  let reportLinkDialogControl = Dialog.useDialogControl()
  let shareSheetControl = Dialog.useDialogControl()
  let reportableLinks = ReportLinkDialog.useReportableProfileLinks(profile)

  let showLoggedOutWarning = React.useMemo2(() =>
    viewerDid !== Some(did) &&
      Profile.labels(profile)
      ->Nullable.toOption
      ->Option.mapOr(false, labels =>
        labels->Array.some(label => label.Profile.value === "!no-unauthenticated")
      )
  , (currentAccount, profile))
  let invalidateProfileQuery = React.useCallback2(
    _ =>
      ReactQuery.invalidateQueries(queryClient, {queryKey: ProfileQueries.\"RQKEY"(did)})->ignore,
    (queryClient, did),
  )
  let onPressAddToStarterPacks = React.useCallback2(() => {
    PostUi.metric(analytics, "profile:addToStarterPack", dict{})
    openDialog(addToStarterPacksDialogControl)
  }, (addToStarterPacksDialogControl, analytics))
  let onPressShare = React.useCallback1(
    () => Sharing.shareUrl(UrlHelpers.toShareUrl(PostUi.makeProfileLink(profile, [])))->ignore,
    [profile],
  )
  let onPressAddRemoveLists = React.useCallback1(
    () => openDialog(addToListsDialogControl),
    [addToListsDialogControl],
  )
  let onPressMuteAccount = React.useCallback5(() =>
    if hasViewerValue(Profile.viewer(profile), Profile.muted) {
      action(
        analytics,
        translate,
        queueUnmute,
        Lingui.msg({message: "Account unmuted", context: "toast"}),
        "Failed to unmute account",
      )()
    } else {
      action(
        analytics,
        translate,
        queueMute,
        Lingui.msg({message: "Account muted", context: "toast"}),
        "Failed to mute account",
      )()
    }
  , (analytics, muted, queueUnmute, translate, queueMute))
  let onPressMuteReposts = React.useCallback5(() =>
    if hasViewerValue(Profile.viewer(profile), Profile.mutedOnlyReposts) {
      action(
        analytics,
        translate,
        queueUnmuteReposts,
        Lingui.msg({message: "Reposts will be shown in feeds", context: "toast"}),
        "Failed to show reposts",
      )()
    } else {
      action(
        analytics,
        translate,
        queueMuteReposts,
        Lingui.msg({message: "Reposts will be hidden in feeds", context: "toast"}),
        "Failed to hide reposts",
      )()
    }
  , (analytics, viewer, queueUnmuteReposts, translate, queueMuteReposts))
  let blockAccount = React.useCallback5(() =>
    if hasViewerValue(Profile.viewer(profile), Profile.blocking) {
      action(
        analytics,
        translate,
        queueUnblock,
        Lingui.msg({message: "Account unblocked", context: "toast"}),
        "Failed to unblock account",
      )()
    } else {
      action(
        analytics,
        translate,
        queueBlock,
        Lingui.msg({message: "Account blocked", context: "toast"}),
        "Failed to block account",
      )()
    }
  , (analytics, blocking, translate, queueUnblock, queueBlock))
  let onPressFollowAccount = React.useMemo3(
    () =>
      action(
        analytics,
        translate,
        queueFollow,
        Lingui.msg({message: "Account followed", context: "toast"}),
        "Failed to follow account",
      ),
    (translate, analytics, queueFollow),
  )
  let onPressUnfollowAccount = React.useMemo3(
    () =>
      action(
        analytics,
        translate,
        queueUnfollow,
        Lingui.msg({message: "Account unfollowed", context: "toast"}),
        "Failed to unfollow account",
      ),
    (translate, analytics, queueUnfollow),
  )

  let onPressReportAccount = React.useCallback1(
    () => PostMenuUi.openReport(reportDialogControl),
    [reportDialogControl],
  )
  let onPressShareATUri = React.useCallback1(
    () => Sharing.simpleShareText("at://" ++ did)->ignore,
    [did],
  )
  let onPressShareDID = React.useCallback1(() => Sharing.simpleShareText(did)->ignore, [did])
  let handle = Profile.handle(profile)
  let onPressSearch = React.useCallback2(
    () => ReactNavigation.navigateWithParams(navigation, "ProfileSearch", {"name": handle}),
    (navigation, handle),
  )

  let verificationCreatePromptControl = DraftUi.usePromptControl()
  let verificationRemovePromptControl = DraftUi.usePromptControl()
  let currentAccountVerifications =
    Profile.verification(profile)
    ->Nullable.toOption
    ->Option.flatMap(verification => Profile.verificationEntries(verification)->Nullable.toOption)
    ->Option.mapOr([], verifications =>
      verifications->Array.filter(v => Some(v.Profile.issuer) === viewerDid)
    )
  let menuLabel = translate(Lingui.msgTag`More options`)
  <EventStopper onKeyDown=false>
    <Menu.RootView>
      <Menu.TriggerView label=menuLabel>
        {trigger =>
          switch trigger {
          | MenuTypes.Native({props}) => React.jsx(Button.make, buttonProps(menuLabel, props))
          | Web({props}) => React.jsx(Button.make, buttonProps(menuLabel, props))
          }}
      </Menu.TriggerView>
      <Menu.OuterView style={NativeStyle.Object(dict{"minWidth": JsValue.toUnknown(170)})}>
        {item(
          ~testID="profileHeaderDropdownShareBtn",
          ~label={
            AppEnv.isWeb
              ? translate(Lingui.msgTag`Copy link to profile`)
              : translate(Lingui.msgTag`Share via...`)
          },
          ~icon={
            AppEnv.isWeb
              ? SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
              : SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"
          },
          ~onPress=() => {
            if AppEnv.isNative {
              openDialog(shareSheetControl)
            } else if showLoggedOutWarning {
              openDialog(loggedOutWarningPromptControl)
            } else {
              onPressShare()
            }
          },
        )}
        {item(
          ~testID="profileHeaderDropdownSearchBtn",
          ~label=translate(Lingui.msgTag`Search posts`),
          ~icon=SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
          ~onPress=onPressSearch,
        )}
        {hasSession
          ? <>
              <Menu.DividerView />
              {!isSelf && ((isLabeler && !isBlocked) || (following && isBlocked))
                ? item(
                    ~testID="profileHeaderDropdownFollowBtn",
                    ~label={
                      following
                        ? translate(Lingui.msgTag`Unfollow account`)
                        : translate(Lingui.msgTag`Follow account`)
                    },
                    ~icon={
                      following
                        ? SvgIconPeopleRemove2.\"PeopleRemove2_Stroke2_Corner0_Rounded"
                        : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"
                    },
                    ~onPress=() => {
                      if following {
                        onPressUnfollowAccount()->ignore
                      } else {
                        onPressFollowAccount()->ignore
                      }
                    },
                  )
                : ReactElements.falseNode}
              {item(
                ~testID="profileHeaderDropdownStarterPackAddRemoveBtn",
                ~label=translate(Lingui.msgTag`Add to Starter Packs`),
                ~icon=SvgIconStarterPack.\"StarterPack_Stroke2_Corner0_Rounded",
                ~onPress=onPressAddToStarterPacks,
              )}
              {item(
                ~testID="profileHeaderDropdownListAddRemoveBtn",
                ~label=translate(Lingui.msgTag`Add to lists`),
                ~icon=SvgIconListSparkle.\"ListSparkle_Stroke2_Corner0_Rounded",
                ~onPress=onPressAddRemoveLists,
              )}
              {isSelf && canGoLive
                ? item(
                    ~testID="profileHeaderDropdownListAddRemoveBtn",
                    ~label={
                      switch phase {
                      | Disabled => translate(Lingui.msgTag`Go live (disabled)`)
                      | Active(_) => translate(Lingui.msgTag`Edit live status`)
                      | Ready => translate(Lingui.msgTag`Go live`)
                      }
                    },
                    ~icon=SvgIconLive.\"Live_Stroke2_Corner0_Rounded",
                    ~onPress=() =>
                      openDialog(
                        switch phase {
                        | Disabled => goLiveDisabledDialogControl
                        | _ => goLiveDialogControl
                        },
                      ),
                  )
                : ReactElements.falseNode}
              {switch verification.viewer {
              | Verifier({hasIssuedVerification}) if !verification.profile.isViewer =>
                hasIssuedVerification
                  ? item(
                      ~testID="profileHeaderDropdownVerificationRemoveButton",
                      ~label=translate(Lingui.msgTag`Remove verification`),
                      ~icon=SvgIconCircleX.\"CircleX_Stroke2_Corner0_Rounded",
                      ~onPress=() => openDialog(verificationRemovePromptControl),
                    )
                  : item(
                      ~testID="profileHeaderDropdownVerificationCreateButton",
                      ~label=translate(Lingui.msgTag`Verify account`),
                      ~icon=SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded",
                      ~onPress=() => openDialog(verificationCreatePromptControl),
                    )
              | _ => ReactElements.falseNode
              }}
              {!isSelf
                ? <>
                    {!isBlocking && !hasViewerValue(viewer, Profile.mutedByList)
                      ? <>
                          {!isMuted
                            ? item(
                                ~testID="profileHeaderDropdownMuteRepostsBtn",
                                ~label={
                                  mutedReposts
                                    ? translate(Lingui.msgTag`Show reposts in feeds`)
                                    : translate(Lingui.msgTag`Hide reposts in feeds`)
                                },
                                ~icon={
                                  mutedReposts
                                    ? SvgIconRepost.\"Repost_Stroke2_Corner0_Rounded"
                                    : SvgIconRepost.\"RepostStrike_Stroke2_Corner0_Rounded"
                                },
                                ~onPress=() => onPressMuteReposts()->ignore,
                              )
                            : ReactElements.falseNode}
                          {item(
                            ~testID="profileHeaderDropdownMuteBtn",
                            ~label={
                              isMuted
                                ? translate(Lingui.msgTag`Unmute account`)
                                : translate(Lingui.msgTag`Mute account`)
                            },
                            ~icon={
                              isMuted
                                ? SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded"
                                : SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"
                            },
                            ~onPress=() => onPressMuteAccount()->ignore,
                          )}
                        </>
                      : ReactElements.falseNode}
                    {!hasViewerValue(viewer, Profile.blockingByList)
                      ? item(
                          ~testID="profileHeaderDropdownBlockBtn",
                          ~label={
                            isBlocking
                              ? translate(Lingui.msgTag`Unblock account`)
                              : translate(Lingui.msgTag`Block account`)
                          },
                          ~icon={
                            isBlocking
                              ? SvgIconPerson.\"PersonCheck_Stroke2_Corner0_Rounded"
                              : SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded"
                          },
                          ~onPress=() => openDialog(blockPromptControl),
                        )
                      : ReactElements.falseNode}
                    {item(
                      ~testID="profileHeaderDropdownReportBtn",
                      ~label=translate(Lingui.msgTag`Report account`),
                      ~icon=SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded",
                      ~onPress=onPressReportAccount,
                    )}
                    {reportableLinks->Array.length > 0
                      ? item(
                          ~testID="profileHeaderDropdownReportLinkBtn",
                          ~label=translate(Lingui.msgTag`Report a link`),
                          ~icon=SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded",
                          ~onPress=() => openDialog(reportLinkDialogControl),
                        )
                      : ReactElements.falseNode}
                  </>
                : ReactElements.falseNode}
            </>
          : ReactElements.falseNode}
        {devModeEnabled
          ? <>
              <Menu.DividerView />
              {item(
                ~testID="profileHeaderDropdownShareATURIBtn",
                ~label=translate(Lingui.msgTag`Copy at:// URI`),
                ~icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded",
                ~onPress=onPressShareATUri,
              )}
              {item(
                ~testID="profileHeaderDropdownShareDIDBtn",
                ~label=translate(Lingui.msgTag`Copy DID`),
                ~icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded",
                ~onPress=onPressShareDID,
              )}
            </>
          : React.null}
      </Menu.OuterView>
    </Menu.RootView>
    <StarterPackDialog control=addToStarterPacksDialogControl targetDid=did />
    <UserAddRemoveListsDialog
      control=addToListsDialogControl
      profile={Some(profile)}
      onAdd=invalidateProfileQuery
      onRemove=invalidateProfileQuery
    />
    <ReportDialog
      control=reportDialogControl
      showSuccessToast=true
      subject={ObjectSpread.copyUpdate(profile, () =>
        {"$type": "app.bsky.actor.defs#profileViewDetailed"}
      )}
    />
    {reportableLinks->Array.length > 0
      ? <ReportLinkDialog control=reportLinkDialogControl links=reportableLinks />
      : ReactElements.falseNode}
    <PostMenuUi.BlockDialog control=blockPromptControl profile onBlock=blockAccount />
    {AppEnv.isNative
      ? <ShareSheet
          control=shareSheetControl
          subject={{
            kind: #profile,
            uri: "at://" ++ did,
            authorDid: did,
            url: UrlHelpers.toShareUrl(PostUi.makeProfileLink(profile, [])),
            title: translate(
              Lingui.msg({
                message: `@${Profile.handle(profile)} on Bluesky`,
                comment: "Prefilled subject line when sharing a profile to email or Reddit",
              }),
            ),
            loggedInOnlyNotice: ?{
              showLoggedOutWarning
                ? Some(translate(Lingui.msgTag`This profile is only visible to logged-in users.`))
                : None
            },
          }}
        />
      : ReactElements.falseNode}
    <DraftUi.Prompt.Basic
      control=loggedOutWarningPromptControl
      title={translate(Lingui.msgTag`Note about sharing`)}
      description={translate(
        Lingui.msgTag`This profile is only visible to logged-in users. It won't be visible to people who aren't signed in.`,
      )}
      onConfirm=onPressShare
      confirmButtonCta={translate(Lingui.msgTag`Share anyway`)}
    />
    <VerificationCreatePrompt control=verificationCreatePromptControl profile />
    <VerificationRemovePrompt
      control=verificationRemovePromptControl profile verifications=currentAccountVerifications
    />
    {switch phase {
    | Disabled => <GoLiveDisabledDialog control=goLiveDisabledDialogControl status />
    | Active(status) =>
      <EditLiveDialog
        control=goLiveDialogControl
        status={status :> LiveStatusTypes.status}
        embed={LiveStatusTypes.activeEmbed(status)}
      />
    | Ready => <GoLiveDialog control=goLiveDialogControl profile />
    }}
  </EventStopper>
}

let make = React.memo(make)
let \"ProfileMenu" = make
