module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  profile: Profile.view,
  descriptionRT: Null.t<Bindings.RichText.t>,
  moderationOpts: Profile.options,
  hideBackButton?: bool,
  isPlaceholderProfile?: bool,
}

type buttonsProps = {
  profile: Profile.view,
  moderation: Profile.decision,
  moderationOpts: Profile.options,
  onFollow: unit => unit,
  onUnfollow: unit => unit,
}

let isBlocked = profile =>
  switch profile->Profile.viewer {
  | Nullable.Value(viewer) =>
    Bindings.JsValue.isTruthy(viewer->Profile.blocking) ||
    Bindings.JsValue.isTruthy(viewer->Profile.blockedBy) ||
    Bindings.JsValue.isTruthy(viewer->Profile.blockingByList)
  | _ => false
  }

let useProfileHeaderCore = (
  {
    profile: unshadowed,
    descriptionRT,
    moderationOpts,
    ?hideBackButton,
    ?isPlaceholderProfile,
  }: props,
  buttons: React.component<buttonsProps>,
  unblockAccount: (unit => promise<unknown>, Lingui.descriptor => string) => promise<unit>,
) => {
  let profile = ProfileCardUi.useProfileShadow(unshadowed)
  let {?currentAccount} = BadgeUi.useSession()
  let viewerDid =
    currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did)
  let l = Lingui.useLingui().translate
  let moderation = React.useMemo2(
    () => Profile.moderate(profile, moderationOpts),
    (profile, moderationOpts),
  )
  let (_, queueUnblock) = ProfileHeaderActionsUi.useProfileBlockMutationQueue(profile)
  let unblockPromptControl = DraftUi.usePromptControl()
  let (showSuggestedFollows, setShowSuggestedFollows) = Bindings.ReactState.useBoolState(false)
  let (
    hasSeenAllSuggestedFollows,
    setHasSeenAllSuggestedFollows,
  ) = Bindings.ReactState.useBoolState(false)
  let isBlockedUser = isBlocked(profile)
  let onRequestHide = () => {
    setHasSeenAllSuggestedFollows(true)
    setShowSuggestedFollows(false)
  }
  let isMe = viewerDid === Some(profile->Profile.did)
  let live = LiveNowState.useActorStatus(Nullable.make(profile))->LiveStatusTypes.isActive
  let pointerEvents = ProfileHeaderActionsUi.isIos ? #auto : #"box-none"
  <>
    <ProfileHeaderShell
      profile
      moderation
      hideBackButton={hideBackButton->Option.getOr(false)}
      isPlaceholderProfile=?isPlaceholderProfile
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.pxLg,
          RescriptUi.ptMd,
          RescriptUi.pbSm,
          RescriptUi.overflowHidden,
        ])}
        pointerEvents
      >
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(dict{"paddingLeft": Bindings.JsValue.toUnknown(90)}),
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyEnd,
            RescriptUi.gapXs,
            RescriptUi.pbSm,
            RescriptUi.flexWrap,
          ])}
          pointerEvents
        >
          {React.jsx(
            buttons,
            {
              profile,
              moderation,
              moderationOpts,
              onFollow: () => setShowSuggestedFollows(true),
              onUnfollow: () => setShowSuggestedFollows(false),
            },
          )}
        </Bindings.NativeView>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexCol,
            RescriptUi.gapXs,
            RescriptUi.pbSm,
            live ? RescriptUi.ptSm : RescriptUi.pt2xs,
          ])}
        >
          <DisplayName profile moderation />
          <Handle profile moderation />
        </Bindings.NativeView>
        {!Bindings.JsValue.isTruthy(isPlaceholderProfile) && !isBlockedUser
          ? <Bindings.NativeView style={RescriptUi.gapMd}>
              <ProfileHeaderMetrics profile />
              {switch descriptionRT {
              | Null.Value(value) if !(moderation->Profile.ui("profileView")->Profile.blur) =>
                <Bindings.NativeView pointerEvents=#auto>
                  <ProfileHeaderActionsUi.Description
                    testID="profileHeaderDescription"
                    style={Style.Array([RescriptUi.textMd])}
                    numberOfLines=15
                    selectable=true
                    value
                    enableTags=true
                    authorHandle={profile->Profile.handle}
                    shouldProxyLinks=true
                  />
                </Bindings.NativeView>
              | _ => Bindings.ReactElements.undefined
              }}
              {
                let hidden = Bindings.JsValue.isTruthy(
                  moderation->Profile.ui("profileView")->Profile.blur,
                )
                let germ = switch profile->Profile.associated {
                | Some(associated) => associated->Profile.germ
                | None => Nullable.undefined
                }
                let germButton = if (
                  ProfileHeaderActionsUi.isGermButtonShown(germ, profile, viewerDid)
                ) {
                  switch germ {
                  | Nullable.Value(germ) => Some(<ProfileHeaderActionsUi.GermButton germ profile />)
                  | _ => None
                  }
                } else {
                  None
                }
                <ProfileLinks profile hidden germButton=?germButton />
              }
              {!isMe &&
              !isBlockedUser &&
              Bindings.JsValue.isTruthy(
                ProfileHeaderActionsUi.shouldShowKnownFollowers(
                  switch profile->Profile.viewer {
                  | Nullable.Value(viewer) => viewer->Profile.knownFollowers
                  | _ => Nullable.undefined
                  },
                ),
              )
                ? <Bindings.NativeView
                    style={Style.Array([
                      RescriptUi.flexRow,
                      RescriptUi.alignCenter,
                      RescriptUi.gapSm,
                    ])}
                  >
                    <ProfileHeaderActionsUi.KnownFollowers profile moderationOpts />
                  </Bindings.NativeView>
                : Bindings.ReactElements.falseNode}
            </Bindings.NativeView>
          : Bindings.ReactElements.falseNode}
        <ProfileHeaderActionsUi.DebugFieldDisplay subject=profile />
      </Bindings.NativeView>
      <DraftUi.Prompt.Basic
        control=unblockPromptControl
        title={l(Lingui.msgTag`Unblock Account?`)}
        description={l(
          Lingui.msgTag`The account will be able to interact with you after unblocking.`,
        )}
        onConfirm={() => unblockAccount(queueUnblock, l)->ignore}
        confirmButtonCta={switch profile->Profile.viewer {
        | Nullable.Value(viewer) if Bindings.JsValue.isTruthy(viewer->Profile.blocking) =>
          l(Lingui.msgTag`Unblock`)
        | _ => l(Lingui.msgTag`Block`)
        }}
        confirmButtonColor=#negative
      />
    </ProfileHeaderShell>
    <SuggestedFollows
      isExpanded={!hasSeenAllSuggestedFollows && showSuggestedFollows}
      actorDid={profile->Profile.did}
      onRequestHide
    />
  </>
}
