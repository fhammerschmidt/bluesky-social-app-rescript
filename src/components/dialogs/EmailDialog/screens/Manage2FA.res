type props = {config: EmailDialogTypes.screen, showScreen: EmailDialogTypes.screen => unit}
type requested = Enable | Disable

@react.componentWithProps
let make = ({showScreen}: props) => {
  let {isEmailVerified, email2FAEnabled} = UseAccountEmailState.useAccountEmailState()
  let (requestedAction, setRequestedAction) = ReactState.useOptionalDataState(None)
  React.useEffect2(() => {
    if !isEmailVerified {
      showScreen(
        EmailDialogTypes.Verify({
          instructions: [
            React.jsxKeyed(
              Lingui.transComponent,
              Lingui.msgTag`You need to verify your email address before you can enable email 2FA.`,
              ~key="2fa",
              (),
            ),
          ],
          onVerify: () => showScreen(EmailDialogTypes.Manage2FA({})),
        }),
      )
    }
    None
  }, (isEmailVerified, showScreen))

  // Keep the initially requested action even when the account's 2FA state changes.
  let action = switch requestedAction {
  | Some(action) => action
  | None =>
    let action = email2FAEnabled ? Disable : Enable
    setRequestedAction(Some(action))
    action
  }
  switch action {
  | Enable => <Email2FAEnable />
  | Disable => <Email2FADisable />
  }
}

let \"Manage2FA" = make
