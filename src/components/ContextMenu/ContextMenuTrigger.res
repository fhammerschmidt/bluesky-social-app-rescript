module Style = NativeStyle
module Ui = RescriptUi
module Animated = Reanimated

type pending = {measurement: ContextMenuContext.measurement, mode: ContextMenuContext.mode}
type captureLog = {message: string}

@module("#/logger") @scope("logger")
external logCaptureError: (JsPromise.reason, captureLog) => unit = "error"

@module("#/logger") @scope("logger")
external logImageError: (string, captureLog) => unit = "error"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: ('a => 'b) => 'a => 'b = "useNonReactiveCallback"

let measureView = (view: Nullable.t<NativeView.node>) =>
  switch view {
  | Nullable.Value(view) =>
    Promise.make((resolve, _) =>
      NativeView.measureInWindow(view, (x, y, width, height) =>
        resolve(Null.make({NativeDimensions.x, y, width, height}))
      )
    )
  | _ => Promise.resolve(Null.null)
  }

let hoverActivationDistance = 10.0

let getHoveredHoverable =
  @directive("'worklet'") (
    evt: GestureHandler.contextPanEvent,
    hoverables: Animated.sharedValue<dict<ContextMenuContext.hoverableTarget>>,
    translation: Animated.sharedValue<float>,
  ) => {
    let x = evt.absoluteX
    let y = evt.absoluteY
    let yOffset = translation->Animated.get
    let result = ref(Null.null)
    for target of hoverables->Animated.get->JsObject.values->Array.asIterable {
      let {id, rect} = target
      if (
        x >= rect.x &&
        x <= rect.x + rect.width &&
        y >= rect.y + yOffset &&
        y <= rect.y + rect.height + yOffset
      ) {
        result := Null.make(id)
        break
      }
    }
    result.contents
  }

module Clone = {
  type props = {
    translation: Animated.sharedValue<float>,
    animation: Animated.sharedValue<float>,
    image: string,
    measurement: ContextMenuContext.measurement,
    returnLocation: Animated.sharedValue<Null.t<ContextMenuContext.point>>,
    onDisplay: unit => unit,
    label: string,
  }

  @react.componentWithProps
  let make = (
    {translation, animation, image, measurement, returnLocation, onDisplay, label}: props,
  ) => {
    let {translate} = Lingui.useLingui()
    let interpolate = Animated.interpolateValue
    let animatedStyles = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let anim = animation->Animated.get
      let ret = returnLocation->Animated.get
      let (returnOffsetX, returnOffsetY) = switch ret {
      | Null.Value(ret) => (
          interpolate(anim, [0.0, 1.0], [ret.x - measurement.x, 0.0]),
          interpolate(anim, [0.0, 1.0], [ret.y - measurement.y, 0.0]),
        )
      | Null.Null => (0.0, 0.0)
      }
      Style.Object(
        dict{
          "transform": JsValue.toUnknown([
            dict{"translateX": returnOffsetX},
            dict{"translateY": translation->Animated.get * anim + returnOffsetY},
          ]),
        },
      )
    })
    let handleError = React.useCallback1((event: ExpoImage.CapturePreview.errorEvent) => {
      logImageError("Context menu image load error", {message: event.error})
      onDisplay()
    }, [onDisplay])
    <Animated.StyledView
      style={Style.Array([
        Ui.absolute,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(measurement.y),
            "left": JsValue.toUnknown(measurement.x),
            "width": JsValue.toUnknown(measurement.width),
            "height": JsValue.toUnknown(measurement.height),
          },
        ),
        Ui.z10,
        Ui.pointerEventsNone,
        animatedStyles,
      ])}
    >
      <ExpoImage.CapturePreview
        onDisplay
        onError=handleError
        source=image
        style={Style.Object(
          dict{
            "width": JsValue.toUnknown(measurement.width),
            "height": JsValue.toUnknown(measurement.height),
          },
        )}
        accessibilityLabel=label
        accessibilityHint={translate(Lingui.msgTag`The subject of the context menu`)}
        accessibilityIgnoresInvertColors=false
        cachePolicy=#none
      />
    </Animated.StyledView>
  }
}

