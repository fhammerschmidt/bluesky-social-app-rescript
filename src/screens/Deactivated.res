module Ui = RescriptUi
module Style = NativeStyle

type props = {}
let columnWidth = 400

@react.componentWithProps
let make = (_: props) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let insets = NativeSafeArea.useInsets()
  let {currentAccount, accounts} = SessionContexts.useSession()
  let {onPressSwitchAccount, pendingDid} = UseAccountSwitcher.useAccountSwitcher()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
  let hasOtherAccounts = accounts->Array.length > 1
  let {logoutCurrentAccount, refreshSession} = SessionContexts.useSessionApi()
  let client = SessionContexts.usePdsClient()
  let (pending, setPending) = ReactState.useBoolState(false)
  // The original retains a previous error while a new attempt is pending.
  let (error, setError) = ReactState.useEmptyStringState()
  let queryClient = ReactQuery.useQueryClient()

  let onSelectAccount = React.useCallback2((account: SessionAccount.t) => {
    if Some(account.did) !== currentAccount->Option.map(account => account.did) {
      onPressSwitchAccount(account, #SwitchAccount)->ignore
    }
  }, (currentAccount, onPressSwitchAccount))
  let onPressAddAccount = React.useCallback1(() => setShowLoggedOut(true), [setShowLoggedOut])
  let onPressLogout = React.useCallback1(_ => {
    // The navigator is about to unmount; reset the web URL before signing out.
    if AppEnv.isWeb {
      BrowserNavigation.pushNullHistoryEntry("", "/")
    }
    logoutCurrentAccount(#Deactivated)
  }, [logoutCurrentAccount])

  let handleActivate = React.useCallback6(
    NativeControl.createAwaitGuard(
      async (_: unit) => {
        setPending(true)
        await RescriptAtproto.Client.callWithoutParams(client, AccountDataDialogsUi.activateAccount)
        await ReactQuery.resetAllQueries(queryClient)
        let _ = await refreshSession()
      },
      () => setPending(false),
      reason => {
        setError(
          Some(
            if ConvoHistoryPolicy.isErrorMaybeAppPasswordPermissions(reason) {
              translate(
                Lingui.msgTag`You're signed in with an App Password. Please sign in with your main password to continue deactivating your account.`,
              )
            } else {
              translate(Lingui.msgTag`Something went wrong, please try again`)
            },
          ),
        )
        AccountDataDialogsUi.logDeactivate(reason, {message: "Failed to activate account"})
        setPending(false)
      },
    ),
    (translate, client, refreshSession, setPending, setError, queryClient),
  )

  <NativeView style={Style.Array([Ui.utilScreenOuter, Ui.flex1])}>
    <Layout.ContentView
      ignoreTabletLayoutOffset=true
      contentContainerStyle={Style.Array([
        Ui.px2xl,
        Style.Object(
          dict{
            "paddingTop": JsValue.toUnknown(
              if AppEnv.isWeb {
                64.
              } else {
                insets.top + 16.
              },
            ),
            "paddingBottom": JsValue.toUnknown(
              if AppEnv.isWeb {
                64.
              } else {
                insets.bottom
              },
            ),
          },
        ),
      ])}
    >
      <NativeView
        style={Style.Array([
          Ui.wFull,
          Style.Object(
            dict{
              "marginHorizontal": JsValue.toUnknown("auto"),
              "maxWidth": JsValue.toUnknown(columnWidth),
            },
          ),
        ])}
      >
        <NativeView style={Style.Array([Ui.wFull, Ui.justifyCenter, Ui.alignCenter, Ui.pb5xl])}>
          <SplashUi.Logo allowVariants=false width=40. />
        </NativeView>
        <NativeView style={Style.Array([Ui.gapXs, Ui.pb3xl])}>
          <Ui.Text style={Style.Array([Ui.textXl, Ui.fontSemiBold, Ui.leadingSnug])}>
            {Lingui.trans(Lingui.msg({message: "Welcome back!"}))}
          </Ui.Text>
          <Ui.Text style={Style.Array([Ui.textSm, Ui.leadingSnug])}>
            {Lingui.trans(
              Lingui.optionalTextMsgTag`You previously deactivated @${currentAccount->Option.map(
                account => account.handle,
              )}.`,
            )}
          </Ui.Text>
          <Ui.Text style={Style.Array([Ui.textSm, Ui.leadingSnug, Ui.pbMd])}>
            {Lingui.trans(
              Lingui.msg({
                message: "You can reactivate your account to continue logging in. Your profile and posts will be visible to other users.",
              }),
            )}
          </Ui.Text>
          <NativeView style={Style.Array([Ui.gapSm])}>
            <Button.Async
              label={translate(Lingui.msgTag`Reactivate your account`)}
              size=#large
              variant=#solid
              color=#primary
              onPress=handleActivate
            >
              <Button.Text>
                {Lingui.trans(Lingui.msg({message: "Yes, reactivate my account"}))}
              </Button.Text>
              {if pending {
                <Button.Icon icon=Loader.make position=#right />
              } else {
                ReactElements.falseNode
              }}
            </Button.Async>
            <Button
              label={translate(Lingui.msgTag`Cancel reactivation and sign out`)}
              size=#large
              variant=#solid
              color=#secondary
              onPress=onPressLogout
            >
              <Button.Text>{Lingui.trans(Lingui.msg({message: "Cancel"}))}</Button.Text>
            </Button>
          </NativeView>
          {switch error {
          | Some(message) if message != "" =>
            <NativeView
              style={Style.Array([
                Ui.flexRow,
                Ui.gapSm,
                Ui.mtMd,
                Ui.pMd,
                Ui.roundedSm,
                Style.Object(theme.atoms.bg_contrast_25),
              ])}
            >
              {React.jsx(
                SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown("md"),
                  "fill": JsValue.toUnknown(theme.palette.negative_400),
                },
              )}
              <Ui.Text style={Style.Array([Ui.flex1, Ui.leadingSnug])}>
                {React.string(message)}
              </Ui.Text>
            </NativeView>
          | _ => React.null
          }}
        </NativeView>
        <NativeView style={Style.Array([Ui.pb3xl])}>
          <Divider />
        </NativeView>
        {if hasOtherAccounts {
          <>
            <Ui.Text
              style={Style.Array([
                Style.Object(theme.atoms.text_contrast_medium),
                Ui.pbMd,
                Ui.leadingSnug,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Or, sign in to one of your other accounts."}))}
            </Ui.Text>
            <AccountList
              onSelectAccount
              onSelectOther=onPressAddAccount
              otherLabel={translate(Lingui.msgTag`Add account`)}
              pendingDid
            />
          </>
        } else {
          <>
            <Ui.Text
              style={Style.Array([
                Style.Object(theme.atoms.text_contrast_medium),
                Ui.pbMd,
                Ui.leadingSnug,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Or, continue with another account."}))}
            </Ui.Text>
            <Button
              label={translate(Lingui.msgTag`Sign in or create an account`)}
              size=#large
              variant=#solid
              color=#secondary
              onPress={_ => setShowLoggedOut(true)}
            >
              <Button.Text>
                {Lingui.trans(Lingui.msg({message: "Sign in or create an account"}))}
              </Button.Text>
            </Button>
          </>
        }}
      </NativeView>
    </Layout.ContentView>
  </NativeView>
}

let \"Deactivated" = make
