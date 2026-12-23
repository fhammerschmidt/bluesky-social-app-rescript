module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module JsValue = Bindings.JsValue

type systemMessage = {data: unknown}
type item = {message: systemMessage}
type props = {item: item, relatedProfiles: GetSystemMessageInfo.relatedProfiles}

@module("#/lib/routes/links") external makeProfileLink: Profile.view => string = "makeProfileLink"

@module("#/screens/Messages/components/InviteLinkDialogProvider")
external useInviteLinkDialog: unit => Null.t<BadgeUi.dialogControl> = "useInviteLinkDialog"

@get external openInvite: BadgeUi.dialogControl => unit => unit = "open"
@get external actionProfile: GetSystemMessageInfo.action => Profile.view = "profile"

module Link = {
  type props = {
    to: string,
    label: string,
    accessibilityHint: string,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Button = {
  type props = {label: string, onPress: unit => unit, style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "Button"
}

let \"SystemMessageItem" = (props: props) => {
  let t = Ui.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let inviteLinkControl = useInviteLinkDialog()
  switch GetSystemMessageInfo.getSystemMessageInfo(
    props.item.message.data,
    props.relatedProfiles,
    None,
  ) {
  | Null.Null => React.null
  | Null.Value(info) =>
    let text = i18n->Lingui.translate(info.message)
    let row =
      <View
        style={Style.Array([
          Ui.wFull,
          Ui.flexRow,
          Ui.alignCenter,
          Ui.justifyCenter,
          Ui.pxMd,
          Ui.mtMd,
        ])}
      >
        {React.jsx(
          info.icon,
          dict{
            "size": JsValue.toUnknown("xs"),
            "style": JsValue.toUnknown(
              Style.Array([Ui.mr2xs, Style.Object(t.atoms.text_contrast_medium)]),
            ),
          },
        )}
        <Ui.Text
          style={Style.Array([
            Ui.textXs,
            Ui.textCenter,
            Style.Object(t.atoms.text_contrast_medium),
            Style.Object(
              dict{
                "includeFontPadding": JsValue.toUnknown(false),
                "textAlignVertical": JsValue.toUnknown("center"),
              },
            ),
          ])}
          emoji=true
        >
          {React.string(text)}
        </Ui.Text>
      </View>
    switch info.action {
    | Some(action) if action.kind == #profile =>
      <Link
        to={makeProfileLink(action->actionProfile)}
        label={text}
        accessibilityHint={l(Lingui.msg({message: "Opens profile"}))}
        style=Ui.wFull
      >
        {row}
      </Link>
    | Some(action) if action.kind == #inviteLink =>
      switch inviteLinkControl {
      | Null.Value(control) =>
        <Button label={text} onPress={control->openInvite} style=Ui.wFull>{row}</Button>
      | Null.Null => row
      }
    | _ => row
    }
  }
}

let \"SystemMessageItem" = React.component(\"SystemMessageItem")
