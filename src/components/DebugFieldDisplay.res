module Ui = RescriptUi
module Style = NativeStyle

// The appview optionally attaches open diagnostic data to profile and post
// views. Neither the component nor the clipboard serializer interprets it.
type source
external profileSubject: ProfileModeration.view => source = "%identity"
external postSubject: RescriptAtproto.PostView.t => source = "%identity"
@get @return(nullable) external debug: source => option<dict<unknown>> = "debug"

type props = {subject: source}

@react.componentWithProps
let make = ({subject}: props) => {
  let theme = Ui.useTheme()
  let (devMode, _) = SettingsUtilityUi.useDevMode()
  let prompt = Prompt.usePromptControl()
  if !devMode {
    ReactElements.undefined
  } else {
    switch subject->debug {
    | None => ReactElements.undefined
    | Some(data) =>
      <>
        <Prompt.BasicView
          control=prompt
          title="Debug"
          description={JsObject.stringifyPretty(data, 2)}
          cancelButtonCta="Close"
          confirmButtonCta="Copy"
          onConfirm={_ => {
            switch subject->debug {
            | Some(data) => ExpoClipboard.setStringAsync(JsObject.stringifyPretty(data, 2))->ignore
            | None => ()
            }
            Ui.Toast.showText("Copied to clipboard", {kind: #success})
          }}
        />
        <NativeControls.GestureTouchable
          accessibilityRole=#button
          onPress={event => {
            NativeEvents.preventGestureDefault(event)
            NativeEvents.stopGesturePropagation(event)
            DialogTypes.openControl(prompt)
            false
          }}
        >
          <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs, Ui.ptSm, Ui.pbXs])}>
            <NativeView
              style={Style.Array([
                Ui.pyXs,
                Ui.pxSm,
                Ui.roundedSm,
                Style.Object(theme.atoms.bg_contrast_25),
              ])}
            >
              <Typography
                style={Style.Array([
                  Ui.fontBold,
                  Ui.textXs,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string("Debug")}
              </Typography>
            </NativeView>
            <Typography
              numberOfLines=1.0
              style={Style.Array([
                Ui.flex1,
                Ui.textXs,
                Ui.leadingTight,
                Style.Object(dict{"fontFamily": JsValue.toUnknown("monospace")}),
                Style.Object(Ui.textContrastLow(theme.atoms)),
              ])}
            >
              {React.string(JsObject.stringify(JsValue.toUnknown(data)))}
            </Typography>
          </NativeView>
        </NativeControls.GestureTouchable>
      </>
    }
  }
}

let \"DebugFieldDisplay" = make
