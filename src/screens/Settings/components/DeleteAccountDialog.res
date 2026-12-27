module Style = NativeStyle
module Prompt = DraftUi.Prompt
module Ui = DeleteAccountUi
type props = {control: BadgeUi.dialogControl, deactivateDialogControl: BadgeUi.dialogControl}

module Inner = {
  let \"DeleteAccountDialogInner" = React.component(({control, deactivateDialogControl}: props) => {
    let passwordRef = React.useRef(Nullable.null)
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let cleanError = UseCleanError.useCleanError()
    let client = AccountDataDialogsUi.usePdsClient()
    let chatClient = AccountDataDialogsUi.useChatClient()
    let {?currentAccount} = BadgeUi.useSession()
    let {removeAccount} = Ui.useSessionApi()
    let (emailState, setEmailState) = ReactState.useVariantState(#default)
    let (emailSentCount, setEmailSentCount) = ReactState.IntUpdate.useState(0)
    let (step, setStep) = ReactState.useVariantState(#sendCode)
    let (confirmCode, setConfirmCode) = ReactState.useStringState("")
    let (password, setPassword) = ReactState.useStringState("")
    let (error, setRawError) = ReactState.useOptionalDataState(Some(JsValue.toUnknown("")))
    let setError = value => setRawError(typeof(value) == #undefined ? None : Some(value))
    let clearError = () => setError(JsValue.toUnknown(""))
    let sendEmail = React.useCallback4(() =>
      if emailState == #pending {
        Promise.resolve()
      } else {
        NativeControl.createAwaitFinallyGuardWithSuccess(
          () => (),
          () => {
            setEmailState(#pending)
            RescriptAtproto.Client.callWithoutParams(client, Ui.requestDelete)
          },
          reason => {
            let result = cleanError(reason)
            setError(UseCleanError.cleanMessage(reason, result))
            Ui.logError(
              UseCleanError.rawMessage(reason, result),
              {message: "Failed to send account deletion verification email"},
            )
          },
          () => setEmailState(#default),
          _ => {
            clearError()
            setEmailSentCount(ReactState.IntUpdate.Modify(count => count + 1))
            setStep(#verifyCode)
          },
        )()
      }
    , (client, cleanError, emailState, setEmailState))
    let confirmDeletion = ReactState.useCallback9(() => {
      let token = ref("")
      NativeControl.createAwaitPairGuard(
        () => {
          clearError()
          switch currentAccount {
          | Some(account) if JsValue.isTruthy(account) && JsValue.isTruthy(account.did) => ()
          | _ => JsError.throwWithMessage("Invalid did")
          }
          let strippedCode = confirmCode->String.replaceRegExp(/\s/gu, "")
          token.contents =
            switch Password.checkAndFormatResetCode(strippedCode) {
            | Password.Valid(code) => code
            | Invalid => strippedCode
            }
          RescriptAtproto.Client.callWithoutParams(chatClient, Ui.chatDelete)
        },
        _ =>
          switch currentAccount {
          | Some(account) =>
            RescriptAtproto.Client.call(
              client,
              Ui.deleteAccount,
              {did: account.did, password, token: token.contents},
            )
          | _ => JsError.throwWithMessage("Invalid did")
          },
        _ =>
          BadgeUi.closeThen(
            control,
            () => {
              SettingsUtilityUi.showToast(
                l(Lingui.msgTag`Your account has been deleted, see ya! ✌️`),
              )
              Ui.resetToTab(#Home)
              switch currentAccount {
              | Some(account) => removeAccount(account)
              | None => ()
              }
            },
          ),
        reason => {
          let result = cleanError(reason)
          setError(UseCleanError.cleanMessage(reason, result))
          Ui.logError(
            UseCleanError.rawMessage(reason, result),
            {message: "Failed to delete account"},
          )
          setConfirmCode("")
          setPassword("")
          setStep(#verifyCode)
        },
      )()
    }, (
      l,
      chatClient,
      cleanError,
      client,
      confirmCode,
      control,
      currentAccount,
      password,
      removeAccount,
    ))
    let handleDeactivate = React.useCallback2(
      () => BadgeUi.closeThen(control, () => BadgeUi.openDialog(deactivateDialogControl)),
      (control, deactivateDialogControl),
    )
    let handleSendEmail = React.useCallback1(() => sendEmail()->ignore, [sendEmail])
    let handleSubmitConfirmCode = React.useCallback0(() =>
      switch passwordRef.current {
      | Nullable.Value(input) => NativeTextInput.focus(input)
      | _ => ()
      }
    )
    let handleDeleteAccount = React.useCallback1(() => setStep(#confirmDeletion), [setStep])
    let handleConfirmDeletion = React.useCallback1(
      () => confirmDeletion()->ignore,
      [confirmDeletion],
    )
    let safeAccount = currentAccount->Option.filter(JsValue.isTruthy)
    let currentHandle = Handles.sanitizeHandle(
      safeAccount->Option.flatMap(Ui.handle)->Option.getOr(""),
      Some("@"),
      None,
    )
    let currentEmail =
      safeAccount->Option.flatMap(AccountSecurityUi.accountEmail)->Option.getOr("(no email)")
    let errorAdmonition = () =>
      switch error {
      | Some(value) if JsValue.isTruthy(value) =>
        <ModerationDialogUi.Admonition style={Style.Array([RescriptUi.mtLg])} kind=#error>
          <RescriptUi.Text style={Style.Array([RescriptUi.flex1, RescriptUi.leadingSnug])}>
            {Ui.rawErrorNode(value)}
          </RescriptUi.Text>
        </ModerationDialogUi.Admonition>
      | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(error))
      }
    let emailSpan = () =>
      <Ui.Span style={Style.Array([RescriptUi.fontSemiBold, Style.Object(t.atoms.text)])} />
    let resendLink = () =>
      React.jsx(
        Ui.staticLink,
        dict{
          "label": JsValue.toUnknown(l(Lingui.msgTag`Click here to resend the email`)),
          ...DmStatusUi.createStaticClick(handleSendEmail),
        },
      )
    switch step {
    | #sendCode =>
      <>
        <Prompt.Content>
          <Prompt.Title>
            {React.string(l(Lingui.msgTag`Delete account “${Lingui.Text(currentHandle)}”`))}
          </Prompt.Title>
          <Prompt.Description>
            {Lingui.transWithComponents(
              Lingui.msgTag`For security reasons, we’ll need to send a confirmation code to your email address <0>${Lingui.Text(
                currentEmail,
              )}</0>.`,
              dict{"0": emailSpan()},
            )}
          </Prompt.Description>
        </Prompt.Content>
        <Prompt.Actions>
          <Prompt.Action
            icon={emailState == #pending
              ? AccountDataDialogsUi.loaderIcon
              : SvgIconEnvelope.\"Envelope_Stroke2_Corner0_Rounded"}
            cta={l(Lingui.msgTag`Send email`)}
            shouldCloseOnPress=false
            onPress=handleSendEmail
          />
          <Prompt.Cancel />
        </Prompt.Actions>
        {errorAdmonition()}
        <ModerationDialogUi.Admonition style={Style.Array([RescriptUi.mtLg])} kind=#tip>
          {Lingui.transWithComponents(
            Lingui.msgTag`You can also <0>temporarily deactivate</0> your account instead. Your profile, posts, feeds, and lists will no longer be visible to other Bluesky users. You can reactivate your account at any time by logging in.`,
            dict{
              "0": React.jsx(
                Ui.staticLink,
                dict{
                  "label": JsValue.toUnknown(l(Lingui.msgTag`Temporarily deactivate your account`)),
                  ...DmStatusUi.createStaticClick(handleDeactivate),
                },
              ),
            },
          )}
        </ModerationDialogUi.Admonition>
      </>
    | #verifyCode =>
      <>
        <Prompt.Content>
          <Prompt.Title>
            {React.string(l(Lingui.msgTag`Delete account “${Lingui.Text(currentHandle)}”`))}
          </Prompt.Title>
          <Prompt.Description>
            {Lingui.transWithComponents(
              Lingui.msgTag`Check <0>${Lingui.Text(
                currentEmail,
              )}</0> for an email with the confirmation code to enter below:`,
              dict{"0": emailSpan()},
            )}
          </Prompt.Description>
        </Prompt.Content>
        <NativeView style={Style.Array([RescriptUi.mbXs])}>
          <TextFieldUi.LabelText>
            {Lingui.trans(Lingui.msgTag`Confirmation code`)}
          </TextFieldUi.LabelText>
          <AccountSecurityUi.TokenField
            value=confirmCode onChangeText=setConfirmCode onSubmitEditing=handleSubmitConfirmCode
          />
        </NativeView>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            RescriptUi.mbLg,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
        >
          {emailSentCount > 1
            ? Lingui.transWithComponents(
                Lingui.msgTag`Email sent! <0>Click here to resend.</0>`,
                dict{"0": resendLink()},
              )
            : Lingui.transWithComponents(
                Lingui.msgTag`Don’t see a code? <0>Click here to resend.</0>`,
                dict{"0": resendLink()},
              )}
          {React.string(" ")}
          <Ui.Span style={Style.Object(dict{"top": JsValue.toUnknown(1)})}>
            {emailState == #pending ? <Ui.Loader size=#xs /> : React.null}
          </Ui.Span>
        </RescriptUi.Text>
        <NativeView style={Style.Array([RescriptUi.mbXl])}>
          <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Password`)}</TextFieldUi.LabelText>
          <PasswordField
            inputRef={ReactRef.Object(passwordRef)}
            testID="newPasswordInput"
            label={l(Lingui.msgTag`Enter your password`)}
            returnKeyType=#done
            autoComplete=#off
            clearButtonMode=#"while-editing"
            passwordRules="minlength: 8};"
            value=password
            onChangeText=setPassword
            onSubmitEditing={_ => handleDeleteAccount()}
          />
        </NativeView>
        <Prompt.Actions>
          <Prompt.Action
            color=#negative
            disabled={!Ui.isValidCode(confirmCode) || String.length(password) < 8}
            cta={l(Lingui.msgTag`Delete my account`)}
            shouldCloseOnPress=false
            onPress=handleDeleteAccount
          />
          <Prompt.Cancel />
        </Prompt.Actions>
        {errorAdmonition()}
      </>
    | #confirmDeletion =>
      <>
        <Prompt.Content>
          <Prompt.Title>
            {React.string(l(Lingui.msgTag`Are you really, really sure?`))}
          </Prompt.Title>
          <Prompt.Description>
            {Lingui.transWithComponents(
              Lingui.msgTag`This will irreversibly delete your Bluesky account <0>${Lingui.Text(
                currentHandle,
              )}</0> and all associated data. Note that this will affect any other <1>AT Protocol</1> services you use with this account.`,
              dict{
                "0": emailSpan(),
                "1": React.jsx(
                  Ui.staticLink,
                  dict{
                    "to": JsValue.toUnknown("https://bsky.social/about/faq"),
                    "label": JsValue.toUnknown(l(Lingui.msgTag`AT Protocol FAQ`)),
                  },
                ),
              },
            )}
          </Prompt.Description>
        </Prompt.Content>
        <Prompt.Actions>
          <Prompt.Action
            color=#negative
            cta={l(Lingui.msgTag`Yes, delete my account`)}
            shouldCloseOnPress=false
            onPress=handleConfirmDeletion
          />
          <Prompt.Cancel />
        </Prompt.Actions>
      </>
    }
  })

  let make = \"DeleteAccountDialogInner"
}

let \"DeleteAccountDialog" = React.component(({control, deactivateDialogControl}: props) =>
  <Prompt.Outer control>
    <Inner control deactivateDialogControl />
  </Prompt.Outer>
)

let make = \"DeleteAccountDialog"