@react.componentWithProps
let make = (
  {children, label, contentLabel, ?style, ?onTap, ?swipeGesture}: ContextMenuTypes.triggerProps,
) => {
  let context = ContextMenuContext.useContextMenuContext()
  let haptics = Haptics.useHaptics()
  let viewRef = React.useRef((Nullable.null: Nullable.t<NativeView.node>))
  let isFocused = ReactNavigation.useIsFocused()
  let (image, setImage) = ReactState.useDataDispatchState((Null.null: Null.t<string>))
  let setImage = ReactState.dispatchValue(setImage)
  let (pendingMeasurement, setPendingMeasurement) = ReactState.useDataDispatchState(
    (Null.null: Null.t<pending>),
  )
  let setPendingMeasurement = ReactState.dispatchValue(setPendingMeasurement)

  let openMenu = useNonReactiveCallback(async mode => {
    haptics.longPress()
    let (measurement, capture) = await Promise.all2((
      measureView(viewRef.current),
      ViewShot.captureDataUri(viewRef, {result: #"data-uri"})->JsPromise.catchMap(reason => {
        let logged = switch reason {
        | JsPromise.Error(_) => reason
        | _ => JsPromise.String(JsPromise.stringify(reason))
        }
        logCaptureError(logged, {message: "Failed to capture image of context menu trigger"})
        "<failed capture>"
      }),
    ))
    NativeApi.Keyboard.dismiss()
    setImage(Null.make(capture))
    switch measurement {
    | Null.Value(measurement) => setPendingMeasurement(Null.make({measurement, mode}))
    | Null.Null => ()
    }
  })

  React.useEffect1(() =>
    if context.isOpen && context.measurement !== Null.null {
      let hide = NativeKeyboardController.addDidHideListener(() => {
        measureView(viewRef.current)
        ->JsPromise.thenDo(
          newMeasurement =>
            switch (newMeasurement, context.measurement) {
            | (Null.Value(newMeasurement), Null.Value(measurement))
              if newMeasurement.x !== measurement.x || newMeasurement.y !== measurement.y =>
              context.returnLocationSV->Animated.set(
                Null.make({ContextMenuContext.x: newMeasurement.x, y: newMeasurement.y}),
              )
            | _ => ()
            },
        )
        ->JsPromise.catchRaw(_ => ())
        ->ignore
      })
      Some(() => NativeKeyboardController.removeHideListener(hide))
    } else {
      None
    }
  , [context])

  let tap = GestureHandler.useContextTap({
    numberOfTaps: 1.0,
    cancelsTouchesInView: false,
    runOnJS: true,
    onDeactivate: onTap->Option.map(onTap => () => onTap()->ignore),
  })
  let doubleTap = GestureHandler.useContextTap({
    numberOfTaps: 2.0,
    hitSlop: Ui.hitSlop10,
    runOnJS: true,
    onDeactivate: Some(() => openMenu(#"auxiliary-only")->ignore),
  })

  let {hoverablesSV, setHoveredMenuItem, onTouchUpMenuItem, translationSV, animationSV} = context
  let hoveredItemSV = Animated.useSharedValue((Null.null: Null.t<string>))
  let activationPointSV = Animated.useSharedValue((Null.null: Null.t<ContextMenuContext.point>))

  Animated.useNullableReaction(
    @directive("'worklet'") () => hoveredItemSV->Animated.get,
    @directive("'worklet'") (hovered, prev) => {
      if hovered !== prev {
        Animated.scheduleOnRN1(setHoveredMenuItem, hovered)
      }
    },
  )

  let pressAndHold = GestureHandler.useContextPan({
    activateAfterLongPress: 500.0,
    cancelsTouchesInView: false,
    averageTouches: true,
    onActivate: @directive("'worklet'") evt => {
      hoveredItemSV->Animated.set(Null.null)
      activationPointSV->Animated.set(
        Null.make({ContextMenuContext.x: evt.absoluteX, y: evt.absoluteY}),
      )
      Animated.scheduleOnRNReturning1(openMenu, #full)
    },
    onUpdate: @directive("'worklet'") evt => {
      // The menu can open underneath the finger; ignore small initial movements.
      let shouldHover = switch activationPointSV->Animated.get {
      | Null.Value(point) =>
        if Math.hypot(evt.absoluteX - point.x, evt.absoluteY - point.y) < hoverActivationDistance {
          false
        } else {
          activationPointSV->Animated.set(Null.null)
          true
        }
      | Null.Null => true
      }
      if shouldHover {
        hoveredItemSV->Animated.set(getHoveredHoverable(evt, hoverablesSV, translationSV))
      }
    },
    // Do not recalculate on release: the menu may have slid under an unmoved finger.
    onDeactivate: @directive("'worklet'") () =>
      switch hoveredItemSV->Animated.get {
      | Null.Value(item) if item !== "" => Animated.scheduleOnRN1(onTouchUpMenuItem, item)
      | _ => ()
      },
  })
  // Double tap must precede tap. Swipe races against this exclusive group.
  let tapAndHold = GestureHandler.useExclusiveTapsPan(doubleTap, tap, pressAndHold)
  let group = GestureHandler.asComposableGroup(tapAndHold)
  let gestures = GestureHandler.useCompetingGroup(
    switch swipeGesture {
    | Some(swipe) => [GestureHandler.asComposablePan(swipe), group]
    | None => [group]
    },
  )
  let measurement = switch context.measurement {
  | Null.Value(_) => context.measurement
  | Null.Null =>
    switch pendingMeasurement {
    | Null.Value(pending) => Null.make(pending.measurement)
    | Null.Null => Null.null
    }
  }

  <>
    <GestureHandler.ComposedDetector gesture=gestures>
      <NativeView.NullableRefStyle
        ref=viewRef
        style={Style.Array([
          Style.Object(
            dict{
              "opacity": JsValue.toUnknown(
                if context.isOpen {
                  0.0
                } else {
                  1.0
                },
              ),
            },
          ),
          MenuTypes.styleOrUndefined(style),
        ])}
      >
        {children(
          ContextMenuTypes.Native({
            control: {isOpen: context.isOpen, open_: mode => openMenu(mode)->ignore},
            state: {pressed: false, hovered: false, focused: false},
            props: {
              ref: Absent,
              onPress: Absent,
              onFocus: Absent,
              onBlur: Absent,
              onPressIn: Absent,
              onPressOut: Absent,
              accessibilityHint: Absent,
              accessibilityLabel: label,
              accessibilityRole: Absent,
            },
          }),
        )}
      </NativeView.NullableRefStyle>
    </GestureHandler.ComposedDetector>
    {switch (isFocused, image, measurement) {
    | (true, Null.Value(image), Null.Value(measurement)) if image !== "" =>
      <ContextMenuPortal>
        <Clone
          label=contentLabel
          translation=translationSV
          animation=animationSV
          image
          measurement
          returnLocation=context.returnLocationSV
          onDisplay={() =>
            switch pendingMeasurement {
            | Null.Value(pending) =>
              context.open_(pending.measurement, pending.mode)
              setPendingMeasurement(Null.null)
            | Null.Null => ()
            }}
        />
      </ContextMenuPortal>
    | _ => React.null
    }}
  </>
}

let \"Trigger" = make
