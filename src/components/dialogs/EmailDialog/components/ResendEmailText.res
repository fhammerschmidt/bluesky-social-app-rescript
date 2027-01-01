module Style = NativeStyle

type props<'result> = {onPress: unit => promise<'result>, style?: Style.t}
@unboxed type status = | @as(null) Idle | @as("sending") Sending | @as("success") Success
let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.componentWithProps
let make = ({onPress, ?style}: props<'result>) => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let (status, setStatus) = ReactState.useDataDispatchState(Idle)
  let setStatus = ReactState.dispatchValue(setStatus)
  let handleOnPress = NativeControl.createAwaitFinallyGuardWithSuccess(
    () => setStatus(Sending),
    () => Wait.wait(1000., onPress()),
    reason => JsExn.throw(reason),
    () => Timer.setTimeout(() => setStatus(Idle), 1000.)->ignore,
    _ => setStatus(Success),
  )
  let {to, onPress: click} = Link.createStaticClick(_ => {
    handleOnPress()->ignore
    NativeEvents.Void
  })
  <Typography
    style={Style.Array([
      atom("italic"),
      atom("leading_snug"),
      Style.Object(theme.atoms.text_contrast_medium),
      style->Option.getOr(Style.Undefined),
    ])}
  >
    {Lingui.transWithComponents(
      Lingui.msg({message: "Don't see an email? <0>Click here to resend.</0>"}),
      dict{
        "0": <Link.InlineText label={l(Lingui.msgTag`Resend`)} to={Link.Path(to)} onPress=click>
          {React.null}
        </Link.InlineText>,
      },
    )}
    {React.string(" ")}
    <NativeControls.StyledText style={Style.Object(dict{"top": JsValue.toUnknown(1)})}>
      {switch status {
      | Idle => React.null
      | Sending => React.jsx(Loader.make, dict{"size": JsValue.toUnknown("xs")})
      | Success =>
        React.jsx(
          SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("xs"),
            "fill": JsValue.toUnknown(theme.palette.positive_500),
          },
        )
      }}
    </NativeControls.StyledText>
  </Typography>
}

let \"ResendEmailText" = make
