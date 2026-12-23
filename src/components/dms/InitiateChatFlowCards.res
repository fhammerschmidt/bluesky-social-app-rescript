module U = InitiateChatFlowUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module P = DmProfilePickerUi
module Lingui = Bindings.Lingui
let txt = React.string
let obj = fields => Style.Object(fields)
let opacity = obj(dict{"opacity": V.toUnknown(0.5)})

let hoverStyle = (t: Ui.theme, interaction: Ui.interaction) => Style.Object(
  interaction.pressed || interaction.focused || interaction.hovered
    ? t.atoms->U.bgContrast25
    : t.atoms.bg,
)

let cardStyle = (t, enabled, interaction) => Style.Array([
  Ui.flex1,
  Ui.pySm,
  DmRequestListUi.pxLg,
  enabled ? hoverStyle(t, interaction) : opacity,
])

let contrast1000 = GroupChatJoinUi.contrast1000

module NewGroupChatButton = {
  @react.component
  let make = (~onPress, ~dimmed) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let descriptor = Lingui.msg({
      message: "New group chat",
      context: "action",
      comment: "Button used to create a new group chat.",
    })
    <U.RenderButton label={l(descriptor)} onPress>
      {interaction =>
        <View
          style={Style.Array([
            DmRequestListUi.pxLg,
            DmRequestListUi.pyMd,
            Ui.flexRow,
            Ui.flex1,
            InviteTextButtonUi.justifyBetween,
            Ui.alignCenter,
            Ui.gapSm,
            hoverStyle(t, interaction),
            dimmed ? opacity : Style.False,
          ])}
        >
          <View
            style={Style.Array([
              Ui.roundedFull,
              Ui.justifyCenter,
              Ui.alignCenter,
              obj(
                dict{
                  "backgroundColor": V.toUnknown(t.palette->U.contrast50),
                  "padding": V.toUnknown(12.),
                },
              ),
            ])}
          >
            {React.jsx(
              SvgIconPerson.\"PersonGroup_Stroke2_Corner2_Rounded",
              dict{"size": V.toUnknown("md"), "fill": V.toUnknown(t.palette->contrast1000)},
            )}
          </View>
          <View style={Style.Array([P.flexGrow])}>
            <Ui.Text
              style={Style.Array([
                Ui.textMd,
                Ui.fontMedium,
                Ui.leadingSnug,
                Style.Object(t.atoms.text),
              ])}
            >
              {Lingui.trans(
                Lingui.msg({
                  message: "New group chat",
                  context: "action",
                  comment: "Button used to create a new group chat.",
                }),
              )}
            </Ui.Text>
          </View>
          {React.jsx(
            SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
            dict{"size": V.toUnknown("md"), "fill": V.toUnknown(t.palette->contrast1000)},
          )}
        </View>}
    </U.RenderButton>
  }
}

@get external memberCount: DmLexicon.groupDetails => float = "memberCount"

module ExistingChatCard = {
  @react.component
  let make = (~convo: Util.convoWithDetails, ~moderationOpts, ~onPress) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let group = convo.kind == #group
    let enabled = group ? (convo->Util.groupDetails).lockStatus == "unlocked" : true
    let name = group
      ? (convo->Util.groupDetails).name
      : {
          let profile = convo.primaryMember->Option.getUnsafe
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            profile,
            Some(true),
            Nullable.make(
              Profile.moderate(profile, moderationOpts)->ConvoHeaderUi.displayNameModeration(
                #displayName,
              ),
            ),
          )
        }
    let handleOnPress = React.useCallback2(() => onPress(convo.view.id), (onPress, convo.view.id))
    <U.RenderButton
      disabled={!enabled}
      label={l(Lingui.msgTag`Select chat "${Lingui.Text(name)}"`)}
      onPress=handleOnPress
    >
      {interaction =>
        <View style={cardStyle(t, enabled, interaction)}>
          <P.Header>
            {group
              ? React.jsx(AvatarBubbles.\"AvatarBubbles", {profiles: convo.members, size: 44.})
              : <P.Avatar
                  profile={convo.primaryMember->Option.getUnsafe}
                  moderationOpts
                  size=44.
                  disabledPreview=true
                />}
            <View style={Style.Array([Ui.flex1])}>
              <View style={Style.Array([Ui.flexRow, Ui.alignCenter, U.maxWFull])}>
                <Ui.Text
                  emoji=true
                  style={Style.Array([
                    Ui.textMd,
                    Ui.fontSemiBold,
                    Ui.leadingSnug,
                    Ui.selfStart,
                    Ui.flexShrink,
                  ])}
                  numberOfLines=1.
                >
                  {txt(name)}
                </Ui.Text>
                {!group
                  ? React.jsx(
                      ProfileBadges.\"ProfileBadges",
                      {
                        profile: convo.primaryMember->Option.getUnsafe,
                        size: #md,
                        style: Style.Array([U.plXs]),
                      },
                    )
                  : React.null}
              </View>
              {!group
                ? <P.Handle profile={convo.primaryMember->Option.getUnsafe} />
                : <>
                    {enabled
                      ? <Ui.Text
                          style={Style.Array([
                            Ui.leadingSnug,
                            Style.Object(t.atoms.text_contrast_medium),
                          ])}
                          numberOfLines=2.
                        >
                          {Lingui.trans(
                            Lingui.msg({
                              message: Lingui.pluralText(
                                convo->Util.groupDetails->memberCount,
                                {one: "# member", other: "# members"},
                              ),
                            }),
                          )}
                        </Ui.Text>
                      : <Ui.Text
                          style={Style.Array([
                            Ui.leadingSnug,
                            Style.Object(t.atoms.text_contrast_high),
                          ])}
                          numberOfLines=2.
                        >
                          {Lingui.trans(Lingui.msg({message: "Group is locked"}))}
                        </Ui.Text>}
                  </>}
            </View>
          </P.Header>
        </View>}
    </U.RenderButton>
  }
}

