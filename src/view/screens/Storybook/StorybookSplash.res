module Style = NativeStyle
module Ui = RescriptUi

type previewTheme = [#light | #dim | #dark]
let themes: array<previewTheme> = [#light, #dim, #dark]

module SplashPreview = {
  @react.component
  let make = (~onClose) => {
    let theme = Ui.useTheme()
    let insets = NativeSafeArea.useInsets()
    let xl = Alf.tokens.space.xl
    <NativeView
      style={Style.Array([
        Ui.flex1,
        Style.Object(theme.atoms.bg),
        Style.Object(
          dict{
            "paddingTop": JsValue.toUnknown(insets.top),
            "paddingBottom": JsValue.toUnknown(insets.bottom),
          },
        ),
      ])}
    >
      <Button
        label="Close the native splash preview"
        color=#secondary_inverted
        size=#small
        shape=#round
        style={Style.Array([
          Ui.absolute,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(insets.top + xl),
              "right": JsValue.toUnknown(xl),
              "zIndex": JsValue.toUnknown(100.),
            },
          ),
        ])}
        onPress={_ => onClose()}
      >
        <Button.Icon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
      </Button>
      <NativeSplashScreen onPressSignin={() => ()} onPressCreateAccount={() => ()} />
    </NativeView>
  }
}

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let (preview, setPreview) = ReactState.useOptionalVariantState((None: option<previewTheme>))
  let close = () => setPreview(None)
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.TextView style={Style.Array([Ui.fontBold, Ui.text5xl])}>
      {React.string("Native splash")}
    </Typography.TextView>
    <Typography.TextView
      style={Style.Array([Ui.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
    >
      {React.string(
        "The logged-out landing screen from the native app, full screen. On web, resize the window to check it at every shape.",
      )}
    </Typography.TextView>
    <NativeView style={Style.Array([Ui.flexRow, Ui.gapMd])}>
      {themes
      ->Array.map(name => {
        let label = (name :> string)
        <Button
          key=label
          label={`Open the native splash in the ${label} theme`}
          size=#small
          color=#secondary
          onPress={_ => setPreview(Some(name))}
        >
          <Button.Text>{React.string(label)}</Button.Text>
        </Button>
      })
      ->React.array}
    </NativeView>
    <NativeControls.OrientedPreview
      visible={Option.isSome(preview)}
      animationType=#fade
      supportedOrientations={AppEnv.isIpad
        ? [#portrait, #"portrait-upside-down", #"landscape-left", #"landscape-right"]
        : [#portrait]}
      onRequestClose=close
    >
      {switch preview {
      | None => ReactElements.undefined
      | Some(theme) =>
        <Ui.ThemeProvider theme>
          <SplashPreview onClose=close />
        </Ui.ThemeProvider>
      }}
    </NativeControls.OrientedPreview>
  </NativeView>
}

let \"Splash" = make
