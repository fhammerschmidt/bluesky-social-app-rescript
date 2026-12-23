module Request = RequestUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

type props = {convoState: Util.convoState}
type inviterProps = {profile: Profile.view, moderationOpts: Profile.options}

let \"InviterHeader" = (props: inviterProps) => {
  let t = Ui.useTheme()
  let profile = ConvoHeaderUi.useProfileShadow(props.profile)
  let moderation = React.useMemo2(
    () => Profile.moderate(profile, props.moderationOpts),
    (profile, props.moderationOpts),
  )
  let displayName = CreateSanitizedDisplayName.createSanitizedDisplayName(
    profile,
    Some(true),
    Nullable.make(moderation->ConvoHeaderUi.displayNameModeration(#displayName)),
  )
  let inviterText = () =>
    React.jsx(
      Request.rawText,
      dict{
        "style": JsValue.toUnknown(
          Style.Array([Ui.textMd, Ui.leadingSnug, Ui.fontSemiBold, Style.Object(t.atoms.text)]),
        ),
        "numberOfLines": JsValue.toUnknown(1.0),
      },
    )
  <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
    <Request.Avatar profile size=42.0 moderation={moderation->Profile.ui("avatar")} />
    <View style={Style.Array([Ui.flex1])}>
      <Ui.Text style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`<0>${Lingui.Text(displayName)}</0><1/><2> added you</2>`,
            comment: "Text identifying the person who added you to a group chat",
          }),
          dict{
            "0": inviterText(),
            "1": React.jsx(ProfileBadges.make, {profile, size: #sm, style: Style.Array([Ui.plXs])}),
            "2": inviterText(),
          },
        )}
      </Ui.Text>
      <Ui.Text
        style={Style.Array([
          Ui.web(Request.ptXs),
          Ui.textSm,
          Style.Object(t.atoms.text_contrast_high),
        ])}
      >
        {React.string(Handles.sanitizeHandle(PostUi.handle(profile), Some("@"), None))}
      </Ui.Text>
    </View>
  </View>
}

let \"InviterHeader" = React.component(\"InviterHeader")

let \"ChatStatusInfo" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let moderationOpts = ConvoHeaderUi.useModerationOpts()
  let leaveConvoControl = DmReactionUi.usePromptControl()
  let convoState = props.convoState
  let onAcceptChat = React.useCallback1(() => convoState->Request.markConvoAccepted, [convoState])
  let convo = convoState->DmMessageActionUi.activeDetails
  let otherUser = convo.primaryMember
  switch moderationOpts {
  | Nullable.Value(moderationOpts) =>
    <View style={Style.Array([Ui.gapMd, Request.p2xl, Style.Object(t.atoms.bg)])}>
      <Request.LinearGradient
        colors={["rgba(0,0,0,0)", "rgba(0,0,0,0.08)"]}
        style={Style.Array([
          Ui.absolute,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(-16.0),
              "left": JsValue.toUnknown(0.0),
              "right": JsValue.toUnknown(0.0),
              "height": JsValue.toUnknown(16.0),
            },
          ),
        ])}
        pointerEvents=#none
      />
      {switch otherUser {
      | Some(profile) => React.jsx(\"InviterHeader", {profile, moderationOpts})
      | _ => React.null
      }}
      {switch otherUser {
      | Some(profile) =>
        <Request.KnownFollowers profile moderationOpts minimal=true showIfEmpty=true />
      | _ => React.null
      }}
      <View
        style={Style.Array([
          Ui.flexRow,
          Ui.gapMd,
          Ui.wFull,
          otherUser->Option.isSome ? Request.ptSm : Style.False,
        ])}
      >
        {switch otherUser {
        | Some(profile) =>
          React.jsx(
            RequestButtons.\"RejectMenu",
            dict{
              "label": JsValue.toUnknown(l(Lingui.msg({message: "Block or report"}))),
              "icon": JsValue.toUnknown(true),
              "convo": JsValue.toUnknown(convo),
              "profile": JsValue.toUnknown(profile),
              "color": JsValue.toUnknown("negative_subtle"),
              "size": JsValue.toUnknown("large"),
              "currentScreen": JsValue.toUnknown("conversation"),
              "style": JsValue.toUnknown(Style.Array([Ui.flex1])),
            },
          )
        | _ => React.null
        }}
        {React.jsx(
          RequestButtons.\"DeleteChatButton",
          dict{
            "label": JsValue.toUnknown(
              l(
                Lingui.msg({
                  message: "Leave",
                  comment: "Leave a conversation (reject a chat invitation)",
                  context: "Button",
                }),
              ),
            ),
            "icon": JsValue.toUnknown(true),
            "convo": JsValue.toUnknown(convo.view),
            "color": JsValue.toUnknown("secondary"),
            "size": JsValue.toUnknown("large"),
            "currentScreen": JsValue.toUnknown("conversation"),
            "style": JsValue.toUnknown(Style.Array([Ui.flex1])),
            "onPress": JsValue.toUnknown(leaveConvoControl->ConvoUi.openControl),
          },
        )}
        {React.jsx(
          LeaveConvoPrompt.\"LeaveConvoPrompt",
          {
            convoId: convo.view.id,
            control: leaveConvoControl,
            currentScreen: #conversation,
            hasMessages: false,
          },
        )}
      </View>
      <View style={Style.Array([Ui.wFull, Ui.flexRow])}>
        {React.jsx(
          RequestButtons.\"AcceptChatButton",
          dict{
            "icon": JsValue.toUnknown(true),
            "onAcceptConvo": JsValue.toUnknown(onAcceptChat),
            "convo": JsValue.toUnknown(convo.view),
            "color": JsValue.toUnknown("primary"),
            "size": JsValue.toUnknown("large"),
            "currentScreen": JsValue.toUnknown("conversation"),
            "style": JsValue.toUnknown(Style.Array([Ui.flex1])),
          },
        )}
      </View>
    </View>
  | _ => React.null
  }
}

let \"ChatStatusInfo" = React.component(\"ChatStatusInfo")
