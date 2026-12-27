module Style = NativeStyle

type handle = {@as("open") open_: unit => unit, close: unit => unit}

type props = {
  title: string,
  subtitle?: string,
  visibleDuration?: float,
  ref?: ReactRef.t<handle>,
}

let \"ProgressGuideToast" = ReactState.forwardRefWithRefs((
  {title, ?subtitle, ?visibleDuration}: props,
  ref,
) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let insets = NativeSafeArea.useInsets()
  let (isOpen, setIsOpen) = ReactState.useBoolState(false)
  let translateY = Reanimated.useSharedValue(0.)
  let opacity = Reanimated.useSharedValue(0.)
  let animatedCheckRef = React.useRef((Nullable.null: Nullable.t<ProgressGuideCheck.handle>))
  let timeoutRef = React.useRef((None: option<Timer.timeoutId>))
  let winDim = NativeDimensions.useWindowDimensions()
  let close = React.useCallback2(() => {
    switch timeoutRef.current {
    | Some(timer) if JsValue.isTruthy(timer) =>
      Timer.clearTimeout(timer)
      timeoutRef.current = None
    | _ => ()
    }
    let setIsntOpen = () => setIsOpen(false)
    opacity->Reanimated.set(
      Reanimated.withTimingEasingCallback(
        0.,
        {
          duration: 400.,
          easing: Reanimated.out(Reanimated.cubic),
        },
        @directive("'worklet'") () => Reanimated.scheduleOnRN(setIsntOpen),
      ),
    )
  }, (setIsOpen, opacity))
  let open_ = React.useCallback6(() => {
    setIsOpen(true)
    let playCheckmark = () => {
      switch Nullable.toOption(animatedCheckRef.current) {
      | Some(check) => ProgressGuideCheck.play(check)
      | None => ()
      }
    }
    opacity->Reanimated.set(0.)
    opacity->Reanimated.set(
      Reanimated.withTimingEasingCallback(
        1.,
        {
          duration: 100.,
          easing: Reanimated.out(Reanimated.cubic),
        },
        @directive("'worklet'") () => Reanimated.scheduleOnRN(playCheckmark),
      ),
    )
    translateY->Reanimated.set(0.)
    translateY->Reanimated.set(
      Reanimated.withTimingEasing(
        insets.top + 10.,
        {
          duration: 500.,
          easing: Reanimated.out(Reanimated.cubic),
        },
      ),
    )
    let duration = switch visibleDuration {
    | Some(duration) if JsValue.isTruthy(duration) => duration
    | _ => 5000.
    }
    timeoutRef.current = Some(Timer.setTimeout(close, duration))
  }, (setIsOpen, translateY, opacity, insets, close, visibleDuration))
  ReactState.useImperativeHandleRef(Some(ref), () => {open_, close}, [open_, close])
  let containerStyle = React.useMemo1(() => {
    let edge = winDim.width > 400. ? (winDim.width - 380.) / 2. : 10.
    Style.Object(
      dict{
        "position": JsValue.toUnknown(AppEnv.isWeb ? "fixed" : "absolute"),
        "top": JsValue.toUnknown(0),
        "left": JsValue.toUnknown(edge),
        "right": JsValue.toUnknown(edge),
      },
    )
  }, [winDim.width])
  let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([{"translateY": translateY->Reanimated.get}]),
      "opacity": JsValue.toUnknown(opacity->Reanimated.get),
    },
  ))
  if isOpen {
    <OnboardingRootUi.Portal>
      <Reanimated.StyledView style={Style.Array([containerStyle, animatedStyle])}>
        <NativePressable.LabeledAction
          style={Style.Array([
            Style.Object(theme.atoms.bg),
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapMd,
            RescriptUi.border,
            Style.Object(RescriptUi.borderContrastHigh(theme.atoms)),
            RescriptUi.roundedMd,
            RescriptUi.pxLg,
            RescriptUi.pyMd,
            RescriptUi.shadowSm,
            Style.Object(
              dict{
                "shadowRadius": JsValue.toUnknown(8),
                "shadowOpacity": JsValue.toUnknown(0.1),
                "shadowOffset": JsValue.toUnknown({"width": 0, "height": 2}),
                "elevation": JsValue.toUnknown(8),
              },
            ),
          ])}
          onPress=close
          accessibilityLabel={translate(Lingui.msgTag`Tap to dismiss`)}
          accessibilityHint=""
        >
          <ProgressGuideCheck
            fill={theme.palette.primary_500} ref={ReactRef.Object(animatedCheckRef)}
          />
          <NativeView>
            <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
              {React.string(title)}
            </RescriptUi.Text>
            {switch subtitle {
            | Some(text) if JsValue.isTruthy(text) =>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string(text)}
              </RescriptUi.Text>
            | _ => React.null
            }}
          </NativeView>
        </NativePressable.LabeledAction>
      </Reanimated.StyledView>
    </OnboardingRootUi.Portal>
  } else {
    React.null
  }
})

let make = \"ProgressGuideToast"
