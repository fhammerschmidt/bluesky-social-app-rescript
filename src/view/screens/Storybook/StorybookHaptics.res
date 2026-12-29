module Style = NativeStyle
module Ui = RescriptUi

let iosHaptics: array<Haptics.iosHaptic> = [
  #light,
  #medium,
  #heavy,
  #soft,
  #rigid,
  #selection,
  #success,
  #warning,
  #error,
]

let androidHaptics = JsObject.values(ExpoHaptics.androidHaptics)

// The intent record's fields all have the same value type. Enumerate the actual
// record so future intents appear in this debugger without a second list.
@val @scope("Object")
external intentEntries: Haptics.intents => array<(string, Haptics.haptic)> = "entries"

let describeAndroid = (haptic: Haptics.androidHaptic) =>
  if !AppEnv.isAndroid {
    (haptic :> string)
  } else {
    switch Haptics.resolveAndroidHaptic(haptic, None) {
    | Null.Value(resolved) if resolved === haptic => (haptic :> string)
    | Value(resolved) => `${(haptic :> string)} → ${(resolved :> string)}`
    | Null => `${(haptic :> string)} → nothing`
    }
  }

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let haptics = Haptics.useHaptics()
  let description = Style.Array([Ui.textSm, Style.Object(theme.atoms.text_contrast_medium)])
  let heading = Style.Array([Ui.fontBold, Ui.text2xl])
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.TextView style={Style.Array([Ui.fontBold, Ui.text5xl])}>
      {React.string("Haptics")}
    </Typography.TextView>
    {AppEnv.isAndroid
      ? <Typography.TextView style=description>
          {React.string(
            `Android API level ${JsValue.toString(
                AppEnv.androidApiLevel,
              )}. Arrows show the fallback for constants this device doesn’t have.`,
          )}
        </Typography.TextView>
      : ReactElements.falseNode}
    <Typography.TextView style=heading>{React.string("Intents")}</Typography.TextView>
    <NativeView style={Style.Array([Ui.gapSm])}>
      {React.array(
        intentEntries(Haptics.\"HAPTIC_INTENTS")->Array.map(((name, haptic)) =>
          <NativeView key=name style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd])}>
            <Button
              label={`${name} haptic`}
              size=#small
              color=#primary
              onPress={_ => haptics.platform(haptic)}
            >
              <Button.Text>{React.string(name)}</Button.Text>
            </Button>
            <Typography.TextView
              style={Style.Array([
                Ui.flex1,
                Ui.textSm,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {React.string(
                `iOS: ${haptic.ios->Option.mapOr("", value =>
                    (value :> string)
                  )} · Android: ${haptic.android->Option.mapOr("", describeAndroid)}`,
              )}
            </Typography.TextView>
          </NativeView>
        ),
      )}
    </NativeView>
    <Typography.TextView style=heading>{React.string("iOS")}</Typography.TextView>
    <Typography.TextView style=description>
      {React.string("Impact styles, notification types, and selection")}
    </Typography.TextView>
    <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.flexWrap])}>
      {React.array(
        iosHaptics->Array.map(ios =>
          <Button
            key={ios :> string}
            label={`${(ios :> string)} haptic`}
            size=#small
            color=#secondary
            onPress={_ => haptics.platform({ios: ios})}
          >
            <Button.Text>{React.string(ios :> string)}</Button.Text>
          </Button>
        ),
      )}
    </NativeView>
    <Typography.TextView style=heading>{React.string("Android")}</Typography.TextView>
    <Typography.TextView style=description>
      {React.string("performHapticFeedback constants")}
    </Typography.TextView>
    <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.flexWrap])}>
      {React.array(
        androidHaptics->Array.map(android =>
          <Button
            key={android :> string}
            label={`${(android :> string)} haptic`}
            size=#small
            color=#secondary
            onPress={_ => haptics.platform({android: android})}
          >
            <Button.Text>{React.string(describeAndroid(android))}</Button.Text>
          </Button>
        ),
      )}
    </NativeView>
  </NativeView>
}

let \"Haptics" = make
