module Animated = Bindings.Reanimated
module Style = Bindings.NativeStyle

let animatedBlurView = Animated.createAnimatedComponent(Bindings.ExpoBlur.make)
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/state/queries/actor-starter-packs") external starterpackKey: string = "RQKEY_ROOT"
@module("#/state/queries/post-feed") external feedKey: string = "RQKEY_ROOT"
@module("#/state/queries/profile-feedgens") external feedgenKey: string = "RQKEY_ROOT"
@module("#/state/queries/profile-lists") external listKey: string = "RQKEY_ROOT"

let useIsProfileFetching = () =>
  [
    Bindings.ReactQuery.useIsFetching({queryKey: [feedKey]}),
    Bindings.ReactQuery.useIsFetching({queryKey: [feedgenKey]}),
    Bindings.ReactQuery.useIsFetching({queryKey: [listKey]}),
    Bindings.ReactQuery.useIsFetching({queryKey: [starterpackKey]}),
  ]->Array.some(Bindings.JsValue.isTruthy)

// Keep true for at least delay ms before returning to false.
let useStickyToggle = (value, delay) => {
  let (prevValue, setPrevValue) = Bindings.ReactState.useBoolState(value)
  let (isSticking, setIsSticking) = Bindings.ReactState.useBoolState(false)
  React.useEffect2(() =>
    if isSticking {
      let timeout = Bindings.Timer.setTimeout(() => setIsSticking(false), delay)
      Some(() => Bindings.Timer.clearTimeout(timeout))
    } else {
      None
    }
  , (isSticking, delay))
  if value !== prevValue {
    setIsSticking(prevValue)
    setPrevValue(value)
    prevValue ? true : value
  } else {
    isSticking ? true : value
  }
}

let useShouldAnimateSpinner = (isFetching, scrollY) => {
  let (isOverscrolled, setIsOverscrolled) = Bindings.ReactState.useBoolState(false)
  // Fetch completion briefly reports zero scroll. Retain the prior true value.
  let stickyIsOverscrolled = useStickyToggle(isOverscrolled, 10.)
  Animated.useReactionWithPrevious(
    @directive("'worklet'") () => scrollY->Animated.get < -5.,
    @directive("'worklet'") (value, prevValue) =>
      if Null.Value(value) !== prevValue {
        Animated.scheduleOnRNBool(setIsOverscrolled, value)
      },
  )
  let (isAnimating, setIsAnimating) = Bindings.ReactState.useBoolState(isFetching)
  if isFetching && !isAnimating {
    setIsAnimating(true)
  }
  if !isFetching && isAnimating && !stickyIsOverscrolled {
    setIsAnimating(false)
  }
  isAnimating
}

type props = {
  backButton?: React.element,
  children: React.element,
  onPress?: unit => unit,
  bannerRef?: Animated.animatedRef,
  testID?: string,
  label?: string,
}

type innerProps = {
  scrollY: Animated.sharedValue<float>,
  backButton: option<React.element>,
  children: React.element,
  onPress: option<unit => unit>,
  bannerRef: option<Animated.animatedRef>,
  testID: option<string>,
  label: option<string>,
}

