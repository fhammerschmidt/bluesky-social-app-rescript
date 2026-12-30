module Style = NativeStyle
module Ui = RescriptUi

// Metro's native asset requires remain literal and resolve on the native graph.
@val external lightSplash: @as("../assets/splash/splash.png") _ => NativeApi.Image.asset = "require"

@val
external darkSplash: @as("../assets/splash/splash-dark.png") _ => NativeApi.Image.asset = "require"

let splashImageUri = NativeApi.Image.resolveAssetSource(lightSplash()).uri
let darkSplashImageUri = NativeApi.Image.resolveAssetSource(darkSplash()).uri

module Logo = {
  type props = {fill?: string, style?: Style.t}

  let logoImpl = ({?fill, ?style}: props, forwardedRef) => {
    let width = 1000.0
    let height = width * (67.0 / 64.0)
    <NativeSvg.StyledRoot
      fill="none"
      ref=forwardedRef
      viewBox="0 0 64 66"
      style={Style.Array([
        Style.Object(dict{"width": JsValue.toUnknown(width), "height": JsValue.toUnknown(height)}),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <NativeSvg.StringPath
        fill={fill->Option.filter(JsValue.isTruthy)->Option.getOr("#fff")}
        d="M13.873 3.77C21.21 9.243 29.103 20.342 32 26.3v15.732c0-.335-.13.043-.41.858-1.512 4.414-7.418 21.642-20.923 7.87-7.111-7.252-3.819-14.503 9.125-16.692-7.405 1.252-15.73-.817-18.014-8.93C1.12 22.804 0 8.431 0 6.488 0-3.237 8.579-.18 13.873 3.77ZM50.127 3.77C42.79 9.243 34.897 20.342 32 26.3v15.732c0-.335.13.043.41.858 1.512 4.414 7.418 21.642 20.923 7.87 7.111-7.252 3.819-14.503-9.125-16.692 7.405 1.252 15.73-.817 18.014-8.93C62.88 22.804 64 8.431 64 6.488 64-3.237 55.422-.18 50.127 3.77Z"
      />
    </NativeSvg.StyledRoot>
  }

  let make = ReactState.forwardRefWithRefs(logoImpl)
}

type props = {isReady: bool, children?: React.element}

@react.componentWithProps
let make =
  @directive("'use no memo'") ({isReady: appReady, ?children}: props) => {
    let insets = NativeSafeArea.useInsets()
    let {gtMobile} = Ui.useBreakpoints()
    let intro = Reanimated.useSharedValue(0.0)
    let outroLogo = Reanimated.useSharedValue(0.0)
    let outroApp = Reanimated.useSharedValue(0.0)
    let outroSplashOpacity = Reanimated.useSharedValue(0.0)
    let (isAnimationComplete, setIsAnimationComplete) = ReactState.useBoolState(false)
    let (isImageLoaded, setIsImageLoaded) = ReactState.useBoolState(false)
    let (isLayoutReady, setIsLayoutReady) = ReactState.useBoolState(false)
    let (reduceMotion, setReduceMotion) = ReactState.useOptionalBoolState(Some(false))
    let isReady = appReady && isImageLoaded && isLayoutReady && reduceMotion != None
    let isDarkMode = NativeApi.useColorScheme() === Nullable.make(#dark)
    let interpolate = Reanimated.interpolateClampedValue

    let logoAnimation = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
      let introScale = interpolate(intro->Reanimated.get, [0.0, 1.0], [0.8, 1.0], #clamp)
      let outroScale = if reduceMotion === Some(true) {
        1.0
      } else {
        interpolate(outroLogo->Reanimated.get, [0.0, 0.08, 1.0], [1.0, 0.8, 500.0], #clamp)
      }
      let introOpacity = interpolate(intro->Reanimated.get, [0.0, 1.0], [0.0, 1.0], #clamp)
      let outroOpacity = interpolate(
        outroSplashOpacity->Reanimated.get,
        [0.0, 0.1, 0.2, 1.0],
        [1.0, 1.0, 0.0, 0.0],
        #clamp,
      )
      Style.Object(
        dict{
          "opacity": JsValue.toUnknown(introOpacity * outroOpacity),
          "transform": JsValue.toUnknown([
            dict{"translateY": -(insets.top / 2.0)},
            dict{"scale": 0.1 * outroScale * introScale},
          ]),
        },
      )
    })
    let bottomLogoAnimation = Reanimated.useAnimatedStyle(@directive(
      "'worklet'"
    ) () => Style.Object(
      dict{
        "opacity": JsValue.toUnknown(
          interpolate(intro->Reanimated.get, [0.0, 1.0], [0.0, 1.0], #clamp),
        ),
      },
    ))
    let splashAnimation = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "opacity": JsValue.toUnknown(
          interpolate(
            outroSplashOpacity->Reanimated.get,
            [0.0, 0.1, 0.2, 1.0],
            [1.0, 1.0, 0.0, 0.0],
            #clamp,
          ),
        ),
      },
    ))
    // Keep the app opaque so iOS blur/glass effects can initialize behind the splash.
    // Tablet layouts deliberately avoid the scale that blurs the sidebar scroll edge.
    let appAnimation = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "transform": JsValue.toUnknown([
          dict{
            "scale": gtMobile
              ? 1.0
              : interpolate(outroApp->Reanimated.get, [0.0, 1.0], [1.1, 1.0], #clamp),
          },
        ]),
      },
    ))

    let onFinish = React.useCallback0(() => setIsAnimationComplete(true))
    let onLayout = React.useCallback0(_ => setIsLayoutReady(true))
    let onLoadEnd = React.useCallback0(() => setIsImageLoaded(true))
    let withTiming = Reanimated.withTimingEasingCallbackValue
    let easing = Reanimated.easingValues
    React.useEffect6(() => {
      if isReady {
        ExpoSplashScreen.hideAsync()
        ->Promise.thenResolve(() => {
          intro->Reanimated.set(
            withTiming(
              1.0,
              {duration: 400.0, easing: easing.out(easing.cubic)},
              ~callback=@directive("'worklet'") () => {
                outroLogo->Reanimated.set(
                  withTiming(
                    1.0,
                    {duration: 1200.0, easing: easing.inward(easing.cubic)},
                    ~callback=@directive("'worklet'") () => Reanimated.scheduleOnRN(onFinish),
                  ),
                )
                outroApp->Reanimated.set(
                  withTiming(1.0, {duration: 1200.0, easing: easing.inOut(easing.cubic)}),
                )
                outroSplashOpacity->Reanimated.set(
                  withTiming(1.0, {duration: 1200.0, easing: easing.inward(easing.cubic)}),
                )
              },
            ),
          )
        })
        ->JsPromise.catchRaw(_ => ())
        ->ignore
      }
      None
    }, (onFinish, intro, outroLogo, outroApp, outroSplashOpacity, isReady))
    React.useEffect0(() => {
      NativeApi.Accessibility.isReduceMotionEnabled()
      ->Promise.thenResolve(value => setReduceMotion(Some(value)))
      ->ignore
      None
    })
    // Special off-spec dark-mode logo background.
    let logoBg = isDarkMode ? "#0F1824" : "#fff"
    let flex = Style.Object(dict{"flex": JsValue.toUnknown(1.0)})
    <NativeView.LayoutWithStyle style=flex onLayout>
      {if isReady {
        <Reanimated.View
          style={Style.Array([Style.Object(dict{"flex": JsValue.toUnknown(1.0)}), appAnimation])}
        >
          {children->Option.getOr(ReactElements.undefined)}
        </Reanimated.View>
      } else {
        ReactElements.falseNode
      }}
      {if !isAnimationComplete {
        <Reanimated.View
          style={Style.Array([
            Ui.absolute,
            Ui.inset0,
            Style.Object(
              dict{"backgroundColor": JsValue.toUnknown(isDarkMode ? "#002861" : "#006AFF")},
            ),
            splashAnimation,
          ])}
        >
          <ExpoImage.Uri
            accessibilityIgnoresInvertColors=true
            onLoadEnd
            source={{uri: isDarkMode ? darkSplashImageUri : splashImageUri}}
            style={Style.Array([Ui.absolute, Ui.inset0])}
          />
          <Reanimated.View
            style={Style.Array([
              bottomLogoAnimation,
              Style.Object(
                dict{
                  "position": JsValue.toUnknown("absolute"),
                  "bottom": JsValue.toUnknown(insets.bottom + 40.0),
                  "left": JsValue.toUnknown(0.0),
                  "right": JsValue.toUnknown(0.0),
                  "alignItems": JsValue.toUnknown("center"),
                  "justifyContent": JsValue.toUnknown("center"),
                  "opacity": JsValue.toUnknown(0.0),
                },
              ),
            ])}
          >
            <SplashUi.Logotype fill="#fff" width=90.0 />
          </Reanimated.View>
        </Reanimated.View>
      } else {
        ReactElements.falseNode
      }}
      {if isReady && !isAnimationComplete {
        <Reanimated.View
          style={Style.Array([
            Ui.absolute,
            Ui.inset0,
            logoAnimation,
            Style.Object(
              dict{
                "flex": JsValue.toUnknown(1.0),
                "justifyContent": JsValue.toUnknown("center"),
                "alignItems": JsValue.toUnknown("center"),
              },
            ),
          ])}
        >
          <Logo fill=logoBg />
        </Reanimated.View>
      } else {
        ReactElements.falseNode
      }}
    </NativeView.LayoutWithStyle>
  }

let \"Splash" = make
