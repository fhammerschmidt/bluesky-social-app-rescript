module Style = NativeStyle

let timing = Reanimated.withTimingEasingValue

let animationConfig: Reanimated.easingTimingConfig = {
  duration: 400.0,
  easing: Reanimated.out(Reanimated.easingValues.cubic),
}

let enteringUp =
  @directive("'worklet'") (): Reanimated.TranslateYLayout.animation => {
    animations: {
      opacity: timing(1.0, animationConfig),
      transform: [{translateY: timing(0.0, animationConfig)}],
    },
    initialValues: {opacity: 0.0, transform: [{translateY: 18.0}]},
  }

let enteringDown =
  @directive("'worklet'") (): Reanimated.TranslateYLayout.animation => {
    animations: {
      opacity: timing(1.0, animationConfig),
      transform: [{translateY: timing(0.0, animationConfig)}],
    },
    initialValues: {opacity: 0.0, transform: [{translateY: -18.0}]},
  }

let exitingUp =
  @directive("'worklet'") (): Reanimated.TranslateYLayout.animation => {
    animations: {
      opacity: timing(0.0, animationConfig),
      transform: [{translateY: timing(-18.0, animationConfig)}],
    },
    initialValues: {opacity: 1.0, transform: [{translateY: 0.0}]},
  }

let exitingDown =
  @directive("'worklet'") (): Reanimated.TranslateYLayout.animation => {
    animations: {
      opacity: timing(0.0, animationConfig),
      transform: [{translateY: timing(18.0, animationConfig)}],
    },
    initialValues: {opacity: 1.0, transform: [{translateY: 0.0}]},
  }

type countProps = {count: float}

type props = {
  count: float,
  isToggled: bool,
  hasBeenToggled: bool,
  renderCount: countProps => React.element,
}

let \"CountWheel" = React.component((props: props) => {
  let count = props.count
  let isToggled = props.isToggled
  let hasBeenToggled = props.hasBeenToggled
  let renderCount = props.renderCount
  let shouldAnimate = !Reanimated.useReducedMotion() && hasBeenToggled
  let shouldRoll = CountAnimation.decideShouldRoll(isToggled, count)
  let keyState = JsArray.babelPair(ReactState.FloatUpdate.useState(0.0))
  let key = JsArray.pairFirst(keyState)
  let setKey = JsArray.pairSecond(keyState)
  let prevCountState = JsArray.babelPair(ReactState.useFloatState(count))
  let prevCount = JsArray.pairFirst(prevCountState)
  let setPrevCount = JsArray.pairSecond(prevCountState)
  let prevIsToggled = React.useRef(isToggled)
  React.useEffect2(() => {
    if isToggled !== prevIsToggled.current {
      let newPrevCount = isToggled ? count - 1.0 : count + 1.0
      setKey(ReactState.FloatUpdate.Modify(previous => previous + 1.0))
      setPrevCount(newPrevCount)
      prevIsToggled.current = isToggled
    }
    None
  }, (isToggled, count))
  let enteringAnimation =
    shouldAnimate && shouldRoll ? Some(isToggled ? enteringUp : enteringDown) : None
  let exitingAnimation =
    shouldAnimate && shouldRoll ? Some(isToggled ? exitingUp : exitingDown) : None
  <Reanimated.LayoutConfig skipEntering=true skipExiting=true>
    {if count > 0.0 {
      <NativeView style={Style.Array([RescriptUi.justifyCenter])}>
        {ReactElements.jsxNumericKey(
          Reanimated.TranslateYEnteringView.make,
          {entering: enteringAnimation, children: renderCount({count: count})},
          key,
        )}
        {if shouldAnimate && (count > 1.0 || !isToggled) {
          ReactElements.jsxNumericKey(
            Reanimated.TranslateYExitView.make,
            {
              entering: exitingAnimation,
              style: Style.Array([
                RescriptUi.absolute,
                Style.Object(
                  dict{"width": JsValue.toUnknown(50.0), "opacity": JsValue.toUnknown(0.0)},
                ),
              ]),
              ariaDisabled: true,
              children: renderCount({count: prevCount}),
            },
            key + 2.0,
          )
        } else {
          React.null
        }}
      </NativeView>
    } else {
      React.null
    }}
  </Reanimated.LayoutConfig>
})

let make = \"CountWheel"
