module Style = NativeStyle
// Test-only bootstrapping uses the existing local E2E dev environment.
@module("../../../../dev-env/constants") external e2eAppviewDid: string = "E2E_APPVIEW_DID"

@module("#/lib/constants") @scope("BLUESKY_PROXY_HEADER")
external setProxyHeader: string => unit = "set"

NativeLogBox.ignoreAllLogs()

let buttonStyle = Style.Object(
  dict{
    "height": JsValue.toUnknown(1.0),
    "width": JsValue.toUnknown(1.0),
    "backgroundColor": JsValue.toUnknown("red"),
  },
)

setProxyHeader(`${e2eAppviewDid}#bsky_appview`)

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let queryClient = ReactQuery.useQueryClient()
  let {logoutEveryAccount, login} = SessionContexts.useSessionApi()
  let onboardingDispatch = ShellOnboarding.useOnboardingDispatch()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
  let onPressSignInAlice = async () => {
    JsValue.consoleInfo("[E2E] Signing in as Alice")
    await login(
      {service: "http://localhost:3000", identifier: "alice.test", password: "hunter2"},
      #LoginForm,
    )
    setShowLoggedOut(false)
  }
  let onPressSignInBob = async () => {
    JsValue.consoleInfo("[E2E] Signing in as Bob")
    await login(
      {service: "http://localhost:3000", identifier: "bob.test", password: "hunter2"},
      #LoginForm,
    )
    setShowLoggedOut(false)
  }
  let control = (testID, onPress) =>
    <NativePressable.TestAction testID onPress accessibilityRole=#button style=buttonStyle />
  <NativeView
    style={Style.Object(
      dict{
        "position": JsValue.toUnknown("absolute"),
        "top": JsValue.toUnknown(100.0),
        "right": JsValue.toUnknown(0.0),
        "zIndex": JsValue.toUnknown(100.0),
      },
    )}
  >
    {control("e2eSignInAlice", onPressSignInAlice)}
    {control("e2eSignInBob", onPressSignInBob)}
    {control("e2eSignOut", () => logoutEveryAccount(#Settings))}
    {control("e2eGotoHome", () => Navigation.resetToTab(#Home))}
    {control("e2eGotoSettings", () => Navigation.navigate(CommonRoute.Settings({params: ()})))}
    {control("e2eGotoModeration", () => Navigation.navigate(CommonRoute.Moderation({params: ()})))}
    {control("e2eGotoLists", () => Navigation.navigate(CommonRoute.Lists({params: ()})))}
    {control("e2eGotoFeeds", () => Navigation.navigate(CommonRoute.Feeds({params: ()})))}
    {control("storybookBtn", () => Navigation.navigate(CommonRoute.Debug({params: None})))}
    {control("e2eRefreshHome", () =>
      ReactQuery.invalidateQueries(queryClient, {queryKey: ["post-feed"]})
    )}
    {control("e2eOpenLoggedOutView", () => setShowLoggedOut(true))}
    {control("e2eStartOnboarding", () => onboardingDispatch(ShellOnboarding.Start({})))}
  </NativeView>
}

let \"TestCtrls" = make
