module Style = NativeStyle

module RetryButton = {
  type props<'result> = {
    testID: string,
    onPress: unit => 'result,
    label: string,
    accessibilityHint: string,
    size: [#small],
    shape: [#round],
    variant: [#ghost],
    hoverStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

type props<'result> = {
  message: string,
  numberOfLines?: float,
  style?: Style.t,
  onPressTryAgain?: unit => 'result,
}

@react.componentWithProps
let make = ({message, ?numberOfLines, ?style, ?onPressTryAgain}: props<'result>) => {
  let {translate} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let gutter = InterestsSettingsUi.useGutters([#base])
  let white = RescriptUi.white(theme.palette)
  <RescriptUi.LayoutCenter>
    <NativeView
      testID="errorMessageView"
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        gutter,
        RescriptUi.pySm,
        Style.Object(dict{"backgroundColor": JsValue.toUnknown(RescriptUi.pink(theme.palette))}),
        RescriptUi.gapMd,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {React.jsx(
        SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
        dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(white)},
      )}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.fontMedium,
          RescriptUi.leadingSnug,
          RescriptUi.textMd,
          Style.Object(dict{"color": JsValue.toUnknown(white)}),
        ])}
        ?numberOfLines
      >
        {React.string(message)}
      </RescriptUi.Text>
      {switch onPressTryAgain {
      | Some(onPress) =>
        <RetryButton
          testID="errorMessageTryAgainButton"
          onPress
          label={translate(Lingui.msgTag`Retry`)}
          accessibilityHint={translate(Lingui.msgTag`Retries the last action, which errored out`)}
          size=#small
          shape=#round
          variant=#ghost
          hoverStyle={Style.Object(
            dict{"backgroundColor": JsValue.toUnknown(RescriptUi.alpha(white, 0.2))},
          )}
        >
          {React.jsx(
            SvgIconArrowRotate.\"ArrowRotateClockwise_Stroke2_Corner0_Rounded",
            dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(white)},
          )}
        </RetryButton>
      | None => ReactElements.undefined
      }}
    </NativeView>
  </RescriptUi.LayoutCenter>
}

let \"ErrorMessage" = make
