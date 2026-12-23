module Panel = DmInfoPanelUi
module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

type props = {convo: Util.convoWithDetails}

let \"MessagesListInfoPanel" = (props: props) => {
  let navigation = Panel.useNavigation()
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let {currentAccount} = Panel.useSession()
  let moderationOpts = Panel.useModerationOpts()
  let profile =
    props.convo.members
    ->Array.filter(profile =>
      Some(profile->Profile.did) !==
        currentAccount->Nullable.toOption->Option.map(account => account.did)
    )
    ->Array.getUnsafe(0)
  let handle = Handles.sanitizeHandle(profile->Panel.handle, Some("@"), None)
  let displayName = switch moderationOpts {
  | Nullable.Value(moderationOpts) =>
    CreateSanitizedDisplayName.createSanitizedDisplayName(
      profile,
      Some(true),
      Nullable.make(
        Profile.moderate(profile, moderationOpts)->ConvoHeaderUi.displayNameModeration(
          #displayName,
        ),
      ),
    )
  | _ => handle
  }
  let profileLink =
    JsValue.isTruthy(profile->Panel.handle) && !Handles.isInvalidHandle(profile->Panel.handle)
      ? profile->Panel.handle
      : profile->Profile.did
  <View style={Style.Array([Ui.alignCenter, Ui.justifyCenter])}>
    <Panel.UserAvatar
      kind={profile
      ->Panel.associated
      ->Nullable.toOption
      ->Option.map(associated => associated.labeler)
      ->Option.getOr(false)
        ? #labeler
        : #user}
      size=88.0
      avatar={profile->Profile.avatar}
    />
    <View
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.gapXs,
        Panel.mtLg,
        Panel.pxXl,
        Ui.maxWFull,
      ])}
    >
      <Ui.Text
        style={Style.Array([Panel.text2xl, Panel.fontBold, Ui.textCenter, Ui.flexShrink])}
        numberOfLines=1.0
        emoji=true
      >
        {React.string(displayName)}
      </Ui.Text>
      <ProfileBadges profile size=#lg />
    </View>
    <Ui.Text style={Style.Array([Ui.textSm, Panel.mtXs, Style.Object(t.atoms.text_contrast_high)])}>
      {React.string(handle)}
    </Ui.Text>
    {switch moderationOpts {
    | Nullable.Value(moderationOpts) =>
      <View style={Style.Array([Panel.mtXs])}>
        <Panel.Labels profile moderationOpts />
      </View>
    | _ => React.null
    }}
    <View
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.gapSm,
        Panel.mtLg,
        Panel.mb4xl,
      ])}
    >
      <Panel.Button
        color=#secondary
        size=#small
        label={l(Lingui.msg({message: "Go to user’s profile"}))}
        onPress={() => navigation->Panel.navigate(#Profile, {name: profileLink})}
      >
        <ChatInviteUi.ButtonIcon icon=SvgIconPerson.\"Person_Stroke2_Corner2_Rounded" />
        <BadgeUi.ButtonText>
          {Lingui.trans(Lingui.msg({message: "Go to profile"}))}
        </BadgeUi.ButtonText>
      </Panel.Button>
    </View>
  </View>
}

let \"MessagesListInfoPanel" = React.component(\"MessagesListInfoPanel")
