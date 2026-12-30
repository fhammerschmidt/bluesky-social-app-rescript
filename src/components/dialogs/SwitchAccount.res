type props = {control: DialogTypes.control}

@react.componentWithProps
let make = ({control}: props) => {
  let {translate} = Lingui.useLingui()
  let {currentAccount} = SessionContexts.useSession()
  let {onPressSwitchAccount, pendingDid} = UseAccountSwitcher.useAccountSwitcher()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()

  let onSelectAccount = React.useCallback3((account: SessionAccount.t) => {
    if Some(account.did) !== currentAccount->Option.map(account => account.did) {
      control.close(Some(() => onPressSwitchAccount(account, #SwitchAccount)->ignore))
    } else {
      DialogTypes.closeControl(control)
    }
  }, (currentAccount, control, onPressSwitchAccount))
  let onPressAddAccount = React.useCallback2(
    () => control.close(Some(() => setShowLoggedOut(true))),
    (setShowLoggedOut, control),
  )

  <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
    <Dialog.HandleView />
    <Dialog.ScrollableInnerView label={translate(Lingui.msgTag`Switch account`)}>
      <NativeView style={NativeStyle.Array([RescriptUi.gapLg])}>
        <RescriptUi.Text style={NativeStyle.Array([RescriptUi.text2xl, RescriptUi.fontSemiBold])}>
          {Lingui.trans(Lingui.msg({message: "Switch account"}))}
        </RescriptUi.Text>
        <AccountList
          onSelectAccount
          onSelectOther=onPressAddAccount
          otherLabel={translate(Lingui.msgTag`Add account`)}
          pendingDid
        />
      </NativeView>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  </Dialog.OuterView>
}

let \"SwitchAccountDialog" = make
