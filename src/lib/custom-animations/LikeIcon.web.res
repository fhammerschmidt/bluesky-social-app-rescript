let animationConfig: BrowserAnimation.options = {
  duration: 600.0,
  easing: "cubic-bezier(0.4, 0, 0.2, 1)",
  fill: #forwards,
}

let keyframe: array<BrowserAnimation.keyframe> = [
  {transform: "scale(1)"},
  {transform: "scale(0.7)"},
  {transform: "scale(1.2)"},
  {transform: "scale(1)"},
]

let circle1Keyframe: array<BrowserAnimation.keyframe> = [
  {opacity: 0.0, transform: "scale(0)"},
  {opacity: 0.4},
  {transform: "scale(1.5)"},
  {opacity: 0.4},
  {opacity: 0.0, transform: "scale(1.5)"},
]

let circle2Keyframe: array<BrowserAnimation.keyframe> = [
  {opacity: 0.0, transform: "scale(0)"},
  {opacity: 1.0},
  {transform: "scale(0)"},
  {opacity: 1.0},
  {opacity: 0.0, transform: "scale(1.5)"},
]

type props = {isLiked: bool, big?: bool, hasBeenToggled: bool}
@get external rawBig: props => Nullable.t<bool> = "big"

@obj
external rawProps: (~isLiked: bool, ~big: Nullable.t<bool>, ~hasBeenToggled: bool) => props = ""

let \"AnimatedLikeIcon" = React.component((props: props) => {
  let isLiked = props.isLiked
  let big = rawBig(props)
  let hasBeenToggled = props.hasBeenToggled
  let theme = RescriptUi.useTheme()
  let size = JsValue.isTruthy(big) ? 22.0 : 18.0
  let shouldAnimate = !Reanimated.useReducedMotion() && hasBeenToggled
  let prevIsLiked = React.useRef(isLiked)
  let likeIconRef = React.useRef(Nullable.null)
  let circle1Ref = React.useRef(Nullable.null)
  let circle2Ref = React.useRef(Nullable.null)
  React.useEffect2(() => {
    if prevIsLiked.current !== isLiked {
      if shouldAnimate && isLiked {
        BrowserAnimation.animateHost(likeIconRef.current, keyframe, animationConfig)
        BrowserAnimation.animateHost(circle1Ref.current, circle1Keyframe, animationConfig)
        BrowserAnimation.animateHost(circle2Ref.current, circle2Keyframe, animationConfig)
      }
      prevIsLiked.current = isLiked
    }
    None
  }, (shouldAnimate, isLiked))
  // The original React Compiler independently caches the selected heart.
  // Keep the measured child-render identity despite lowered JSX's ref diagnostic.
  let outlineColor = RescriptUi.contrast500(theme.palette)
  let filledColor = RescriptUi.pink(theme.palette)
  let icon = React.useMemo4(() => {
    if isLiked {
      <NativeView.NullableRefChildren ref=likeIconRef>
        {React.jsx(
          SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
          LikeIconStyle.filled(filledColor, size),
        )}
      </NativeView.NullableRefChildren>
    } else {
      React.jsx(
        SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
        LikeIconStyle.outline(outlineColor, size),
      )
    }
  }, (isLiked, size, outlineColor, filledColor))
  <NativeView>
    {icon}
    <NativeView.NullableRefStyle
      ref=circle1Ref style={LikeIconStyle.circle(RescriptUi.pink(theme.palette), size)}
    />
    <NativeView.NullableRefStyle
      ref=circle2Ref style={LikeIconStyle.circle(RescriptUi.backgroundColor(theme.atoms.bg), size)}
    />
  </NativeView>
})

let make = \"AnimatedLikeIcon"
