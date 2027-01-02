module Style = NativeStyle
module Ui = RescriptUi

type props = {control: UseWelcomeModal.control}

@module("../../assets/images/welcome-modal-bg.jpg")
external welcomeModalBg: ExpoImage.asset = "default"

@react.componentWithProps
let make = ({control}: props) => {
  let {translate} = Lingui.useLingui()
  let analytics = Analytics.useAnalytics()
  let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
  let {gtMobile} = Breakpoints.useBreakpoints()
  let (isExiting, setIsExiting) = ReactState.useBoolState(false)
  let (signInLinkHovered, setSignInLinkHovered) = ReactState.useBoolState(false)

  let fadeOutAndClose = () => {
    setIsExiting(true)
    Timer.setTimeout(control.close, 150.)->ignore
  }
  let onPresented = React.useEffectEvent(() =>
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.welcomeModalPresented,
      {},
      None,
    )
  )
  React.useEffect1(() => {
    if control.isOpen {
      onPresented()
    }
    None
  }, [control.isOpen])

  let onPressCreateAccount = _ => {
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.welcomeModalSignupClicked,
      {},
      None,
    )
    control.close()
    requestSwitchToAccount({requestedAccount: "new"})
  }
  let onPressExplore = _ => {
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.welcomeModalExploreClicked,
      {},
      None,
    )
    fadeOutAndClose()
  }
  let onPressSignIn = () => {
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.welcomeModalSigninClicked,
      {},
      None,
    )
    control.close()
    requestSwitchToAccount({requestedAccount: "existing"})
  }
  RadixFocus.useFocusGuards()

  <NativeView
    role=#dialog
    ariaModal=true
    style={Style.Array([
      Ui.fixed,
      Ui.inset0,
      Ui.justifyCenter,
      Ui.alignCenter,
      Style.Object(
        dict{
          "zIndex": JsValue.toUnknown(9999),
          "backgroundColor": JsValue.toUnknown("rgba(0,0,0,0.2)"),
        },
      ),
      Ui.web(Style.Object(dict{"backdropFilter": JsValue.toUnknown("blur(15px)")})),
      isExiting ? Ui.fadeOut : Ui.fadeIn,
    ])}
  >
    <RadixFocus.Scope asChild=true loop=true trapped=true>
      <NativeView
        style={Style.Object(
          Ui.flattenStyleObject(
            Style.Array([
              Style.Object(
                dict{
                  "maxWidth": JsValue.toUnknown(800),
                  "maxHeight": JsValue.toUnknown(600),
                  "width": JsValue.toUnknown("90%"),
                  "height": JsValue.toUnknown("90%"),
                  "backgroundColor": JsValue.toUnknown("#C0DCF0"),
                },
              ),
              Ui.roundedLg,
              Ui.overflowHidden,
              Ui.zoomIn,
            ]),
          ),
        )}
      >
        <ExpoImage.AssetBackground
          source=welcomeModalBg style={Style.Array([Ui.flex1, Ui.justifyCenter])} contentFit=#cover
        >
          <NativeView style={Style.Array([Ui.gap2xl, Ui.alignCenter, Ui.p4xl])}>
            <NativeView
              style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.justifyCenter, Ui.wFull, Ui.p0])}
            >
              <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs])}>
                <SplashUi.Logo allowVariants=false width=26. />
                <Ui.Text
                  style={Style.Array([
                    Ui.text2xl,
                    Ui.fontSemiBold,
                    Ui.userSelectNone,
                    Style.Object(
                      dict{
                        "color": JsValue.toUnknown("#354358"),
                        "letterSpacing": JsValue.toUnknown(-0.5),
                      },
                    ),
                  ])}
                >
                  {React.string("Bluesky")}
                </Ui.Text>
              </NativeView>
            </NativeView>
            <NativeView
              style={Style.Array([Ui.gapSm, Ui.alignCenter, Ui.pt5xl, Ui.pb3xl, Ui.mt2xl])}
            >
              <Ui.Text
                style={Style.Array([
                  gtMobile ? Ui.text4xl : Ui.text3xl,
                  Ui.fontSemiBold,
                  Ui.textCenter,
                  Style.Object(dict{"color": JsValue.toUnknown("#354358")}),
                  Ui.web(
                    Style.Object(
                      dict{
                        "backgroundImage": JsValue.toUnknown(
                          "linear-gradient(180deg, #313F54 0%, #667B99 83.65%, rgba(102, 123, 153, 0.50) 100%)",
                        ),
                        "backgroundClip": JsValue.toUnknown("text"),
                        "WebkitBackgroundClip": JsValue.toUnknown("text"),
                        "WebkitTextFillColor": JsValue.toUnknown("transparent"),
                        "color": JsValue.toUnknown("transparent"),
                        "lineHeight": JsValue.toUnknown(1.2),
                        "letterSpacing": JsValue.toUnknown(-0.5),
                      },
                    ),
                  ),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Real people."}))}
                {React.string("\n")}
                {Lingui.trans(Lingui.msg({message: "Real conversations."}))}
                {React.string("\n")}
                {Lingui.trans(Lingui.msg({message: "Social media you control."}))}
              </Ui.Text>
            </NativeView>
            <NativeView style={Style.Array([Ui.gapMd, Ui.alignCenter])}>
              <NativeView>
                <Button
                  onPress=onPressCreateAccount
                  label={translate(Lingui.msgTag`Create account`)}
                  size=#large
                  color=#primary
                  style={Style.Object(
                    dict{
                      "width": JsValue.toUnknown(200),
                      "backgroundColor": JsValue.toUnknown("#006AFF"),
                    },
                  )}
                >
                  <Button.Text>{Lingui.trans(Lingui.msg({message: "Create account"}))}</Button.Text>
                </Button>
                <Button.Render
                  onPress=onPressExplore
                  label={translate(Lingui.msgTag`Explore the app`)}
                  size=#large
                  color=#primary
                  variant=#ghost
                  style={Style.Array([
                    Ui.bgTransparent,
                    Style.Object(dict{"width": JsValue.toUnknown(200)}),
                  ])}
                  hoverStyle={Style.Array([Ui.bgTransparent])}
                >
                  {ReactElements.RenderChild.renderer(({hovered}: Button.context) =>
                    <Button.Text
                      style={Style.Array([
                        hovered ? Style.Array([Ui.underline]) : Style.False,
                        Style.Object(dict{"color": JsValue.toUnknown("#006AFF")}),
                      ])}
                    >
                      {Lingui.trans(Lingui.msg({message: "Explore the app"}))}
                    </Button.Text>
                  )}
                </Button.Render>
              </NativeView>
              <NativeView
                style={Style.Array([
                  Ui.alignCenter,
                  Style.Object(dict{"minWidth": JsValue.toUnknown(200)}),
                ])}
              >
                <Ui.Text
                  style={Style.Array([
                    Ui.textMd,
                    Ui.textCenter,
                    Style.Object(
                      dict{
                        "color": JsValue.toUnknown("#405168"),
                        "lineHeight": JsValue.toUnknown(24),
                      },
                    ),
                  ])}
                >
                  {Lingui.trans(Lingui.msg({message: "Already have an account?"}))}
                  {React.string(" ")}
                  <NativePressable
                    onPress=onPressSignIn
                    onPointerEnter={() => setSignInLinkHovered(true)}
                    onPointerLeave={() => setSignInLinkHovered(false)}
                    accessibilityRole=#button
                    accessibilityLabel={translate(Lingui.msgTag`Sign in`)}
                    accessibilityHint=""
                  >
                    <Ui.Text
                      style={Style.Array([
                        Ui.fontMedium,
                        Style.Object(
                          dict{
                            "color": JsValue.toUnknown("#006AFF"),
                            "fontSize": JsValue.toUnknown(Nullable.undefined),
                          },
                        ),
                        signInLinkHovered ? Ui.underline : Style.False,
                      ])}
                    >
                      {Lingui.trans(Lingui.msg({message: "Sign in"}))}
                    </Ui.Text>
                  </NativePressable>
                </Ui.Text>
              </NativeView>
            </NativeView>
          </NativeView>
          <Button.Render
            label={translate(Lingui.msgTag`Close welcome modal`)}
            style={Style.Array([
              Ui.absolute,
              Style.Object(dict{"top": JsValue.toUnknown(8), "right": JsValue.toUnknown(8)}),
              Ui.bgTransparent,
            ])}
            hoverStyle={Style.Array([Ui.bgTransparent])}
            onPress={_ => {
              Analytics.metricEvent(
                analytics :> Analytics.baseContext,
                MetricEvent.welcomeModalDismissed,
                {},
                None,
              )
              fadeOutAndClose()
            }}
            color=#secondary
            size=#small
            variant=#ghost
            shape=#round
          >
            {ReactElements.RenderChild.renderer(({hovered, pressed, focused}: Button.context) =>
              React.jsx(
                SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown("md"),
                  "style": JsValue.toUnknown(
                    dict{
                      "color": JsValue.toUnknown("#354358"),
                      "opacity": JsValue.toUnknown(hovered || pressed || focused ? 1. : 0.7),
                    },
                  ),
                },
              )
            )}
          </Button.Render>
        </ExpoImage.AssetBackground>
      </NativeView>
    </RadixFocus.Scope>
  </NativeView>
}

let \"WelcomeModal" = make