let inner = React.component((
  {scrollY, backButton, children, onPress, bannerRef, testID, label}: innerProps,
) => {
  let {top: topInset} = Bindings.NativeSafeArea.useInsets()
  let isFetching = useIsProfileFetching()
  let animateSpinner = useShouldAnimateSpinner(isFetching, scrollY)

  // Derive transforms to avoid updates during ordinary scroll frames.
  let interpolate = Animated.interpolateOptionsValue
  let \"Extrapolation" = Animated.extrapolation
  let scale = Animated.useDerivedValue(@directive("'worklet'") () =>
    interpolate(
      scrollY->Animated.get,
      [-150., 0.],
      [2., 1.],
      Animated.Right({extrapolateRight: \"Extrapolation".clamp}),
    )
  )
  let backButtonTranslateY = Animated.useDerivedValue(@directive("'worklet'") () =>
    interpolate(
      scrollY->Animated.get,
      [-150., 10.],
      [-150., 10.],
      Animated.Right({extrapolateRight: \"Extrapolation".clamp}),
    )
  )
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": Bindings.JsValue.toUnknown([{"scale": scale->Animated.getDerived}])},
  ))
  let animatedBlurViewProps = Animated.useAnimatedProps(@directive("'worklet'") () => {
    Bindings.ExpoBlur.intensity: interpolate(
      scrollY->Animated.get,
      [-300., -65., -15.],
      [50., 40., 0.],
      Animated.Extrapolate(\"Extrapolation".clamp),
    ),
  })
  let animatedSpinnerStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let scrollYValue = scrollY->Animated.get

    // Keep the hidden style stable to avoid dirty Yoga layouts each frame.
    if scrollYValue >= 0. {
      Style.Object(dict{"display": Bindings.JsValue.toUnknown("none")})
    } else {
      Style.Object(
        dict{
          "display": Bindings.JsValue.toUnknown("flex"),
          "opacity": Bindings.JsValue.toUnknown(
            interpolate(
              scrollYValue,
              [-60., -15.],
              [1., 0.],
              Animated.Extrapolate(\"Extrapolation".clamp),
            ),
          ),
          "transform": Bindings.JsValue.toUnknown([
            dict{
              "translateY": Bindings.JsValue.toUnknown(
                interpolate(scrollYValue, [-150., 0.], [-75., 0.], Animated.NoConfig),
              ),
            },
            dict{"rotate": Bindings.JsValue.toUnknown("90deg")},
          ]),
        },
      )
    }
  })
  let animatedBackButtonStyle = Animated.useAnimatedStyle(@directive(
    "'worklet'"
  ) () => Style.Object(
    dict{
      "transform": Bindings.JsValue.toUnknown([
        {"translateY": backButtonTranslateY->Animated.getDerived},
      ]),
    },
  ))
  <>
    <Animated.StyledView
      style={Style.Array([
        RescriptUi.absolute,
        Style.Object(
          dict{
            "left": Bindings.JsValue.toUnknown(0),
            "right": Bindings.JsValue.toUnknown(0),
            "bottom": Bindings.JsValue.toUnknown(0),
          },
        ),
        Style.Object(
          dict{"height": Bindings.JsValue.toUnknown(ProfileHeaderLayout.\"PROFILE_BANNER_HEIGHT")},
        ),
        Style.Object(dict{"transformOrigin": Bindings.JsValue.toUnknown("bottom")}),
        animatedStyle,
      ])}
    >
      <Bindings.NativePressable.Image
        testID
        onPress
        accessibilityRole=#image
        accessibilityLabel=label
        accessibilityHint=""
        style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
      >
        <Animated.RefView
          ref=bannerRef collapsable=false style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
        >
          {children}
        </Animated.RefView>
      </Bindings.NativePressable.Image>
      {React.jsx(
        animatedBlurView,
        {
          pointerEvents: #none,
          style: Style.Array([RescriptUi.absolute, RescriptUi.inset0]),
          tint: #dark,
          animatedProps: animatedBlurViewProps,
        },
      )}
    </Animated.StyledView>
    <Bindings.NativeView
      pointerEvents=#none
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        Style.Object(dict{"top": Bindings.JsValue.toUnknown(topInset -. (isIos ? 15. : 0.))}),
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
      ])}
    >
      <Animated.StyledView style={Style.Array([animatedSpinnerStyle])}>
        <Bindings.NativeControls.Spinner
          key={animateSpinner ? "spin" : "stop"}
          size=#large
          color="white"
          animating=animateSpinner
          hidesWhenStopped=false
        />
      </Animated.StyledView>
    </Bindings.NativeView>
    <Animated.StyledView style={Style.Array([animatedBackButtonStyle])}>
      {backButton->Option.getOr(Bindings.ReactElements.undefined)}
    </Animated.StyledView>
  </>
})

let make = React.component((
  {?backButton, children, ?onPress, ?bannerRef, ?testID, ?label}: props,
) =>
  switch PagerHeaderContext.usePagerHeaderContext() {
  | Null.Value({scrollY}) if isIos =>
    React.jsx(inner, {scrollY, backButton, children, onPress, bannerRef, testID, label})
  | _ =>
    <Bindings.NativePressable.Image
      testID
      onPress
      accessibilityRole=#image
      accessibilityLabel=label
      accessibilityHint=""
      style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
    >
      <Animated.RefView ref=bannerRef style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}>
        {children}
      </Animated.RefView>
      {backButton->Option.getOr(Bindings.ReactElements.undefined)}
    </Bindings.NativePressable.Image>
  }
)

let \"GrowableBanner" = make
