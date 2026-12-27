module Style = NativeStyle
type props = SplashUi.props

let phoneArt = ExpoImage.requireAsset("../../../../assets/illustrations/illustration-mobile.webp")

let darkPhoneArt = ExpoImage.requireAsset(
  "../../../../assets/illustrations/illustration-mobile-dark.webp",
)

let safeArt = ExpoImage.requireAsset(
  "../../../../assets/illustrations/illustration-mobile-safe.webp",
)

let darkSafeArt = ExpoImage.requireAsset(
  "../../../../assets/illustrations/illustration-mobile-dark-safe.webp",
)

// Only narrow phones can crop the extended art without revealing the cut
// edges. Wider screens use the unextended safe art.
let maxPhoneArtAspectRatio = 0.57
let safeArtPosition = ExpoImage.Offset({top: "25%", left: "50%"})

@react.componentWithProps
let make = ({onPressSignin, onPressCreateAccount}: props) => {
  let theme = RescriptUi.useTheme()
  let {gtPhone} = RescriptUi.useBreakpoints()
  let {translate: l} = Lingui.useLingui()
  let isDarkMode = RescriptUi.themeName(theme) != "light"
  let haptics = HomeHeaderUi.useHaptics()
  // The actual safe-area frame prevents a flash of the wrong art on mount.
  let frame = NativeSafeArea.useFrame()
  let (size, setSize) = ReactState.useOptionalDataState((None: option<NativeEvents.size>))
  let (width, height) = switch size {
  | Some({width, height}) => (width, height)
  | None => (frame.width, frame.height)
  }
  let isPhoneShaped = width / height <= maxPhoneArtAspectRatio
  let (logoFill, logoShadow) = React.useMemo2(() => {
    let fill = isDarkMode ? "white" : theme.palette.primary_500
    let shadow = if isDarkMode {
      Style.Array([
        Style.Object(
          dict{
            "shadowColor": JsValue.toUnknown(fill),
            "shadowRadius": JsValue.toUnknown(8.),
            "shadowOpacity": JsValue.toUnknown(0.5),
            "shadowOffset": JsValue.toUnknown({"width": 0., "height": 0.}),
          },
        ),
      ])
    } else {
      Style.Array([])
    }
    (fill, shadow)
  }, (theme, isDarkMode))
  // Match the static builder cache in the original production React Compiler.
  let (entering, exiting, animatedStyle) = React.useMemo0(() => (
    Reanimated.duration(Reanimated.fadeIn, 90.),
    Reanimated.duration(Reanimated.fadeOut, 90.),
    Style.Array([RescriptUi.flex1]),
  ))

  <>
    <NativeView
      style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
      onLayout={event => {
        let layout = event.nativeEvent["layout"]
        if layout.width > 0. && layout.height > 0. {
          setSize(Some({width: layout.width, height: layout.height}))
        }
      }}
    >
      <ExpoImage.Artwork
        accessibilityIgnoresInvertColors=true
        source={switch (isPhoneShaped, isDarkMode) {
        | (true, false) => phoneArt
        | (true, true) => darkPhoneArt
        | (false, false) => safeArt
        | (false, true) => darkSafeArt
        }}
        contentPosition={isPhoneShaped ? ExpoImage.Center : safeArtPosition}
        style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
      />
    </NativeView>
    <Reanimated.TransitionView entering exiting style=animatedStyle>
      <NativeView
        style={Style.Array([
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          Style.Object(dict{"gap": JsValue.toUnknown(6.), "paddingTop": JsValue.toUnknown(46.)}),
        ])}
      >
        <SplashUi.Logo width=76. fill=logoFill style=logoShadow />
        <SplashUi.Logotype width=91. fill=logoFill style=logoShadow />
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.flex1])} />
      <NativeView
        testID="signinOrCreateAccount"
        style={Style.Array([
          RescriptUi.px5xl,
          RescriptUi.gapMd,
          isPhoneShaped ? RescriptUi.pbSm : RescriptUi.pbXl,
          gtPhone
            ? Style.Array([
                RescriptUi.wFull,
                RescriptUi.selfCenter,
                Style.Object(dict{"maxWidth": JsValue.toUnknown(600.)}),
              ])
            : Style.False,
        ])}
      >
        <SplashUi.Button
          testID="createAccountButton"
          onPress={() => {
            onPressCreateAccount()
            HomeHeaderUi.tap(haptics)->ignore
          }}
          label={l(Lingui.msgTag`Create new account`)}
          accessibilityHint={l(Lingui.msgTag`Opens flow to create a new Bluesky account`)}
          size=#large
          color={isDarkMode ? #secondary_inverted : #secondary}
          style={Style.Array([
            Style.Object(
              dict{
                "shadowColor": JsValue.toUnknown(RescriptUi.black(theme.palette)),
                "shadowRadius": JsValue.toUnknown(8.),
                "shadowOpacity": JsValue.toUnknown(0.1),
                "shadowOffset": JsValue.toUnknown({"width": 0., "height": 5.}),
                "elevation": JsValue.toUnknown(16.),
              },
            ),
          ])}
        >
          <LoginFormUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Create account`)}
          </LoginFormUi.ButtonText>
        </SplashUi.Button>
        <SplashUi.Button
          testID="signInButton"
          onPress={() => {
            onPressSignin()
            HomeHeaderUi.tap(haptics)->ignore
          }}
          label={l(Lingui.msgTag`Sign in`)}
          accessibilityHint={l(
            Lingui.msgTag`Opens flow to sign in to your existing Bluesky account`,
          )}
          size=#large
          style={isPhoneShaped
            ? Style.False
            : Style.Array([
                RescriptUi.overflowHidden,
                Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)")}),
              ])}
          hoverStyle={Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})}
        >
          {!isPhoneShaped
            ? <ExpoBlur.Static
                intensity=20.
                tint=#dark
                style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
              />
            : React.null}
          <LoginFormUi.ButtonText style={Style.Object(dict{"color": JsValue.toUnknown("white")})}>
            {Lingui.trans(Lingui.msgTag`Sign in`)}
          </LoginFormUi.ButtonText>
        </SplashUi.Button>
      </NativeView>
    </Reanimated.TransitionView>
  </>
}

let \"NativeSplashScreen" = make
