let keyframe = Reanimated.Keyframe.make(
  dict{
    "0": {transform: [{scale: 1.0}]},
    "10": {transform: [{scale: 0.7}]},
    "40": {transform: [{scale: 1.2}]},
    "100": {transform: [{scale: 1.0}]},
  },
)

let circle1Keyframe = Reanimated.Keyframe.make(
  dict{
    "0": {opacity: 0.0, transform: [{scale: 0.0}]},
    "10": {opacity: 0.4},
    "40": {transform: [{scale: 1.5}]},
    "95": {opacity: 0.4},
    "100": {opacity: 0.0, transform: [{scale: 1.5}]},
  },
)

let circle2Keyframe = Reanimated.Keyframe.make(
  dict{
    "0": {opacity: 0.0, transform: [{scale: 0.0}]},
    "10": {opacity: 1.0},
    "40": {transform: [{scale: 0.0}]},
    "95": {opacity: 1.0},
    "100": {opacity: 0.0, transform: [{scale: 1.5}]},
  },
)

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
  <NativeView>
    <Reanimated.LayoutConfig skipEntering=true>
      {if isLiked {
        <Reanimated.EnteringOnlyChildrenView
          entering={shouldAnimate
            ? Nullable.make(Reanimated.duration(keyframe, 300.0))
            : Nullable.undefined}
        >
          {React.jsx(
            SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
            LikeIconStyle.filled(RescriptUi.pink(theme.palette), size),
          )}
        </Reanimated.EnteringOnlyChildrenView>
      } else {
        React.jsx(
          SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
          LikeIconStyle.outline(RescriptUi.contrast500(theme.palette), size),
        )
      }}
      {if isLiked && shouldAnimate {
        <>
          <Reanimated.EnteringStyleView
            entering={Reanimated.duration(circle1Keyframe, 300.0)}
            style={LikeIconStyle.circle(RescriptUi.pink(theme.palette), size)}
          />
          <Reanimated.EnteringStyleView
            entering={Reanimated.duration(circle2Keyframe, 300.0)}
            style={LikeIconStyle.circle(RescriptUi.backgroundColor(theme.atoms.bg), size)}
          />
        </>
      } else {
        React.null
      }}
    </Reanimated.LayoutConfig>
  </NativeView>
})

let make = \"AnimatedLikeIcon"
