module Style = NativeStyle

type revealProps = {active: bool, hasPassword: bool, onPress: unit => unit}

module RevealButton = {
  type props = {
    testID: string,
    onPress: unit => unit,
    label: string,
    color: [#secondary],
    size: [#small],
    shape: [#round],
    style: Style.t,
    hitSlop: float,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RevealPasswordButton = {
  @react.componentWithProps
  let make = ({active, hasPassword, onPress}: revealProps) => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let context = TextField.useTextFieldContext()
    let icon = active
      ? SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded"
      : SvgIconEye.\"Eye_Stroke2_Corner0_Rounded"
    if !hasPassword && !context.focused {
      React.null
    } else {
      <NativeView
        style={Style.Array([
          RescriptUi.z10,
          RescriptUi.plSm,
          Style.Object(dict{"marginRight": JsValue.toUnknown(RescriptUi.spaceXs * -1.0)}),
        ])}
      >
        <RevealButton
          testID="showPasswordButton"
          onPress
          label={active ? l(Lingui.msgTag`Hide password`) : l(Lingui.msgTag`Reveal password`)}
          color=#secondary
          size=#small
          shape=#round
          style={Style.Array([RescriptUi.bgTransparent])}
          hitSlop=RescriptUi.spaceSm
        >
          {React.jsx(
            icon,
            dict{
              "size": JsValue.toUnknown("md"),
              "style": JsValue.toUnknown(
                Style.Array([
                  Style.Object(
                    context.focused ? theme.atoms.text : theme.atoms.text_contrast_medium,
                  ),
                ]),
              ),
            },
          )}
        </RevealButton>
      </NativeView>
    }
  }
}

// Secure entry is controlled internally rather than by callers.
type props = TextField.baseInputProps

// The existing TS/native component forwards its open own properties; the
// public ReScript record is typed, and the internal merged object supplies
// the controlled secure entry flag before passing it to TextField.
external forwardedInputProps: dict<unknown> => TextField.inputProps = "%identity"
let excluded = ["isInvalid", "value", "autoCapitalize", "autoCorrect", "hitSlop"]

@react.componentWithProps
let \"PasswordField" = (props: props) => {
  let {?value, ?isInvalid, ?autoCapitalize, ?autoCorrect, ?hitSlop} = props
  let invalid = isInvalid->Option.getOr(false)
  let autoCapitalize = autoCapitalize->Option.getOr(#none)
  let autoCorrect = autoCorrect->Option.getOr(false)
  let hitSlop = hitSlop->Option.getOr(
    NativeEvents.Insets({
      top: RescriptUi.hitSlop20.top,
      bottom: RescriptUi.hitSlop20.bottom,
      left: RescriptUi.hitSlop20.left,
      right: 0.0,
    }),
  )
  let rest = FormControlProps.omit(props, excluded)
  let (revealPassword, setRevealPassword) = React.useState(() => false)
  let forwarded = FormControlProps.merge(
    dict{},
    rest,
    dict{
      "value": JsValue.toUnknown(value),
      "autoCapitalize": JsValue.toUnknown(autoCapitalize),
      "autoCorrect": JsValue.toUnknown(autoCorrect),
      "hitSlop": JsValue.toUnknown(hitSlop),
      "secureTextEntry": JsValue.toUnknown(!revealPassword),
    },
  )
  <TextFieldUi.Root isInvalid=invalid>
    <TextFieldUi.Icon icon=SvgIconLock.\"Lock_Stroke2_Corner0_Rounded" />
    {React.jsx(TextField.\"Input", forwardedInputProps(forwarded))}
    <RevealPasswordButton
      active=revealPassword
      hasPassword={value->Option.map(JsValue.isTruthy)->Option.getOr(false)}
      onPress={() => setRevealPassword(previous => !previous)}
    />
  </TextFieldUi.Root>
}

let make = \"PasswordField"
