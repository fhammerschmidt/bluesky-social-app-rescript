type handle = {play: option<unit => unit> => unit}
@send external play: handle => unit = "play"

type props = {
  fill?: string,
  width?: float,
  height?: float,
  size?: string,
  gradient?: string,
  style?: NativeStyle.t,
  viewBox?: string,
  testID?: string,
  playOnMount?: bool,
  ref?: ReactRef.t<handle>,
}

module AnimatedPath = {
  let make = Reanimated.createAnimatedComponentDefault(NativeSvg.AnimatedStrokePath.source)
}

module AnimatedCircle = {
  let make = Reanimated.createAnimatedComponentDefault(NativeSvg.AnimatedStrokeCircle.source)
}

let path = "M14.1 27.2l7.1 7.2 16.7-16.8"

@react.componentWithProps
let make = (props: props) => {
  let {?playOnMount, ?ref} = props
  let props = JsObject.omitBabelRest(props, ["playOnMount", "ref"])
  let common = Common.useCommonSVGProps(props, Some("0 0 52 52"))
  let fill = JsObject.get(JsValue.toUnknown(common), "fill")
  let width = JsObject.get(JsValue.toUnknown(common), "width")
  let height = JsObject.get(JsValue.toUnknown(common), "height")
  let viewBox = JsObject.get(JsValue.toUnknown(common), "viewBox")
  let style = JsObject.get(JsValue.toUnknown(common), "style")
  let rest = JsObject.omitBabelRestDict(common, ["fill", "width", "height", "viewBox", "style"])
  let circleAnim = Reanimated.useSharedValue(0.)
  let checkAnim = Reanimated.useSharedValue(0.)

  let circleAnimatedProps = Reanimated.useAnimatedProps(@directive("'worklet'") () => {
    NativeSvg.strokeDashoffset: 166. - circleAnim->Reanimated.get * 166.,
  })
  let checkAnimatedProps = Reanimated.useAnimatedProps(@directive("'worklet'") () => {
    NativeSvg.strokeDashoffset: 48. - 48. * checkAnim->Reanimated.get,
  })

  let play = React.useCallback2((callback: option<unit => unit>) => {
    circleAnim->Reanimated.set(0.)
    checkAnim->Reanimated.set(0.)
    circleAnim->Reanimated.set(
      Reanimated.withTimingEasing(1., {duration: 500., easing: Reanimated.linear}),
    )
    checkAnim->Reanimated.set(
      Reanimated.withDelay(
        500.,
        Reanimated.withTimingEasingCallbackValue(
          1.,
          {duration: 300., easing: Reanimated.linear},
          ~callback?,
        ),
      ),
    )
  }, (circleAnim, checkAnim))

  ReactState.useImperativeHandleEveryRenderRef(ref->Option.getOr(ReactRef.Undefined), () => {
    play: play,
  })

  React.useEffect2(() => {
    if playOnMount->Option.getOr(false) {
      play(None)
    }
    None
  }, (play, playOnMount))

  React.jsxs(
    NativeSvg.svg,
    dict{
      "fill": JsValue.toUnknown("none"),
      ...rest,
      "viewBox": viewBox,
      "width": width,
      "height": height,
      "style": style,
      "children": JsValue.toUnknown([
        <AnimatedCircle
          animatedProps=circleAnimatedProps
          cx="26"
          cy="26"
          r="24"
          fill="none"
          stroke=fill
          strokeWidth=4.
          strokeDasharray=166.
        />,
        <AnimatedPath
          animatedProps=checkAnimatedProps stroke=fill d=path strokeWidth=4. strokeDasharray=48.
        />,
      ]),
    },
  )
}

let \"AnimatedCheck" = make
