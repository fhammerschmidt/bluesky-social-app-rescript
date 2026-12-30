module Style = NativeStyle

type state = Ready | Pending | Success | Failed(string)

let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.component
let make = () => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let cleanError = UseCleanError.useCleanError()
  let {gtPhone} = Alf.useBreakpoints()
  let {mutateAsync: manageEmail2FA} = UseManageEmail2FA.useManageEmail2FA()
  let control = Dialog.useDialogContext()
  let (state, setState) = ReactState.useDataDispatchState(Ready)
  let setState = ReactState.dispatchValue(setState)

  let guard = NativeControl.createAwaitGuard(
    () => Wait.wait(1000., manageEmail2FA(UseManageEmail2FA.Enable({}))),
    () => {
      setState(Success)
      Timer.setTimeout(() => control.close(None), 1000.)->ignore
    },
    reason => {
      Logger.logger.error(
        LoggerTypes.Text("Manage2FA: enable email 2FA failed"),
        Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
      )
      let {clean} = cleanError(reason)
      let error = switch clean {
      | Some(clean) if JsValue.isTruthy(clean) => clean
      | _ => l(Lingui.msgTag`Failed to update email 2FA settings`)
      }
      setState(Failed(error))
    },
  )
  let handleManageEmail2FA = () => {
    setState(Pending)
    guard()
  }
  <NativeView style={Style.Array([atom("gap_lg")])}>
    <NativeView style={Style.Array([atom("gap_sm")])}>
      <Typography style={Style.Array([atom("text_xl"), atom("font_bold"), atom("leading_snug")])}>
        {Lingui.trans(Lingui.msgTag`Enable email 2FA`)}
      </Typography>
      <Typography
        style={Style.Array([
          atom("text_sm"),
          atom("leading_snug"),
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Require an email code to sign in to your account.`)}
      </Typography>
    </NativeView>
    {switch state {
    | Failed(error) if JsValue.isTruthy(error) =>
      <Admonition kind=#error>{React.string(error)}</Admonition>
    | _ => ReactElements.falseNode
    }}
    <NativeView
      style={Style.Array([
        atom("gap_sm"),
        gtPhone ? Style.Array([atom("flex_row_reverse")]) : Style.False,
      ])}
    >
      <Button.Async
        label={l(Lingui.msgTag`Enable`)}
        size=#large
        variant=#solid
        color=#primary
        onPress=handleManageEmail2FA
        disabled={state === Pending}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Enable`)}</Button.Text>
        <Button.Icon
          position=#right
          icon={switch state {
          | Pending => Loader.make
          | Success => SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
          | Ready | Failed(_) => SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded"
          }}
        />
      </Button.Async>
      <Button
        label={l(Lingui.msgTag`Cancel`)}
        size=#large
        variant=#solid
        color=#secondary
        onPress={_ => control.close(None)}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Cancel`)}</Button.Text>
      </Button>
    </NativeView>
  </NativeView>
}
