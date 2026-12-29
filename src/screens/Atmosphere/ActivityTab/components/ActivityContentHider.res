module Style = NativeStyle

module MaskButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Mask = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let {info, setIsContentVisible} = Hider.useHider()
    <MaskButton
      testID="activityContentMask"
      label=info.name
      accessibilityHint={translate(Lingui.msgTag`Shows the content`)}
      onPress={() => setIsContentVisible(true)}
    >
      {({hovered, pressed}) =>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
            RescriptUi.pyMd,
            RescriptUi.pxLg,
            RescriptUi.roundedMd,
            Style.Object(theme.atoms.bg_contrast_25),
            hovered || pressed ? Style.Object(RescriptUi.bgContrast50(theme.atoms)) : Style.False,
          ])}
        >
          {React.jsx(
            info.icon,
            dict{
              "size": JsValue.toUnknown("md"),
              "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_medium)),
            },
          )}
          <RescriptUi.Text
            numberOfLines=2.0
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.string(info.name)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Show"}))}
          </RescriptUi.Text>
        </NativeView>}
    </MaskButton>
  }
}

// Most cards aren't blurred; skip the Hider and its dialog for those.
@react.component
let make = (~moderation, ~children) =>
  if !ProfileModeration.blur(moderation) {
    children
  } else {
    <LiveViewerUi.Hider.Outer modui={Some(moderation)}>
      <LiveViewerUi.Hider.Mask>
        <Mask />
      </LiveViewerUi.Hider.Mask>
      <LiveViewerUi.Hider.Content>{children}</LiveViewerUi.Hider.Content>
    </LiveViewerUi.Hider.Outer>
  }

let \"ActivityContentHider" = make
