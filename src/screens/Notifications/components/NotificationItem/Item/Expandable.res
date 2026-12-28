module Style = NativeStyle

let timing: Reanimated.easingTimingConfig = {
  duration: 200.0,
  easing: Reanimated.out(Reanimated.cubic),
}

// Measure the natural height before pinning the clip at zero, then keep the
// animation driven by the content's layout as the expanded children change.
module AnimatedHeight = {
  @react.component
  let make = (~expanded: bool, ~onCollapsed: unit => unit, ~children) => {
    let contentRef = React.useRef(Nullable.null)
    let contentHeight = Reanimated.useSharedValue(0.0)
    let (isMeasured, setIsMeasured) = ReactState.useBoolState(false)
    let (isOpen, setIsOpen) = ReactState.useBoolState(false)
    if !expanded && isOpen {
      setIsOpen(false)
    }
    React.useLayoutEffect1(() => {
      let height = switch contentRef.current->Nullable.toOption {
      | Some(content) => NativeView.getBoundingClientRect(content).height
      | None => 0.0
      }
      contentHeight->Reanimated.set(height)
      setIsMeasured(true)
      None
    }, [contentHeight])
    let withTiming = Reanimated.withTimingEasingFinishedValue
    let style = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "height": JsValue.toUnknown(
          withTiming(expanded ? contentHeight->Reanimated.get : 0.0, timing, finished =>
            switch finished {
            | Some(true) =>
              if expanded {
                Reanimated.scheduleOnRNBool(setIsOpen, true)
              } else {
                Reanimated.scheduleOnRN(onCollapsed)
              }
            | _ => ()
            }
          ),
        ),
      },
    ))
    <Reanimated.AriaHiddenView
      ariaHidden={!isOpen}
      style={Style.Array([
        RescriptUi.overflowHidden,
        isMeasured
          ? Style.Array([Style.Object(dict{"height": JsValue.toUnknown(0.0)}), style])
          : Style.False,
      ])}
    >
      <NativeView.RefLayout
        ref=contentRef
        style={isMeasured
          ? Style.Array([RescriptUi.absolute, RescriptUi.top0, RescriptUi.left0, RescriptUi.right0])
          : Style.False}
        onLayout={event => {
          let height = event.nativeEvent["layout"].height
          if height !== contentHeight->Reanimated.get {
            contentHeight->Reanimated.set(height)
          }
        }}
      >
        {children}
      </NativeView.RefLayout>
    </Reanimated.AriaHiddenView>
  }
}

@react.component
let make = (~expanded: bool, ~children) => {
  let reducedMotion = Reanimated.useReducedMotion()
  let (isMounted, setIsMounted) = ReactState.useBoolState(expanded)
  if expanded && !isMounted {
    setIsMounted(true)
  }
  if reducedMotion {
    expanded ? children : React.null
  } else if !isMounted {
    React.null
  } else {
    <AnimatedHeight expanded onCollapsed={() => setIsMounted(false)}>{children}</AnimatedHeight>
  }
}

let \"Expandable" = make
