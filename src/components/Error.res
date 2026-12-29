module Style = NativeStyle
module Ui = RescriptUi

type action<'result> = unit => 'result

type secondaryAction<'result> = {
  label: string,
  accessibilityLabel?: string,
  onPress: action<'result>,
}

type props<'retry, 'back, 'secondary> = {
  icon?: TEMPLATE.icon,
  title?: string,
  message?: string,
  onRetry?: action<'retry>,
  onGoBack?: action<'back>,
  hideBackButton?: bool,
  isRetrying?: bool,
  secondaryAction?: secondaryAction<'secondary>,
}

module GoBackButton = {
  @react.component
  let make = (~hasRetry, ~isRetrying=?, ~onGoBack=?) => {
    let {translate} = Lingui.useLingui()
    let goBack = UseGoBack.useGoBack(onGoBack)
    <Button
      variant=#solid
      color={hasRetry ? #secondary : #primary}
      label={translate(Lingui.msgTag`Return to previous page`)}
      onPress={_ => goBack()}
      disabled=?isRetrying
      size=#large
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Go Back"}))}</Button.Text>
    </Button>
  }
}

@react.componentWithProps
let make = (
  {
    ?icon,
    ?title,
    ?message,
    ?onRetry,
    ?onGoBack,
    ?hideBackButton,
    ?isRetrying,
    ?secondaryAction,
  }: props<'retry, 'back, 'secondary>,
) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let {gtMobile} = Breakpoints.useBreakpoints()
  <Layout.CenterView
    style={Style.Array([
      Ui.hFullVh,
      Ui.alignCenter,
      Ui.gap5xl,
      gtMobile ? Style.False : Ui.justifyBetween,
      Style.Object(theme.atoms.border_contrast_low),
      Style.Object(
        dict{"paddingTop": JsValue.toUnknown(175), "paddingBottom": JsValue.toUnknown(110)},
      ),
    ])}
  >
    <NativeView style={Style.Array([Ui.wFull, Ui.alignCenter, Ui.gapLg, Ui.pxMd])}>
      {switch icon {
      | Some(icon) =>
        React.jsx(
          icon,
          dict{
            "size": JsValue.toUnknown("4xl"),
            "fill": JsValue.toUnknown(Ui.color(theme.atoms.text_contrast_medium)),
          },
        )
      | None => ReactElements.undefined
      }}
      <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.text3xl, Ui.textCenter])}>
        {title->Option.map(React.string)->Option.getOr(ReactElements.undefined)}
      </Ui.Text>
      <Ui.Text
        style={Style.Array([
          Ui.textMd,
          Ui.textCenter,
          Style.Object(theme.atoms.text_contrast_high),
          Style.Object(dict{"lineHeight": JsValue.toUnknown(1.4)}),
          gtMobile
            ? Style.Object(dict{"width": JsValue.toUnknown(450)})
            : Style.Array([Ui.wFull, Ui.pxLg]),
        ])}
      >
        {message->Option.map(React.string)->Option.getOr(ReactElements.undefined)}
      </Ui.Text>
    </NativeView>
    <NativeView
      style={Style.Array([
        Ui.gapMd,
        gtMobile
          ? Style.Object(dict{"width": JsValue.toUnknown(350)})
          : Style.Array([Ui.wFull, Ui.pxLg]),
      ])}
    >
      {switch onRetry {
      | Some(retry) =>
        <Button
          color=#primary
          label={translate(Lingui.msgTag`Press to retry`)}
          onPress={_ => retry()->ignore}
          disabled=?isRetrying
          size=#large
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Retry"}))}</Button.Text>
          {isRetrying->Option.getOr(false)
            ? <Button.Icon icon=Loader.make />
            : ReactElements.falseNode}
        </Button>
      | None => ReactElements.undefined
      }}
      {if hideBackButton->Option.getOr(false) {
        React.null
      } else {
        switch secondaryAction {
        | Some(action) =>
          <Button
            color={onRetry->Option.isSome ? #secondary : #primary}
            label={action.accessibilityLabel->Option.getOr(action.label)}
            onPress={_ => action.onPress()->ignore}
            disabled=?isRetrying
            size=#large
          >
            <Button.Text>{React.string(action.label)}</Button.Text>
          </Button>
        | None => <GoBackButton hasRetry={onRetry->Option.isSome} ?isRetrying ?onGoBack />
        }
      }}
    </NativeView>
  </Layout.CenterView>
}
