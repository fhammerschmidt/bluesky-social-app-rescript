module Style = NativeStyle
module Ui = RescriptUi

type props<'result> = {
  title: string,
  message: string,
  details?: string,
  onPressTryAgain?: unit => 'result,
  testID?: string,
  showHeader?: bool,
}

@react.componentWithProps
let make = ({title, message, ?details, ?onPressTryAgain, ?testID, ?showHeader}: props<'result>) => {
  let theme = Ui.useTheme()
  let palette = UsePalette.usePalette(#default)
  let {translate} = Lingui.useLingui()
  <Layout.CenterView ?testID>
    {if showHeader->Option.getOr(false) {
      <LayoutHeader.OuterView>
        <LayoutHeader.BackButtonView />
        <LayoutHeader.ContentView>
          <LayoutHeader.TitleTextView>
            {Lingui.trans(Lingui.msg({message: "Error"}))}
          </LayoutHeader.TitleTextView>
        </LayoutHeader.ContentView>
        <LayoutHeader.SlotView />
      </LayoutHeader.OuterView>
    } else {
      ReactElements.falseNode
    }}
    <NativeView style={Style.Array([Ui.pxXl, Ui.py2xl])}>
      <NativeView style={Style.Array([Ui.mbMd, Ui.alignCenter])}>
        <NativeView
          style={Style.Array([
            Ui.roundedFull,
            Style.Object(dict{"width": JsValue.toUnknown(50), "height": JsValue.toUnknown(50)}),
            Ui.alignCenter,
            Ui.justifyCenter,
            Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.contrast_950)}),
          ])}
        >
          {React.jsx(
            SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
            dict{"width": JsValue.toUnknown(24), "style": JsValue.toUnknown(palette.textInverted)},
          )}
        </NativeView>
      </NativeView>
      <Ui.Text style={Style.Array([Ui.textCenter, Ui.fontBold, Ui.text2xl, Ui.mbMd])}>
        {React.string(title)}
      </Ui.Text>
      <Ui.Text style={Style.Array([Ui.textCenter, Ui.textMd, Ui.mbXl])}>
        {React.string(message)}
      </Ui.Text>
      {switch details {
      | Some(details) if JsValue.isTruthy(details) =>
        <NativeView
          style={Style.Array([
            Ui.wFull,
            Ui.border,
            Style.Object(theme.atoms.border_contrast_medium),
            Style.Object(theme.atoms.bg_contrast_25),
            Ui.mbXl,
            Ui.pySm,
            Ui.pxLg,
            Ui.roundedXs,
            Ui.overflowHidden,
          ])}
        >
          <Ui.Text
            testID={testID->Option.getOr("undefined") ++ "-details"}
            style={Style.Array([
              Ui.textCenter,
              Ui.textMd,
              Style.Object(theme.atoms.text_contrast_high),
            ])}
          >
            {React.string(details)}
          </Ui.Text>
        </NativeView>
      | _ => ReactElements.undefined
      }}
      {switch onPressTryAgain {
      | Some(retry) =>
        <NativeView style={Style.Array([Ui.alignCenter])}>
          <Button
            testID="errorScreenTryAgainButton"
            onPress={_ => retry()->ignore}
            variant=#solid
            color=#secondary_inverted
            size=#small
            label={translate(Lingui.msgTag`Retry`)}
            accessibilityHint={translate(Lingui.msgTag`Retries the last action, which errored out`)}
          >
            <Button.Icon
              icon={SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
            />
            <Button.Text>
              {Lingui.trans(Lingui.msg({message: "Try again", context: "action"}))}
            </Button.Text>
          </Button>
        </NativeView>
      | None => ReactElements.undefined
      }}
    </NativeView>
  </Layout.CenterView>
}

let \"ErrorScreen" = make