module DefaultProfileCard = {
  @react.component
  let make = (~profile, ~moderationOpts, ~onPress) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let enabled = Util.canBeMessaged(profile)
    let moderation = Profile.moderate(profile, moderationOpts)
    let handle = Handles.sanitizeHandle(PostUi.handle(profile), Some("@"), None)
    let displayName = DisplayNames.sanitizeDisplayName(
      switch profile->P.displayName {
      | Nullable.Value(name) if name != "" => name
      | _ => Handles.sanitizeHandle(PostUi.handle(profile), None, None)
      },
      Nullable.make(moderation->ConvoHeaderUi.displayNameModeration(#displayName)),
    )
    let handleOnPress = React.useCallback2(
      () => onPress(profile->Profile.did),
      (onPress, profile->Profile.did),
    )
    <U.RenderButton
      disabled={!enabled}
      label={l(Lingui.msgTag`Start chat with ${Lingui.Text(displayName)}`)}
      onPress=handleOnPress
    >
      {interaction =>
        <View style={cardStyle(t, enabled, interaction)}>
          <P.Header>
            <P.Avatar profile moderationOpts size=44. disabledPreview=true />
            <View style={Style.Array([Ui.flex1])}>
              <P.Name profile moderationOpts />
              {enabled
                ? <P.Handle profile />
                : <Ui.Text
                    style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
                    numberOfLines=2.
                  >
                    {Lingui.trans(Lingui.msgTag`${Lingui.Text(handle)} can’t be messaged`)}
                  </Ui.Text>}
            </View>
          </P.Header>
        </View>}
    </U.RenderButton>
  }
}

module GroupChatMemberProfileCard = {
  @react.component
  let make = (~profile, ~moderationOpts) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let enabled = Util.canBeAddedToGroup(profile)
    let handle = Handles.sanitizeHandle(PostUi.handle(profile), Some("@"), None)
    let disabledReason = switch profile->P.viewer {
    | Nullable.Value(viewer) if V.isTruthy(viewer.blocking) || V.isTruthy(viewer.blockingByList) =>
      l(Lingui.msg({message: "You have blocked this account and can’t add them."}))
    | Nullable.Value(viewer) if V.isTruthy(viewer.blockedBy) =>
      l(Lingui.msg({message: "This account has blocked you and can’t be added."}))
    | _ => l(Lingui.msgTag`${Lingui.Text(handle)} can’t be added`)
    }
    <View style={Style.Array([Ui.flex1, Ui.pySm, DmRequestListUi.pxLg, Style.Object(t.atoms.bg)])}>
      <P.Header>
        <P.Avatar profile moderationOpts size=44. disabledPreview=true />
        <View style={Style.Array([Ui.flex1])}>
          <P.Name profile moderationOpts />
          {enabled
            ? <P.Handle profile />
            : <Ui.Text
                style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
                numberOfLines=2.
              >
                {txt(disabledReason)}
              </Ui.Text>}
        </View>
      </P.Header>
    </View>
  }
}
