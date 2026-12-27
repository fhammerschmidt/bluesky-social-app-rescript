module Style = NativeStyle
type props = SplashUi.props

module Footer = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    <NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        Style.Object(dict{"top": JsValue.toUnknown("auto")}),
        RescriptUi.pxXl,
        RescriptUi.pyLg,
        RescriptUi.borderT,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.flexWrap,
        RescriptUi.gapXl,
        RescriptUi.flex1,
        Style.Object(theme.atoms.border_contrast_medium),
      ])}
    >
      <SplashUi.FooterLink
        label={l(Lingui.msgTag`Learn more about Bluesky`)} to="https://bsky.social"
      >
        {Lingui.trans(Lingui.msgTag`Business`)}
      </SplashUi.FooterLink>
      <SplashUi.FooterLink
        label={l(Lingui.msgTag`Read the Bluesky blog`)} to="https://bsky.social/about/blog"
      >
        {Lingui.trans(Lingui.msgTag`Blog`)}
      </SplashUi.FooterLink>
      <SplashUi.FooterLink
        label={l(Lingui.msgTag`See jobs at Bluesky`)} to="https://bsky.social/about/join"
      >
        {Lingui.trans(
          Lingui.msg({message: "Jobs", comment: "Link to a page with job openings at Bluesky"}),
        )}
      </SplashUi.FooterLink>
      <NativeView style=RescriptUi.flex1 />
      <SignupRootUi.AppLanguageDropdown />
    </NativeView>
  }
}

@react.componentWithProps
let make = ({?onDismiss, onPressSignin, onPressCreateAccount}: props) => {
  let {translate: l} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let {isTabletOrMobile} = AuthLayoutUi.useWebMediaQueries()
  let (showClipOverlay, setShowClipOverlay) = BadgeUi.useBoolState(false)
  React.useEffect0(() => {
    let clip = Url.params(BrowserLocation.search)->Url.get("clip")
    if clip === Null.Value("true") {
      setShowClipOverlay(BadgeUi.Value(true))
      StarterPackLandingScreen.postAppClipMessage({action: #present})
    }
    None
  })
  let kawaii = HomeHeaderUi.useLogoVariant() == "kawaii"
  <>
    {switch onDismiss {
    | Some(onDismiss) =>
      <NativePressable
        accessibilityRole=#button
        style={Style.Object(
          dict{
            "position": JsValue.toUnknown("absolute"),
            "top": JsValue.toUnknown(20.),
            "right": JsValue.toUnknown(20.),
            "padding": JsValue.toUnknown(20.),
            "zIndex": JsValue.toUnknown(100.),
          },
        )}
        onPress=onDismiss
      >
        {React.jsx(
          SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(24.),
            "style": JsValue.toUnknown(theme.atoms.text),
          },
        )}
      </NativePressable>
    | None => React.null
    }}
    <SplashUi.Center
      style={Style.Array([RescriptUi.hFull, RescriptUi.flex1])} ignoreTabletLayoutOffset=true
    >
      <NativeView
        testID="noSessionView"
        style={Style.Array([
          RescriptUi.hFull,
          RescriptUi.justifyCenter,
          Style.Object(dict{"paddingBottom": JsValue.toUnknown("20vh")}),
          isTabletOrMobile ? RescriptUi.pb5xl : Style.False,
          Style.Object(theme.atoms.border_contrast_medium),
          RescriptUi.alignCenter,
          RescriptUi.gap5xl,
          RescriptUi.flex1,
        ])}
      >
        <LoggedOutUi.ErrorBoundary>
          <NativeView style={Style.Array([RescriptUi.justifyCenter, RescriptUi.alignCenter])}>
            <SplashUi.Logo width={kawaii ? 300. : 92.} fill="sky" />
            {!kawaii
              ? <NativeView style={Style.Array([RescriptUi.pbSm, RescriptUi.pt5xl])}>
                  <SplashUi.Logotype width=161. fill={RescriptUi.color(theme.atoms.text)} />
                </NativeView>
              : React.null}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {Lingui.trans(Lingui.msgTag`What's up?`)}
            </RescriptUi.Text>
          </NativeView>
          <NativeView
            testID="signinOrCreateAccount"
            style={Style.Array([
              RescriptUi.wFull,
              RescriptUi.pxXl,
              RescriptUi.gapMd,
              RescriptUi.pb2xl,
              Style.Object(dict{"maxWidth": JsValue.toUnknown(320.)}),
            ])}
          >
            <SplashUi.Button
              testID="createAccountButton"
              onPress=onPressCreateAccount
              label={l(Lingui.msgTag`Create new account`)}
              accessibilityHint={l(Lingui.msgTag`Opens flow to create a new Bluesky account`)}
              size=#large
              variant=#solid
              color=#primary
            >
              <LoginFormUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Create account`)}
              </LoginFormUi.ButtonText>
            </SplashUi.Button>
            <SplashUi.Button
              testID="signInButton"
              onPress=onPressSignin
              label={l(Lingui.msgTag`Sign in`)}
              accessibilityHint={l(
                Lingui.msgTag`Opens flow to sign in to your existing Bluesky account`,
              )}
              size=#large
              variant=#solid
              color=#secondary
            >
              <LoginFormUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Sign in`)}
              </LoginFormUi.ButtonText>
            </SplashUi.Button>
          </NativeView>
        </LoggedOutUi.ErrorBoundary>
      </NativeView>
      <Footer />
    </SplashUi.Center>
    <SplashUi.ClipOverlay visible=showClipOverlay setIsVisible=setShowClipOverlay />
  </>
}

let \"SplashScreen" = make
