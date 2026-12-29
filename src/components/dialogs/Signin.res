module Style = NativeStyle
module Ui = RescriptUi

module Inner = {
  type props = {control: DialogTypes.control}

  @react.componentWithProps
  let make = (_: props) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let {gtMobile} = Ui.useBreakpoints()
    let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
    let closeAllActiveElements = SettingsRootUi.useCloseAllActiveElements()
    let showSignIn = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
      closeAllActiveElements()
      requestSwitchToAccount({requestedAccount: "none"})
    }, (requestSwitchToAccount, closeAllActiveElements))
    let showCreateAccount = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
      closeAllActiveElements()
      requestSwitchToAccount({requestedAccount: "new"})
    }, (requestSwitchToAccount, closeAllActiveElements))
    <Dialog.ScrollableInnerView
      label={translate(Lingui.msgTag`Sign in to Bluesky or create a new account`)}
      style={Style.Array([
        Ui.wFull,
        gtMobile
          ? Ui.web(
              Style.Object(
                dict{"width": JsValue.toUnknown("auto"), "maxWidth": JsValue.toUnknown(420.)},
              ),
            )
          : Style.False,
      ])}
    >
      <NativeView style={Style.Array([!AppEnv.isNative ? Ui.p2xl : Style.False])}>
        <NativeView
          style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.justifyCenter, Ui.gapSm, Ui.pbLg])}
        >
          <SplashUi.Logo allowVariants=false width=36. />
          <NativeView style={Style.Object(dict{"paddingTop": JsValue.toUnknown(6.)})}>
            <SplashUi.Logotype width=120. fill={Ui.color(theme.atoms.text)} />
          </NativeView>
        </NativeView>
        <Typography.TextView
          style={Style.Array([
            Ui.textLg,
            Ui.textCenter,
            Style.Object(theme.atoms.text),
            Ui.pb2xl,
            Ui.leadingSnug,
            Ui.mxAuto,
            Style.Object(dict{"maxWidth": JsValue.toUnknown(300.)}),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Sign in or create your account to join the conversation!`)}
        </Typography.TextView>
        <NativeView style={Style.Array([Ui.flexCol, Ui.gapMd])}>
          <Button
            variant=#solid
            color=#primary
            size=#large
            onPress=showCreateAccount
            label={translate(Lingui.msgTag`Create an account`)}
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Create an account`)}</Button.Text>
          </Button>
          <Button
            variant=#solid
            color=#secondary
            size=#large
            onPress=showSignIn
            label={translate(Lingui.msgTag`Sign in`)}
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Sign in`)}</Button.Text>
          </Button>
        </NativeView>
        {AppEnv.isNative
          ? <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(10.)})} />
          : ReactElements.falseNode}
      </NativeView>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  }
}

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let {signinDialogControl: control} = GlobalDialogControls.useGlobalDialogsControlContext()
  <Dialog.OuterView control>
    <Dialog.HandleView />
    <Inner control />
  </Dialog.OuterView>
}

let \"SigninDialog" = make
