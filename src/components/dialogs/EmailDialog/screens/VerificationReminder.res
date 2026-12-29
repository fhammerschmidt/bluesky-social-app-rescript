module Style = NativeStyle

type props = {config: EmailDialogTypes.screen, showScreen: EmailDialogTypes.screen => unit}
let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.componentWithProps
let make = ({showScreen}: props) => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let {gtPhone, gtMobile} = Alf.useBreakpoints()
  let control = Dialog.useDialogContext()
  let dialogPadding = gtMobile
    ? RescriptUi.padding(atom("p_2xl"))
    : RescriptUi.padding(atom("p_xl"))
  let top = AppEnv.isWeb ? dialogPadding : RescriptUi.padding(atom("p_2xl"))
  let radius = Style.borderRadius(atom("rounded_md"))
  <NativeView style={Style.Array([atom("gap_lg")])}>
    <NativeView
      style={Style.Array([
        atom("absolute"),
        Style.Object(
          dict{
            "top": JsValue.toUnknown(-top),
            "left": JsValue.toUnknown(-dialogPadding),
            "right": JsValue.toUnknown(-dialogPadding),
            "height": JsValue.toUnknown(150),
          },
        ),
      ])}
    >
      <NativeView
        style={Style.Array([
          atom("absolute"),
          atom("inset_0"),
          atom("align_center"),
          atom("justify_center"),
          atom("overflow_hidden"),
          atom("pt_md"),
          Style.Object(theme.atoms.bg_contrast_100),
          Style.Object(
            dict{
              "borderTopLeftRadius": JsValue.toUnknown(radius),
              "borderTopRightRadius": JsValue.toUnknown(radius),
            },
          ),
        ])}
      >
        <GradientFill gradient=Alf.tokens.gradients.primary />
        {React.jsx(
          SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(64),
            "fill": JsValue.toUnknown("white"),
            "style": JsValue.toUnknown(Style.Array([atom("z_10")])),
          },
        )}
      </NativeView>
    </NativeView>
    <NativeView
      style={Style.Array([
        atom("mb_xs"),
        Style.Object(dict{"height": JsValue.toUnknown(150. - dialogPadding)}),
      ])}
    />
    <NativeView style={Style.Array([atom("gap_sm")])}>
      <Typography style={Style.Array([atom("text_xl"), atom("font_bold")])}>
        {Lingui.trans(Lingui.msgTag`Please verify your email`)}
      </Typography>
      <Typography
        style={Style.Array([
          atom("text_sm"),
          atom("leading_snug"),
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(
          Lingui.msgTag`Your email has not yet been verified. Please verify your email in order to enjoy all the features of Bluesky.`,
        )}
      </Typography>
    </NativeView>
    <Divider />
    <NativeView
      style={Style.Array([
        atom("gap_sm"),
        gtPhone ? Style.Array([atom("flex_row_reverse")]) : Style.False,
      ])}
    >
      <Button
        label={l(Lingui.msgTag`Get started`)}
        variant=#solid
        color=#primary
        size=#large
        onPress={_ => showScreen(EmailDialogTypes.Verify({}))}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Get started`)}</Button.Text>
      </Button>
      <Button
        label={l(Lingui.msgTag`Maybe later`)}
        accessibilityHint={l(Lingui.msgTag`Snoozes the reminder`)}
        variant=#ghost
        color=#secondary
        size=#large
        onPress={_ => control.close(None)}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Maybe later`)}</Button.Text>
      </Button>
    </NativeView>
  </NativeView>
}

let \"VerificationReminder" = make
