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

// The public password control accepts the same open native prop set as TextField,
// with secure entry controlled internally rather than by callers.
type fields = {
  isInvalid: option<bool>,
  value: option<string>,
  autoCapitalize: option<string>,
  autoCorrect: option<bool>,
  hitSlop: option<NativeEvents.hitSlopInput>,
}

external fields: dict<unknown> => fields = "%identity"
let excluded = ["isInvalid", "value", "autoCapitalize", "autoCorrect", "hitSlop"]

let \"PasswordField" = React.component(props => {
  let {value, isInvalid, autoCapitalize, autoCorrect, hitSlop} = fields(props)
  let invalid = isInvalid->Option.getOr(false)
  let autoCapitalize = autoCapitalize->Option.getOr("none")
  let autoCorrect = autoCorrect->Option.getOr(false)
  let hitSlop = hitSlop->Option.getOr(
    NativeEvents.Insets({
      top: RescriptUi.hitSlop20.top,
      bottom: RescriptUi.hitSlop20.bottom,
      left: RescriptUi.hitSlop20.left,
      right: 0.0,
    }),
  )
  let rest = TextFieldOpenProps.omit(props, excluded)
  let (revealPassword, setRevealPassword) = React.useState(() => false)
  let forwarded = TextFieldOpenProps.merge(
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
    {React.jsx(TextField.\"Input", forwarded)}
    <RevealPasswordButton
      active=revealPassword
      hasPassword={value->Option.map(JsValue.isTruthy)->Option.getOr(false)}
      onPress={() => setRevealPassword(previous => !previous)}
    />
  </TextFieldUi.Root>
})

let make = \"PasswordField"
