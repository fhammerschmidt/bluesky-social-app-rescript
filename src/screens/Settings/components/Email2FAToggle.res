module Lingui = Bindings.Lingui

let \"Email2FAToggle" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {translate: l} = Lingui.useLingui()
  let {currentAccount} = SettingsAccountUi.useSession()
  let disableDialogControl = BadgeUi.useDialogControl()
  let emailDialogControl = GlobalDialogControls.useEmailDialogControl()
  let onToggle = React.useCallback1(
    (_event: RescriptUi.gestureEvent) => emailDialogControl.open_(EmailDialogTypes.Manage2FA({})),
    [emailDialogControl],
  )
  <>
    <SettingsPrivacyControlsUi.DisableEmail2FADialog control=disableDialogControl />
    <SettingsList.BadgeButtonComponent
      label={switch currentAccount {
      | Nullable.Value(account) if JsValue.isTruthy(account.emailAuthFactor) =>
        l(Lingui.msgTag`Change`)
      | _ => l(Lingui.msgTag`Enable`)
      }}
      onPress=onToggle
    />
  </>
})

let make = \"Email2FAToggle"
