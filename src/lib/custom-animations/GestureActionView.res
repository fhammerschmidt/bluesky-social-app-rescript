module Animated = Reanimated
module Style = NativeStyle

type action = {color: string, action: unit => unit, threshold: float, icon: TEMPLATE.icon}
type actions = {leftFirst?: action, leftSecond?: action, rightFirst?: action, rightSecond?: action}
type props = {children: React.element, actions: actions}
type key = [#leftFirst | #leftSecond | #rightFirst | #rightSecond]
type interpolation = {inputRange: array<float>, outputRange: array<string>}
type side = Left | Right

let iconSize = 32.

let createInterpolation = (~first, ~second, ~side) => {
  let firstThreshold = first->Option.map(action => action.threshold)->Option.getOr(0.)
  let secondThreshold = second->Option.map(action => action.threshold)->Option.getOr(0.)
  let firstColor = first->Option.map(action => action.color)
  let secondColor = second->Option.map(action => action.color)
  if (
    JsValue.isTruthy(secondThreshold) !=
      secondColor->Option.map(JsValue.isTruthy)->Option.getOr(false)
  ) {
    JsExn.throw(
      JsPromise.Error(
        JsError.make("You must provide a second color if you provide a second threshold"),
      ),
    )
  }
  if !JsValue.isTruthy(firstThreshold) {
    {inputRange: [0.], outputRange: ["transparent"]}
  } else {
    let (firstThreshold, secondThreshold, offset) = switch side {
    | Left => (-firstThreshold, -secondThreshold, -20.)
    | Right => (firstThreshold, secondThreshold, 20.)
    }
    let firstColor = firstColor->Option.getUnsafe
    let result = if JsValue.isTruthy(secondThreshold) {
      {
        inputRange: [0., firstThreshold, firstThreshold + offset - 20., secondThreshold],
        outputRange: ["transparent", firstColor, firstColor, secondColor->Option.getUnsafe],
      }
    } else {
      {inputRange: [0., firstThreshold], outputRange: ["transparent", firstColor]}
    }
    if side == Left {
      result.inputRange->Array.reverse
      result.outputRange->Array.reverse
    }
    result
  }
}

@react.componentWithProps
let make = ({children, actions}: props) => {
  if (
    (Option.isSome(actions.leftSecond) && Option.isNone(actions.leftFirst)) ||
      (Option.isSome(actions.rightSecond) && Option.isNone(actions.rightFirst))
  ) {
    JsExn.throw(
      JsPromise.Error(JsError.make("You must provide the first action before the second action")),
    )
  }
  let (activeAction, setActiveAction) = ReactState.useNullVariantState((Null.null: Null.t<key>))
  let {threshold: playThresholdHaptic} = Haptics.useHaptics()
  let isReducedMotion = Animated.useReducedMotion()
  let transX = Animated.useSharedValue(0.)
  let containerWidth = Animated.useSharedValue(0.)
  let clamp = Animated.clampValue
  let clampedTransX = Animated.useDerivedValue(@directive("'worklet'") () => {
    let min = Option.isSome(actions.leftFirst) ? -Animated.get(containerWidth) : 0.
    let max = Option.isSome(actions.rightFirst) ? Animated.get(containerWidth) : 0.
    clamp(transX->Animated.get, min, max)
  })
  let iconScale = Animated.useSharedValue(1.)
  let isActive = Animated.useSharedValue(false)
  let hitFirst = Animated.useSharedValue(false)
  let hitSecond = Animated.useSharedValue(false)
  let withSequence = Animated.withSequenceValue
  let withTiming = Animated.withTimingValue
  let runPopAnimation =
    @directive("'worklet'") () => {
      if !isReducedMotion {
        iconScale->Animated.set(
          withSequence(withTiming(1.2, {duration: 175.}), withTiming(1., {duration: 100.})),
        )
      }
    }
  Animated.useAnimatedReaction(
    @directive("'worklet'") () => transX,
    @directive("'worklet'") _ => {
      if transX->Animated.get == 0. {
        Animated.scheduleOnRN1(setActiveAction, Null.null)
      } else if transX->Animated.get < 0. {
        switch actions.leftSecond {
        | Some(second) if transX->Animated.get <= -second.threshold =>
          if activeAction !== Null.Value(#leftSecond) {
            Animated.scheduleOnRN1(setActiveAction, Null.Value(#leftSecond))
          }
        | _ =>
          if activeAction !== Null.Value(#leftFirst) {
            Animated.scheduleOnRN1(setActiveAction, Null.Value(#leftFirst))
          }
        }
      } else if transX->Animated.get > 0. {
        switch actions.rightSecond {
        | Some(second) if transX->Animated.get > second.threshold =>
          if activeAction !== Null.Value(#rightSecond) {
            Animated.scheduleOnRN1(setActiveAction, Null.Value(#rightSecond))
          }
        | _ =>
          if activeAction !== Null.Value(#rightFirst) {
            Animated.scheduleOnRN1(setActiveAction, Null.Value(#rightFirst))
          }
        }
      }
    },
  )
  // Avoid interfering with the vertical scrolling gestures above this detector.
  let effectivelyDisabledOffset = 200.
  let panGesture = GestureHandler.useSwipeActionPan({
    activeOffsetX: [
      Option.isSome(actions.leftFirst) ? -10. : -effectivelyDisabledOffset,
      Option.isSome(actions.rightFirst) ? 10. : effectivelyDisabledOffset,
    ],
    failOffsetY: [-10., 10.],
    onActivate: @directive("'worklet'") () => isActive->Animated.set(true),
    onUpdate: @directive("'worklet'") event => {
      transX->Animated.set(event.translationX)
      if event.translationX < 0. {
        switch actions.leftSecond {
        | Some(second) =>
          if event.translationX <= -second.threshold && !Animated.get(hitSecond) {
            runPopAnimation()
            Animated.scheduleOnRN(playThresholdHaptic)
            hitSecond->Animated.set(true)
          } else if Animated.get(hitSecond) && event.translationX > -second.threshold {
            runPopAnimation()
            hitSecond->Animated.set(false)
          }
        | None => ()
        }
        if !Animated.get(hitSecond) {
          switch actions.leftFirst {
          | Some(first) =>
            if event.translationX <= -first.threshold && !Animated.get(hitFirst) {
              runPopAnimation()
              Animated.scheduleOnRN(playThresholdHaptic)
              hitFirst->Animated.set(true)
            } else if Animated.get(hitFirst) && event.translationX > -first.threshold {
              hitFirst->Animated.set(false)
            }
          | None => ()
          }
        }
      } else if event.translationX > 0. {
        switch actions.rightSecond {
        | Some(second) =>
          if event.translationX >= second.threshold && !Animated.get(hitSecond) {
            runPopAnimation()
            Animated.scheduleOnRN(playThresholdHaptic)
            hitSecond->Animated.set(true)
          } else if Animated.get(hitSecond) && event.translationX < second.threshold {
            runPopAnimation()
            hitSecond->Animated.set(false)
          }
        | None => ()
        }
        if !Animated.get(hitSecond) {
          switch actions.rightFirst {
          | Some(first) =>
            if event.translationX >= first.threshold && !Animated.get(hitFirst) {
              runPopAnimation()
              Animated.scheduleOnRN(playThresholdHaptic)
              hitFirst->Animated.set(true)
            } else if Animated.get(hitFirst) && event.translationX < first.threshold {
              hitFirst->Animated.set(false)
            }
          | None => ()
          }
        }
      }
    },
    onDeactivate: @directive("'worklet'") event => {
      if event.translationX < 0. {
        switch actions.leftSecond {
        | Some(second) if Animated.get(hitSecond) => Animated.scheduleOnRN(second.action)
        | _ =>
          switch actions.leftFirst {
          | Some(first) if Animated.get(hitFirst) => Animated.scheduleOnRN(first.action)
          | _ => ()
          }
        }
      } else if event.translationX > 0. {
        switch actions.rightSecond {
        | Some(second) if Animated.get(hitSecond) => Animated.scheduleOnRN(second.action)
        | _ =>
          switch actions.rightFirst {
          | Some(first) if Animated.get(hitFirst) => Animated.scheduleOnRN(first.action)
          | _ => ()
          }
        }
      }
      transX->Animated.set(withTiming(0., {duration: 200.}))
      hitFirst->Animated.set(false)
      hitSecond->Animated.set(false)
      isActive->Animated.set(false)
    },
  })
  let animatedSliderStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([{"translateX": clampedTransX->Animated.getDerived}]),
    },
  ))
  let leftSideInterpolation = React.useMemo2(
    () => createInterpolation(~first=actions.leftFirst, ~second=actions.leftSecond, ~side=Left),
    (actions.leftFirst, actions.leftSecond),
  )
  let rightSideInterpolation = React.useMemo2(
    () => createInterpolation(~first=actions.rightFirst, ~second=actions.rightSecond, ~side=Right),
    (actions.rightFirst, actions.rightSecond),
  )
  let interpolation = React.useMemo4(() => {
    if Option.isNone(actions.leftFirst) {
      rightSideInterpolation
    } else if Option.isNone(actions.rightFirst) {
      leftSideInterpolation
    } else {
      {
        inputRange: Array.concat(
          leftSideInterpolation.inputRange,
          rightSideInterpolation.inputRange,
        ),
        outputRange: Array.concat(
          leftSideInterpolation.outputRange,
          rightSideInterpolation.outputRange,
        ),
      }
    }
  }, (leftSideInterpolation, rightSideInterpolation, actions.leftFirst, actions.rightFirst))
  let interpolateColor = Animated.interpolateColorValue
  let animatedBackgroundStyle = Animated.useAnimatedStyle(@directive(
    "'worklet'"
  ) () => Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown(
        interpolateColor(
          clampedTransX->Animated.getDerived,
          interpolation.inputRange,
          interpolation.outputRange,
        ),
      ),
    },
  ))
  let interpolate = Animated.interpolateValue
  let animatedIconStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "opacity": JsValue.toUnknown(
        interpolate(Math.abs(clampedTransX->Animated.getDerived), [0., 75.], [0.15, 1.]),
      ),
      "transform": JsValue.toUnknown([{"scale": iconScale->Animated.get}]),
    },
  ))
  let iconAction = switch activeAction {
  | Null.Value(#leftFirst) => actions.leftFirst
  | Value(#leftSecond) => actions.leftSecond
  | Value(#rightFirst) => actions.rightFirst
  | Value(#rightSecond) => actions.rightSecond
  | Null => None
  }
  <GestureHandler.Detector gesture=panGesture>
    <NativeView.Layout
      onLayout={event => containerWidth->Animated.set(event.nativeEvent["layout"].width)}
    >
      <Animated.StyledView
        style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, animatedBackgroundStyle])}
      >
        <NativeView
          style={Style.Object(
            dict{
              "flex": JsValue.toUnknown(1.),
              "marginHorizontal": JsValue.toUnknown(12.),
              "justifyContent": JsValue.toUnknown("center"),
              "alignItems": JsValue.toUnknown(
                switch activeAction {
                | Null.Value(#leftFirst | #leftSecond) => "flex-end"
                | _ => "flex-start"
                },
              ),
            },
          )}
        >
          <Animated.StyledView style={Style.Array([animatedIconStyle])}>
            {switch iconAction {
            | Some(action) =>
              React.jsx(
                action.icon,
                dict{
                  "height": JsValue.toUnknown(iconSize),
                  "width": JsValue.toUnknown(iconSize),
                  "style": JsValue.toUnknown({"color": "white"}),
                },
              )
            | None => React.null
            }}
          </Animated.StyledView>
        </NativeView>
      </Animated.StyledView>
      <Animated.StyledView style=animatedSliderStyle>{children}</Animated.StyledView>
    </NativeView.Layout>
  </GestureHandler.Detector>
}

let \"GestureActionView" = make
