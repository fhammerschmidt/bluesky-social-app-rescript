module Style = NativeStyle

let animationConfig: BrowserAnimation.options = {
  duration: 400.0,
  easing: "cubic-bezier(0.4, 0, 0.2, 1)",
  fill: #forwards,
}

let enteringUpKeyframe: array<BrowserAnimation.keyframe> = [
  {opacity: 0.0, transform: "translateY(18px)"},
  {opacity: 1.0, transform: "translateY(0)"},
]

let enteringDownKeyframe: array<BrowserAnimation.keyframe> = [
  {opacity: 0.0, transform: "translateY(-18px)"},
  {opacity: 1.0, transform: "translateY(0)"},
]

let exitingUpKeyframe: array<BrowserAnimation.keyframe> = [
  {opacity: 1.0, transform: "translateY(0)"},
  {opacity: 0.0, transform: "translateY(-18px)"},
]

let exitingDownKeyframe: array<BrowserAnimation.keyframe> = [
  {opacity: 1.0, transform: "translateY(0)"},
  {opacity: 0.0, transform: "translateY(18px)"},
]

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
  let countView = React.useRef(Nullable.null)
  let prevCountView = React.useRef(Nullable.null)
  let countState = JsArray.babelPair(ReactState.useFloatState(count))
  let prevCount = JsArray.pairFirst(countState)
  let setPrevCount = JsArray.pairSecond(countState)
  let prevIsToggled = React.useRef(isToggled)
  React.useEffect4(() => {
    if isToggled !== prevIsToggled.current {
      let newPrevCount = isToggled ? count - 1.0 : count + 1.0
      if shouldAnimate && shouldRoll {
        BrowserAnimation.animateHost(
          countView.current,
          isToggled ? enteringUpKeyframe : enteringDownKeyframe,
          animationConfig,
        )
        BrowserAnimation.animateHost(
          prevCountView.current,
          isToggled ? exitingUpKeyframe : exitingDownKeyframe,
          animationConfig,
        )
        setPrevCount(newPrevCount)
      }
      prevIsToggled.current = isToggled
    }
    None
  }, (isToggled, count, shouldAnimate, shouldRoll))
  // Match the original separately cached current and previous count renders.
  // Never run the caller's renderer while the count is hidden.
  let current = React.useMemo2(
    () => count < 1.0 ? React.null : renderCount({count: count}),
    (count, renderCount),
  )
  let previous = React.useMemo5(() => {
    if count < 1.0 || !(shouldAnimate && (count > 1.0 || !isToggled)) {
      React.null
    } else {
      <NativeView.RefAriaChildren
        style={Style.Object(
          dict{"position": JsValue.toUnknown("absolute"), "opacity": JsValue.toUnknown(0.0)},
        )}
        ariaDisabled=true
        ref=prevCountView
      >
        {renderCount({count: prevCount})}
      </NativeView.RefAriaChildren>
    }
  }, (count, isToggled, prevCount, renderCount, shouldAnimate))
  if count < 1.0 {
    React.null
  } else {
    <NativeView>
      <NativeView.NullableRefChildren ref=countView>{current}</NativeView.NullableRefChildren>
      {previous}
    </NativeView>
  }
})

let make = \"CountWheel"
