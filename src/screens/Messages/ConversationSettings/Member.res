module Style = NativeStyle

type props = {
  convo: Util.convoWithDetails,
  profile: ProfileModeration.view,
  status: MemberMenu.role,
  isOwner: bool,
}

type memberKind = {addedBy?: ProfileModeration.view}
@get external groupKind: ProfileModeration.view => Nullable.t<memberKind> = "kind"
@module("#/alf") @scope("atoms") external pt2Xs: Style.t = "pt_2xs"

module StatusBadgeView = {
  let make = StatusBadge.\"StatusBadge"
}

module RemovePrompt = {
  let make = Prompts.\"RemoveMemberPrompt"
}

module HoverWrapper = {
  let make = SubtleHoverWrapper.\"SubtleHoverWrapper"
}

module RemoveButton = {
  type props = {
    label: string,
    size: [#tiny],
    color: [#negative_subtle],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let outerStyles = Style.Array([
  RescriptUi.pxXl,
  RescriptUi.pySm,
  RescriptUi.flexRow,
  RescriptUi.alignCenter,
  RescriptUi.gapSm,
])

type logDetails = {message: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"
type followError = {message: string}

@module("#/logger") @scope("logger")
external logFollowError: (string, followError) => unit = "error"

module Placeholder = {
  @react.component
  let make = () =>
    <NativeView style=outerStyles>
      <ProfileCardMain.OuterView>
        <ProfileCardMain.HeaderView>
          <ProfileCardMain.AvatarPlaceholderView size=48.0 />
          <ProfileCardMain.NameAndHandlePlaceholderView />
        </ProfileCardMain.HeaderView>
      </ProfileCardMain.OuterView>
    </NativeView>
}

let \"MemberPlaceholder" = Placeholder.make

@react.componentWithProps
let \"Member" = ({convo, profile: profileUnshadowed, status, isOwner}: props) => {
  let theme = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let profile = ProfileShadow.useProfileShadow(profileUnshadowed)
  let {currentAccount} = DmInfoPanelUi.useSession()
  let moderationOpts = DmInfoPanelUi.useModerationOpts()
  let (queueFollow, _) = ProfileCardMain.useProfileFollowMutationQueue(
    profile,
    #GroupChat,
    None,
    None,
  )
  let requireAuth = SessionAuth.useRequireAuth()
  let removeMemberPrompt = DmReactionUi.usePromptControl()
  let {mutate: removeMembers} = RemoveFromGroup.useRemoveFromGroupChat(
    Some(convo.view.id),
    {
      onError: error => {
        logError("Failed to remove group chat member", {message: error})
        DmMessageActionUi.toastWithOptions(
          l(Lingui.msg({message: "Failed to remove group chat member"})),
          {kind: #error},
        )
      },
    },
  )
  let isFollowing =
    ProfileModeration.viewer(profile)
    ->Nullable.toOption
    ->Option.mapOr(false, viewer => JsValue.isTruthy(viewer.following))
  switch moderationOpts {
  | Nullable.Value(moderationOpts) =>
    let moderation = ProfileModeration.moderate(profile, moderationOpts)
    let displayName =
      ProfileModeration.handle(profile) == "missing.invalid"
        ? l(Lingui.msg({message: "Deleted Account"}))
        : CreateSanitizedDisplayName.createSanitizedDisplayName(
            profile,
            Some(true),
            Nullable.make(ProfileModeration.ui(moderation, "displayName")),
          )
    let handleFollow = () => {
      requireAuth(
        NativeControl.createAwaitGuard(
          _ => queueFollow(),
          () => DmMessageActionUi.toast(l(Lingui.msg({message: `Following ${displayName}`}))),
          error => {
            if (
              switch error {
              | JsPromise.Null | Undefined => true
              | _ => JsPromise.rawName(error) !== Nullable.make("AbortError")
              }
            ) {
              logFollowError("Failed to follow", {message: JsValue.toString(error)})
              DmMessageActionUi.toastWithOptions(
                l(Lingui.msg({message: `There was an issue! ${JsPromise.rawToString(error)}`})),
                {kind: #error},
              )
            }
          },
        ),
      )->ignore
    }
    let isProfileOwner =
      convo.primaryMember->Option.map(ProfileModeration.did) ===
        Some(ProfileModeration.did(profile))
    let isSelf =
      currentAccount->Nullable.toOption->Option.map(account => account.did) ===
        Some(ProfileModeration.did(profile))
    let statusBadge = switch (isSelf, status) {
    | (true, #owner) => <StatusBadgeView label={l(Lingui.msg({message: "Admin"}))} />
    | (true, #standard) => React.null
    | (false, _) => <MemberMenu convo profile displayName role=status isOwner />
    }
    let joinedReason = switch groupKind(profile)
    ->Nullable.toOption
    ->Option.flatMap(kind => kind.addedBy) {
    | Some(addedBy) =>
      l(
        Lingui.msg({
          message: `Added by ${CreateSanitizedDisplayName.createSanitizedDisplayName(
              addedBy,
              Some(true),
              Nullable.make(
                ProfileModeration.ui(
                  ProfileModeration.moderate(addedBy, moderationOpts),
                  "displayName",
                ),
              ),
            )}`,
        }),
      )
    | None => l(Lingui.msg({message: "Added by invite link"}))
    }
    let showRemoveButton =
      isOwner && !isSelf && JsValue.isTruthy(BlockedAndMuted.isBlockedOrBlocking(profile))
    <HoverWrapper>
      <>
        <NativeView style=outerStyles>
          <ProfileCardMain.LinkView
            profile
            style={Style.Array([RescriptUi.flex1])}
            children={ReactElements.RenderChild.node(
              <ProfileCardMain.OuterView>
                <ProfileCardMain.HeaderView>
                  <ProfileCardMain.AvatarView size=48.0 profile moderationOpts />
                  <NativeView style={Style.Array([RescriptUi.flex1])}>
                    <ProfileCardMain.NameView profile moderationOpts />
                    <ProfileCardMain.HandleView
                      profile
                      textStyle={Style.Array([
                        RescriptUi.textXs,
                        RescriptUi.native(Style.Object(dict{"top": JsValue.toUnknown(-1)})),
                      ])}
                    />
                    {!isProfileOwner
                      ? <RescriptUi.Text
                          numberOfLines=1.0
                          style={Style.Array([
                            RescriptUi.textXs,
                            RescriptUi.leadingSnug,
                            Style.Object(theme.atoms.text_contrast_medium),
                            RescriptUi.web(pt2Xs),
                          ])}
                        >
                          {React.string(joinedReason)}
                        </RescriptUi.Text>
                      : React.null}
                  </NativeView>
                </ProfileCardMain.HeaderView>
              </ProfileCardMain.OuterView>,
            )}
          />
          {showRemoveButton
            ? <RemoveButton
                label={l(Lingui.msg({message: `Remove ${displayName} from this group chat`}))}
                size=#tiny
                color=#negative_subtle
                onPress={() => ConvoUi.openControl(removeMemberPrompt)()}
              >
                <InviteLinkUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Remove"}))}
                </InviteLinkUi.ButtonText>
              </RemoveButton>
            : isSelf ||
            isFollowing ||
            JsValue.isTruthy(BlockedAndMuted.isBlockedOrBlocking(profile))
            ? React.null
            : {
                let {to, onPress} = RescriptUi.createStaticClick(handleFollow)
                <RescriptUi.SimpleStaticLinkSlot
                  label={l(Lingui.msg({message: `Follow ${displayName}`}))}
                  to
                  onPress
                  style={Style.Array([RescriptUi.fontMedium])}
                >
                  {Lingui.trans(Lingui.msg({message: "Follow"}))}
                </RescriptUi.SimpleStaticLinkSlot>
              }}
          {statusBadge}
        </NativeView>
        {/* Keep the prompt mounted during the optimistic row removal/dismiss transition. */}
        <RemovePrompt
          control=removeMemberPrompt
          displayName
          onConfirm={() => removeMembers({members: [ProfileModeration.did(profile)]})}
        />
      </>
    </HoverWrapper>
  | _ => <Placeholder />
  }
}

let make = \"Member"
