module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let swatchSize = 28.
let ringGap = 2.
let ringWidth = 2.
let slotSize = swatchSize +. 2. *. (ringGap +. ringWidth)

type props = {value: PollThemes.theme, onChange: PollThemes.theme => unit}

let \"PollColorBar" = React.component(({value, onChange}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {gtPhone} = OnboardingLayoutUi.useBreakpoints()
  let haptics = PollControlsUi.useHaptics()
  let isLight = RescriptUi.themeName(t) == "light"
  let labels = dict{
    "default": l(Lingui.msg({message: "Default", context: "Poll color"})),
    "red": l(Lingui.msg({message: "Red", context: "Poll color"})),
    "pink": l(Lingui.msg({message: "Pink", context: "Poll color"})),
    "orange": l(Lingui.msg({message: "Orange", context: "Poll color"})),
    "green": l(Lingui.msg({message: "Green", context: "Poll color"})),
    "blue": l(Lingui.msg({message: "Blue", context: "Poll color"})),
    "purple": l(Lingui.msg({message: "Purple", context: "Poll color"})),
  }
  let swatchColor = (theme: PollThemes.theme) =>
    theme == #default
      ? RescriptUi.contrast800(t.palette)
      : PollThemes.getPollThemeShades(
          PollThemes.pollThemeColors->Dict.getUnsafe(theme :> string),
          isLight,
        ).line
  <Bindings.NativeView.RadioGroup
    accessibilityRole=#radiogroup
    accessibilityLabel={l(Lingui.msgTag`Poll color`)}
    accessibilityHint={l(Lingui.msgTag`Choose a color for this poll`)}
    collapsable=false
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      gtPhone
        ? Style.Array([RescriptUi.justifyStart, RescriptUi.gapLg])
        : RescriptUi.justifyBetween,
    ])}
  >
    {Array.concat(
      [#default],
      PollThemes.pollThemes->Array.map(theme => (theme :> PollThemes.theme)),
    )
    ->Array.map(theme => {
      let selected = theme == value
      <Bindings.NativePressable.Radio
        key={theme :> string}
        testID={`pollColor-${(theme :> string)}`}
        accessibilityRole=#radio
        accessibilityLabel={labels->Dict.getUnsafe(theme :> string)}
        accessibilityHint={l(Lingui.msgTag`Sets the poll’s color`)}
        accessibilityState={{selected, checked: selected}}
        ariaChecked=selected
        hitSlop={6.}
        onPress={() => {
          if !selected {
            PollControlsUi.selection(haptics)
            onChange(theme)
          }
        }}
        style={({pressed}) => Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          RescriptUi.roundedFull,
          Style.Object(
            dict{
              "width": Bindings.JsValue.toUnknown(slotSize),
              "height": Bindings.JsValue.toUnknown(slotSize),
              "borderWidth": Bindings.JsValue.toUnknown(ringWidth),
              "borderColor": Bindings.JsValue.toUnknown(
                selected ? swatchColor(value) : "transparent",
              ),
              "opacity": Bindings.JsValue.toUnknown(pressed ? 0.7 : 1.),
            },
          ),
        ])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.roundedFull,
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(swatchSize),
                "height": Bindings.JsValue.toUnknown(swatchSize),
                "backgroundColor": Bindings.JsValue.toUnknown(swatchColor(theme)),
              },
            ),
          ])}
        />
      </Bindings.NativePressable.Radio>
    })
    ->React.array}
  </Bindings.NativeView.RadioGroup>
})

let make = \"PollColorBar"
