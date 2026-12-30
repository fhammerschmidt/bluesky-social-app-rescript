module Style = NativeStyle
module Ui = RescriptUi

type props = {onPress: unit => unit, label: string, showIndicator: bool}

let inline = Style.Object(dict{"left": JsValue.toUnknown(Platform.web("calc(50vw - 282px)"))})

let inlineOffset = Style.Object(
  dict{
    "left": JsValue.toUnknown(
      Platform.web(`calc(50vw - 282px + ${Float.toString(LayoutConstants.centerColumnOffset)}px)`),
    ),
  },
)

let outOfLine = Style.Object(dict{"left": JsValue.toUnknown(Platform.web("calc(50vw - 382px)"))})

let left = amount => Style.Object(dict{"left": JsValue.toUnknown(amount)})
let bottom = amount => Style.Object(dict{"bottom": JsValue.toUnknown(amount)})

@react.componentWithProps
let make = ({onPress, label, showIndicator}: props) => {
  let {hasSession} = SessionContexts.useSession()
  let {isDesktop, isTablet, isMobile, isTabletOrMobile} = UseWebMediaQueries.useWebMediaQueries()
  let {centerColumnOffset} = Breakpoints.useLayoutBreakpoints()
  let {width} = NativeDimensions.useWindowDimensions()
  let fabTransform = UseMinimalShellTransform.useMinimalShellFabTransform()
  let insets = NativeSafeArea.useInsets()
  let theme = Ui.useTheme()
  let {state: hovered, onIn, onOut} = UseInteractionState.useInteractionState()
  // Keep the original media-query based overlap threshold.
  let isTallViewport = ReactResponsive.useMediaQueryHeight({minHeight: 700.})
  let showBottomBar = hasSession ? isMobile : isTabletOrMobile

  <Reanimated.View
    testID="loadLatestBtn"
    style={Style.Array([
      Ui.fixed,
      Ui.z20,
      left(18.),
      if isDesktop {
        isTallViewport ? outOfLine : inline
      } else {
        Style.False
      },
      if isTablet {
        centerColumnOffset ? inlineOffset : inline
      } else {
        Style.False
      },
      AppEnv.isNative && (isTablet || isDesktop) ? left(width / 2. - 282.) : Style.False,
      bottom(isTablet ? 50. : Numbers.clamp(insets.bottom, 15., 60.) + 15.),
      showBottomBar ? fabTransform : Style.False,
    ])}
  >
    <PressableScale
      style={Style.Array([
        Style.Object(dict{"width": JsValue.toUnknown(42), "height": JsValue.toUnknown(42)}),
        Ui.roundedFull,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.border,
        Style.Object(theme.atoms.border_contrast_low),
        showIndicator
          ? Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)})
          : Style.Object(theme.atoms.bg),
      ])}
      onPress={_ => onPress()}
      hitSlop=Ui.hitSlop20Input
      accessibilityLabel=label
      accessibilityHint=""
      targetScale=0.9
      onPointerEnter=onIn
      onPointerLeave=onOut
    >
      <SubtleHover hover=hovered style={Style.Array([Ui.roundedFull])} />
      {React.jsx(
        SvgIconArrow.\"ArrowTop_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("md"),
          "style": JsValue.toUnknown(
            Style.Array([
              Ui.z10,
              showIndicator
                ? Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_500)})
                : Style.Object(theme.atoms.text_contrast_medium),
            ]),
          ),
        },
      )}
    </PressableScale>
  </Reanimated.View>
}

let \"LoadLatestBtn" = make
