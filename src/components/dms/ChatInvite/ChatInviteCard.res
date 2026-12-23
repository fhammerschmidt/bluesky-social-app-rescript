module Invite = ChatInviteUi
module Context = ChatInviteContext
module Lex = LexiconBindings
module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = {size: [#large | #small]}

let \"Card" = (props: props) => {
  let t = Ui.useTheme()
  let {preview: rawPreview, hasFixedHeight} = Context.useChatInvite()
  switch Lex.asType(Invite.previewSchema, rawPreview) {
  | Nullable.Value(preview) =>
    let ownerDisplayName = CreateSanitizedDisplayName.createSanitizedDisplayName(
      preview.owner,
      None,
      Nullable.undefined,
    )
    let ownerHandle = Handles.sanitizeHandle(preview.owner->Invite.ownerHandle, Some("@"), None)
    let avatarProfiles =
      preview.convo
      ->Nullable.toOption
      ->Option.flatMap(convo => convo.members->Nullable.toOption)
      ->Option.getOr([preview.owner])
    let large = props.size == #large
    <View style={Style.Array([Ui.flexRow, Ui.gapMd, Ui.alignCenter])}>
      {React.jsx(
        AvatarBubbles.\"AvatarBubbles",
        {
          AvatarBubbles.size: 56.0,
          self: true,
          profiles: avatarProfiles,
          count: preview.memberCount,
        },
      )}
      <View style={Style.Array([Ui.flex1, large ? Ui.gap2xs : Ui.gapXs])}>
        <Invite.Text
          emoji=true
          style={Style.Array([large ? Invite.textLg : Ui.textMd, Invite.fontBold])}
          numberOfLines=1.0
          allowFontScaling={!hasFixedHeight}
        >
          {React.string(preview.name)}
        </Invite.Text>
        <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
          <Invite.Text
            style={Style.Array([
              Invite.text2xs,
              Ui.fontMedium,
              Style.Object(t.atoms.text_contrast_high),
            ])}
            numberOfLines=1.0
            allowFontScaling={!hasFixedHeight}
          >
            {Lingui.trans(Lingui.msg({message: "Group chat"}))}
          </Invite.Text>
          <Invite.Text
            style={Style.Array([
              Invite.text2xs,
              Ui.leadingTight,
              Ui.fontMedium,
              Style.Object(t.atoms.text_contrast_high),
            ])}
            numberOfLines=1.0
            allowFontScaling={!hasFixedHeight}
          >
            {Lingui.trans(
              Lingui.msg({
                message: Lingui.macroTemplate`${Lingui.Number(preview.memberCount)}/${Lingui.Number(
                  preview.memberLimit,
                )} ${Lingui.Text(
                  Lingui.pluralText(preview.memberLimit, {one: "member", other: "members"}),
                )}`,
                comment: "The number of members in a group chat, in the format '{members}/{total} members'.",
              }),
            )}
          </Invite.Text>
        </View>
        <View
          style={Style.Array([
            Ui.flexRow,
            Ui.alignCenter,
            Ui.gapXs,
            large ? Ui.mt2xs : Style.False,
          ])}
        >
          <Invite.Text
            emoji=true
            style={Style.Array([Ui.flexShrink, Ui.textSm, Ui.fontMedium])}
            numberOfLines=1.0
            allowFontScaling={!hasFixedHeight}
          >
            {Lingui.transWithComponents(
              Lingui.msg({
                message: Lingui.macroTemplate`By <0>${Lingui.Text(ownerDisplayName)}</0>`,
                comment: "The group chat creator, in the format 'By {displayName}'.",
              }),
              dict{
                "0": React.jsx(
                  Invite.inlineLinkText,
                  dict{
                    "to": JsValue.toUnknown(Invite.makeProfileLink(preview.owner)),
                    "label": JsValue.toUnknown(ownerDisplayName),
                    "style": JsValue.toUnknown(
                      Style.Array([Ui.fontMedium, Style.Object(t.atoms.text)]),
                    ),
                  },
                ),
              },
            )}
          </Invite.Text>
          <ProfileBadges profile=preview.owner size=#sm allowFontScaling={!hasFixedHeight} />
          <Invite.Text
            style={Style.Array([Ui.flexShrink, Style.Object(t.atoms.text_contrast_medium)])}
            numberOfLines=1.0
            allowFontScaling={!hasFixedHeight}
          >
            {React.string(ownerHandle)}
          </Invite.Text>
        </View>
      </View>
    </View>
  | _ => React.null
  }
}

let \"Card" = React.component(\"Card")
