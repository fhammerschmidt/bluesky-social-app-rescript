module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"
@module("#/env") external isDev: bool = "IS_DEV"

type stop = {location: float, opacity: float}

/** The original sampled e^(-4x^2) fade, rescaled to reach zero at its end. */
let fadeStops = Bindings.JsArray.fromLengthWithIndex({length: 11.}, (_, index) => {
  let x = Int.toFloat(index) / 10.
  let edge = Math.exp(-4.)
  {location: x, opacity: (Math.exp(-4. * x * x) - edge) / (1. - edge)}
})

type fadeProps = {style: Style.t}

module StatusBarFade = {
  let \"StatusBarFade" = React.component(({style}: fadeProps) => {
    let theme = RescriptUi.useTheme()
    let {top} = Bindings.NativeSafeArea.useInsets()
    // Keep the original React Compiler's independently cached native arrays.
    let colors = React.useMemo1(
      () =>
        fadeStops->Bindings.JsArray.map(
          stop => RescriptUi.alpha(RescriptUi.backgroundColor(theme.atoms.bg), stop.opacity),
        ),
      [theme.atoms],
    )
    let (start, end_, locations) = React.useMemo0(() => (
      (0.5, 0.),
      (0.5, 1.),
      fadeStops->Bindings.JsArray.map(stop => stop.location),
    ))
    <Bindings.ExpoLinearGradient.TupleBackground
      key={RescriptUi.themeName(theme)}
      pointerEvents=#none
      style={Style.Array([
        RescriptUi.fixed,
        RescriptUi.z10,
        Style.Object(
          dict{
            "top": Bindings.JsValue.toUnknown(0),
            "height": Bindings.JsValue.toUnknown(top * 2.),
          },
        ),
        style,
      ])}
      start
      end=end_
      colors
      locations
    />
  })

  let make = \"StatusBarFade"
}

type props = HomeHeaderUi.layoutProps

let \"HomeHeaderLayoutMobile" = React.component((props: props) => {
  let children = props.children
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {onLayout} = HomeHeaderUi.useShellHeaderLayout()
  let insets = Bindings.NativeSafeArea.useInsets()
  let headerTransform = HomeHeaderUi.useHomeHeaderTransform()
  let {hasSession} = BadgeUi.useSession()
  let haptics = HomeHeaderUi.useHaptics()
  let navigate = Bindings.ReactNavigation.useNavigation()->Bindings.ReactNavigation.navigateFunction
  let {gtMobile} = RescriptUi.useBreakpoints()

  // Tablets stay within the center column rather than intercepting side touches.
  let widthStyle = React.useMemo1(
    () =>
      gtMobile
        ? Style.Array([
            RescriptUi.wFull,
            RescriptUi.selfCenter,
            Style.Object(
              dict{"maxWidth": Bindings.JsValue.toUnknown(HomeHeaderUi.centerColumnWidth)},
            ),
          ])
        : Style.Object(
            dict{"left": Bindings.JsValue.toUnknown(0), "right": Bindings.JsValue.toUnknown(0)},
          ),
    [gtMobile],
  )

  let headerStyle = React.useMemo4(
    () => Style.Array([
      RescriptUi.fixed,
      RescriptUi.z10,
      Style.Object(theme.atoms.bg),
      Style.Object(dict{"top": Bindings.JsValue.toUnknown(0)}),
      widthStyle,
      isNative
        ? Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(insets.top)})
        : Style.False,
      headerTransform,
    ]),
    (theme.atoms.bg, insets, widthStyle, headerTransform),
  )

  <>
    {isNative && !isLiquidGlass
      ? <StatusBarFade style=widthStyle />
      : Bindings.ReactElements.falseNode}
    <Bindings.Reanimated.View style=headerStyle onLayout>
      <LayoutHeaderUi.Outer noBottomBorder=true>
        <LayoutHeaderUi.Slot>
          <LayoutHeaderUi.MenuButton />
        </LayoutHeaderUi.Slot>
        <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.alignCenter])}>
          <HomeHeaderUi.PressableScale
            targetScale=0.9
            onPress={() => {
              if isDev {
                navigate("Debug")->ignore
              } else {
                haptics->HomeHeaderUi.tap->ignore
                HomePagerUi.emitSoftReset()
              }
            }}
          >
            <HomeHeaderUi.Logo width=30. />
          </HomeHeaderUi.PressableScale>
        </Bindings.NativeView>
        <LayoutHeaderUi.Slot>
          {hasSession
            ? <HomeHeaderUi.FeedLink
                testID="viewHeaderHomeFeedPrefsBtn"
                to={Screen({screen: #Feeds})}
                hitSlop={HomeHeaderUi.hitSlop10}
                label={translate(Lingui.msgTag`View your feeds and explore more`)}
                size=#small
                variant=#ghost
                color=#secondary
                shape=#square
                onPress={() => ax->HomeHeaderUi.navClick({"item": #feeds, "surface": #topBar})}
                style={Style.Array([
                  RescriptUi.justifyCenter,
                  Style.Object(
                    dict{
                      "marginRight": Bindings.JsValue.toUnknown(
                        -HomeHeaderUi.buttonVisualAlignmentOffset,
                      ),
                    },
                  ),
                  RescriptUi.bgTransparent,
                ])}
              >
                <InterestTabsUi.ButtonIcon
                  icon={SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded"} size=#lg
                />
              </HomeHeaderUi.FeedLink>
            : Bindings.ReactElements.falseNode}
        </LayoutHeaderUi.Slot>
      </LayoutHeaderUi.Outer>
      {children}
    </Bindings.Reanimated.View>
  </>
})

let make = \"HomeHeaderLayoutMobile"
