module Style = NativeStyle

type props = {onPressNext: unit => unit}

@react.componentWithProps
let make = ({onPressNext}: props) => {
  let {translate: l} = Lingui.useLingui()
  let {gtMobile} = RescriptUi.useBreakpoints()
  <FormContainer
    testID="passwordUpdatedForm"
    style={Style.Array([RescriptUi.gap2xl, gtMobile ? Style.False : RescriptUi.mt5xl])}
  >
    <RescriptUi.Text
      style={Style.Array([RescriptUi.text3Xl, RescriptUi.fontBold, RescriptUi.textCenter])}
    >
      {Lingui.trans(Lingui.msgTag`Password updated!`)}
    </RescriptUi.Text>
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textCenter,
        RescriptUi.mxAuto,
        Style.Object(dict{"maxWidth": JsValue.toUnknown("80%")}),
      ])}
    >
      {Lingui.trans(Lingui.msgTag`You can now sign in with your new password.`)}
    </RescriptUi.Text>
    <NativeView.Styled
      style={RescriptUi.web(Style.Array([RescriptUi.flexRow, RescriptUi.justifyCenter]))}
    >
      <LoginResetUi.Button
        onPress=onPressNext
        label={l(Lingui.msgTag`Close alert`)}
        accessibilityHint={l(Lingui.msgTag`Closes password update alert`)}
        color=#primary
        size=#large
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Okay`)}</BadgeUi.ButtonText>
      </LoginResetUi.Button>
    </NativeView.Styled>
  </FormContainer>
}

let \"PasswordUpdatedForm" = make
