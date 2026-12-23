module Types = GifPickerTypes
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
type props = {onClose?: unit => unit, onSelectGif: Types.gif => unit, disabled?: bool}
@module("react-native") @scope("Keyboard") external dismiss: unit => unit = "dismiss"

module Button = {
  type props = {
    testID: string,
    onPress: unit => unit,
    label: string,
    accessibilityHint: string,
    style: Style.t,
    variant: [#ghost],
    shape: [#round],
    color: [#primary],
    disabled: option<bool>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/alf") @scope("atoms") external pSm: Style.t = "p_sm"

let \"SelectGifBtn" = ({?onClose, onSelectGif, ?disabled}: props) => {
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let control = BadgeUi.useDialogControl()
  let t = Ui.useTheme()
  let onPressSelectGif = React.useCallback2(() => {
    ax->PostUi.metric("composer:gif:open", dict{})
    dismiss()
    control->BadgeUi.openDialog
  }, (ax, control))
  <>
    <Button
      testID="openGifBtn"
      onPress=onPressSelectGif
      label={l(
        Lingui.msg({
          message: "Select GIF",
          comment: "Accessibility label for the button in the post composer that opens the GIF picker dialog.",
        }),
      )}
      accessibilityHint={l(
        Lingui.msg({
          message: "Opens the GIF picker dialog",
          comment: "Accessibility hint announced after the GIF picker button label, describing what activating it will do.",
        }),
      )}
      style=pSm
      variant=#ghost
      shape=#round
      color=#primary
      disabled
    >
      {React.jsx(
        SvgIconGif.\"GifSquare_Stroke2_Corner2_Rounded",
        dict{
          "size": V.toUnknown("lg"),
          "style": V.toUnknown(
            switch disabled {
            | Some(true) => Style.Object(t.atoms->InviteLinkUi.lowContrast)
            | Some(false) => Style.False
            | None => Style.Undefined
            },
          ),
        },
      )}
    </Button>
    {React.jsx(GifPickerDialog.\"GifPickerDialog", {control, ?onClose, onSelectGif})}
  </>
}

let \"SelectGifBtn" = React.component(\"SelectGifBtn")
