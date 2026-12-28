module Style = NativeStyle
module Ui = RescriptUi

module Content = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
    let closeAll = SettingsRootUi.useCloseAllActiveElements()
    let showSignIn = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
      closeAll()
      requestSwitchToAccount({requestedAccount: "none"})
    }, (requestSwitchToAccount, closeAll))
    let showCreateAccount = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
      closeAll()
      requestSwitchToAccount({requestedAccount: "new"})
    }, (requestSwitchToAccount, closeAll))
    <NativeView style={Style.Array([Style.Object(dict{"maxWidth": JsValue.toUnknown(245.)})])}>
      <Link to={Link.Path("/")} label="Bluesky - Home">
        <StarterPackShareUi.Logo allowVariants=false width=32. />
      </Link>
      <NativeView style={Style.Array([Ui.ptLg])}>
        <Typography
          style={Style.Array([
            Ui.text3Xl,
            Ui.fontBold,
            Style.Object(dict{"lineHeight": JsValue.toUnknown(Ui.atomFontSize(Ui.text3Xl))}),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Join the conversation`)}
        </Typography>
      </NativeView>
      <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm, Ui.ptMd])}>
        <Button
          onPress=showCreateAccount
          label={translate(Lingui.msgTag`Create account`)}
          size=#small
          variant=#solid
          color=#primary
        >
          <Button.Text>{Lingui.trans(Lingui.msgTag`Create account`)}</Button.Text>
        </Button>
        <Button
          onPress=showSignIn
          label={translate(Lingui.msgTag`Sign in`)}
          size=#small
          variant=#solid
          color=#secondary
        >
          <Button.Text>{Lingui.trans(Lingui.msgTag`Sign in`)}</Button.Text>
        </Button>
      </NativeView>
      <NativeView
        style={Style.Array([
          Ui.mtMd,
          Ui.wFull,
          Style.Object(dict{"height": JsValue.toUnknown(32.)}),
        ])}
      >
        <SignupRootUi.AppLanguageDropdown />
      </NativeView>
    </NativeView>
  }
}

let make = React.memo(Content.make)
let \"NavSignupCard" = make
