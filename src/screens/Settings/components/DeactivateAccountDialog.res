module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Prompt = DraftUi.Prompt
type props = {control: BadgeUi.dialogControl}

module Inner = {
  let \"DeactivateAccountDialogInner" = React.component(({control}: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let client = AccountDataDialogsUi.usePdsClient()
    let {logoutCurrentAccount} = AccountDataDialogsUi.useSessionApi()
    let (pending, setPending) = Bindings.ReactState.useBoolState(false)
    let (error, setError) = Bindings.ReactState.useEmptyStringState()
    let handleDeactivate = React.useCallback5(
      Bindings.NativeControl.createAwaitGuard(
        () => {
          setPending(true)
          RescriptAtproto.Client.call(client, AccountDataDialogsUi.deactivateAccount, {})
        },
        () => {
          BadgeUi.closeThen(control, () => logoutCurrentAccount(#Deactivated))
          setPending(false)
        },
        reason => {
          let message = Bindings.JsPromise.rawMessage(reason)
          setError(
            Some(
              message === Bindings.JsValue.toUnknown("Bad token scope")
                ? l(
                    Lingui.msgTag`You're signed in with an App Password. Please sign in with your main password to continue deactivating your account.`,
                  )
                : l(Lingui.msgTag`Something went wrong, please try again`),
            ),
          )
          AccountDataDialogsUi.logDeactivate(reason, {message: "Failed to deactivate account"})
          setPending(false)
        },
      ),
      (client, control, logoutCurrentAccount, l, setPending),
    )
    <>
      <Prompt.Title>{React.string(l(Lingui.msgTag`Deactivate account`))}</Prompt.Title>
      <Prompt.Description>
        {Lingui.trans(
          Lingui.msgTag`Your profile, posts, feeds, and lists will no longer be visible to other Bluesky users. You can reactivate your account at any time by logging in.`,
        )}
      </Prompt.Description>
      <Bindings.NativeView style={Style.Array([RescriptUi.pbXl])}>
        <InterestsSettingsUi.Divider />
        <Bindings.NativeView
          style={Style.Array([RescriptUi.gapSm, RescriptUi.ptLg, RescriptUi.pbXl])}
        >
          <RescriptUi.Text
            style={Style.Array([
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.leadingSnug,
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`There is no time limit for account deactivation, come back any time.`,
            )}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.leadingSnug,
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`If you're trying to change your handle or email, do so before you deactivate.`,
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <InterestsSettingsUi.Divider />
      </Bindings.NativeView>
      <Prompt.Actions>
        <AccountDataDialogsUi.DeactivateButton
          color=#negative
          size=#large
          label={l(Lingui.msgTag`Yes, deactivate`)}
          onPress=handleDeactivate
        >
          <BadgeUi.ButtonText>{React.string(l(Lingui.msgTag`Yes, deactivate`))}</BadgeUi.ButtonText>
          {pending
            ? <AccountDataDialogsUi.LoadingIcon
                icon=AccountDataDialogsUi.loaderIcon position=#right
              />
            : Bindings.ReactElements.falseNode}
        </AccountDataDialogsUi.DeactivateButton>
        <Prompt.Cancel />
      </Prompt.Actions>
      {switch error {
      | Some(error) if Bindings.JsValue.isTruthy(error) =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.gapSm,
            RescriptUi.mtMd,
            RescriptUi.pMd,
            RescriptUi.roundedSm,
            Style.Object(t.atoms.bg_contrast_25),
          ])}
        >
          {React.jsx(
            SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("md"),
              "fill": Bindings.JsValue.toUnknown(RescriptUi.negative400(t.palette)),
            },
          )}
          <RescriptUi.Text style={Style.Array([RescriptUi.flex1, RescriptUi.leadingSnug])}>
            {React.string(error)}
          </RescriptUi.Text>
        </Bindings.NativeView>
      | Some(error) => React.string(error)
      | None => Bindings.ReactElements.undefined
      }}
    </>
  })

  let make = \"DeactivateAccountDialogInner"
}

let \"DeactivateAccountDialog" = React.component(({control}: props) =>
  <Prompt.Outer control>
    <Inner control />
  </Prompt.Outer>
)

let make = \"DeactivateAccountDialog"
