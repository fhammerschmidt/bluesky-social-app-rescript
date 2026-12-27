module Style = NativeStyle
type props = {onSelectAccount: option<SessionAccount.t> => unit, onPressBack: unit => unit}

@react.componentWithProps
let make = ({onSelectAccount, onPressBack}: props) => {
  let (pendingDid, setPendingDid) = ReactState.useNullStringState(Null.null)
  let {translate: l} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let {currentAccount} = SessionAccount.useSession()
  let {resumeSession} = SessionAccount.useResumeApi()
  let {setShowLoggedOut} = HomeScreenUi.useLoggedOutViewControls()

  let onSelect = React.useCallback7(
    NativeControl.createSelectedAwaitGuardAfter((account: SessionAccount.t) => {
      if JsValue.isTruthy(pendingDid) {
        // Ignore concurrent account selection while resuming a session.
        None
      } else if !JsValue.isTruthy(account.accessJwt) {
        onSelectAccount(Some(account))
        None
      } else if (
        Some(account.did) === currentAccount->Option.map(account => account.SessionAccount.did)
      ) {
        setShowLoggedOut(false)
        LoginRootUi.toast(l(Lingui.msgTag`Already signed in as @${Lingui.Text(account.handle)}`))
        None
      } else {
        Some(
          (
            {
              start: () => {
                setPendingDid(Null.Value(account.did))
                resumeSession(account, true)
              },
              onSuccess: () => {
                PostUi.metric(
                  analytics,
                  "account:loggedIn",
                  dict{
                    "logContext": JsValue.toUnknown("ChooseAccountForm"),
                    "withPassword": JsValue.toUnknown(false),
                  },
                )
                LoginRootUi.toast(l(Lingui.msgTag`Signed in as @${Lingui.Text(account.handle)}`))
              },
              onFailure: reason => {
                LoginRootUi.warn(
                  "choose account: initSession failed",
                  {message: JsPromise.errorMessage(reason)},
                )
                onSelectAccount(Some(account))
              },
              after: () => setPendingDid(Null.null),
            }: NativeControl.awaitSelectionAfter<unit>
          ),
        )
      }
    }),
    (currentAccount, resumeSession, pendingDid, onSelectAccount, setShowLoggedOut, l, analytics),
  )

  <FormContainer
    testID="chooseAccountForm"
    titleText={Lingui.trans(Lingui.msgTag`Select account`)}
    style=?{AppEnv.isWeb ? Some(Style.Array([RescriptUi.py2xl])) : None}
  >
    <NativeView>
      {AppEnv.isWeb
        ? <TextFieldUi.LabelText>
            {Lingui.trans(Lingui.msgTag`Sign in as…`)}
          </TextFieldUi.LabelText>
        : React.null}
      <AccountList
        onSelectAccount={account => onSelect(account)->ignore}
        onSelectOther={() => onSelectAccount(None)}
        pendingDid
      />
    </NativeView>
    {AppEnv.isWeb
      ? <NativeView style={Style.Array([RescriptUi.flexRow])}>
          <LoginFormUi.Button
            label={l(Lingui.msgTag`Back`)} color=#secondary size=#large onPress=onPressBack
          >
            <LoginFormUi.ButtonText>{React.string(l(Lingui.msgTag`Back`))}</LoginFormUi.ButtonText>
          </LoginFormUi.Button>
          <NativeView style={Style.Array([RescriptUi.flex1])} />
        </NativeView>
      : React.null}
  </FormContainer>
}

let \"ChooseAccountForm" = make
