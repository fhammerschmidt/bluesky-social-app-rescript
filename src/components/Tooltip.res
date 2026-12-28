module Ui = RescriptUi
module Style = NativeStyle
module Types = TooltipTypes

let portalGroup = PortalUi.createGroup()

let providerContext: React.Context.t<
  Null.t<React.ref<Null.t<NativeView.node>>>,
> = React.createContext(Null.null)

module PortalProvider = {
  let make = portalGroup.provider
}

module PortalOutlet = {
  let make = portalGroup.outlet
}

module ProviderContext = {
  let make = React.Context.provider(providerContext)
}

module GlobalGestureEventsProvider = {
  type props = {style: Style.t, children: React.element}

  @module("#/state/global-gesture-events")
  external make: React.component<props> = "GlobalGestureEventsProvider"
}

module SheetCompatProviderView = {
  @react.componentWithProps
  let make = ({children}: Types.children) => {
    let containerRef = React.useRef(Null.null)
    <GlobalGestureEventsProvider style={Style.Array([Ui.flex1])}>
      <PortalProvider>
        <NativeView.MeasuredRef ref=containerRef collapsable=false style={Style.Array([Ui.flex1])}>
          <ProviderContext value={Null.make(containerRef)}>{children}</ProviderContext>
        </NativeView.MeasuredRef>
        <PortalOutlet />
      </PortalProvider>
    </GlobalGestureEventsProvider>
  }
}

ReactState.setComponentDisplayName(SheetCompatProviderView.make, "TooltipSheetCompatProvider")

let arrowVisualOffset = TooltipStyle.arrowSize / 1.25

type phase = Hidden | Showing | Closing

type tooltipContext = {
  position: Types.position,
  color: Types.color,
  maxWidth: float,
  modal: bool,
  phase: phase,
  onClosed: unit => unit,
  onVisibleChange: bool => unit,
}

type measurements = {x: float, y: float, width: float, height: float}

type targetContext = {
  targetMeasurements: option<measurements>,
  setTargetMeasurements: option<measurements> => unit,
  shouldMeasure: bool,
}

let tooltipContext = React.createContext({
  position: #bottom,
  color: #default,
  maxWidth: TooltipStyle.bubbleMaxWidth,
  modal: true,
  phase: Hidden,
  onClosed: () => (),
  onVisibleChange: _ => (),
})

ReactState.setContextDisplayName(tooltipContext, "TooltipContext")

let targetContext = React.createContext({
  targetMeasurements: None,
  setTargetMeasurements: _ => (),
  shouldMeasure: false,
})

ReactState.setContextDisplayName(targetContext, "TargetContext")

module TooltipContextProvider = {
  let make = React.Context.provider(tooltipContext)
}

module TargetContextProvider = {
  let make = React.Context.provider(targetContext)
}

module OuterView = {
  @react.componentWithProps
  let make = (
    {
      children,
      ?position,
      ?color,
      ?maxWidth,
      ?modal,
      visible: requestVisible,
      onVisibleChange,
    }: Types.outer,
  ) => {
    let position = position->Option.getOr(#bottom)
    let color = color->Option.getOr(#default)
    let maxWidth = maxWidth->Option.getOr(TooltipStyle.bubbleMaxWidth)
    let modal = modal->Option.getOr(true)
    // Visibility waits for a successful target measure; closing retains the
    // measured bubble until its reverse entry animation has completed.
    let (phase, phaseDispatch) = ReactState.useDataDispatchState(Hidden)
    let setPhase = ReactState.dispatchValue(phaseDispatch)
    let requestedVisible = React.useRef(requestVisible)
    React.useLayoutEffect1(() => {
      requestedVisible.current = requestVisible
      None
    }, [requestVisible])
    let (targetMeasurements, setTargetMeasurements) = ReactState.useOptionalDataState(None)
    switch (requestVisible, phase, targetMeasurements) {
    | (true, Hidden, Some(_)) | (true, Closing, _) => setPhase(Showing)
    | (false, Showing, _) => setPhase(Closing)
    | _ => ()
    }
    let onClosed = React.useCallback0(() => {
      if !requestedVisible.current {
        setPhase(Hidden)
        setTargetMeasurements(None)
      }
    })
    let context = React.useMemo7(
      () => {position, color, maxWidth, modal, phase, onClosed, onVisibleChange},
      (position, color, maxWidth, modal, phase, onClosed, onVisibleChange),
    )
    let target = React.useMemo3(
      () => {targetMeasurements, setTargetMeasurements, shouldMeasure: requestVisible},
      (requestVisible, targetMeasurements, setTargetMeasurements),
    )
    <TooltipContextProvider value=context>
      <TargetContextProvider value=target>{children}</TargetContextProvider>
    </TooltipContextProvider>
  }
}

// The existing keyboard hook returns a one-element array. The original
// effect observes the whole snapshot, rather than only its boolean value.
@module("#/lib/hooks/useIsKeyboardVisible")
external useKeyboardSnapshot: unit => array<bool> = "useIsKeyboardVisible"

module TargetView = {
  @react.componentWithProps
  let make = ({children}: Types.children) => {
    let {shouldMeasure, setTargetMeasurements} = React.useContext(targetContext)
    let (hasLaidOut, setHasLaidOut) = ReactState.useBoolState(false)
    let targetRef = React.useRef(Null.null)
    let containerRef = React.useContext(providerContext)
    let keyboardSnapshot = useKeyboardSnapshot()
    let {width, height} = NativeSafeArea.useFrame()
    React.useEffect7(() => {
      if shouldMeasure && hasLaidOut {
        let recordMeasurement = (x, y, width, height) =>
          switch (x, y) {
          | (Some(x), Some(y)) if JsValue.isTruthy(width) && JsValue.isTruthy(height) =>
            setTargetMeasurements(Some({x, y, width, height}))
          | _ => ()
          }
        switch targetRef.current {
        | Null.Value(node) =>
          let container =
            containerRef->Null.toOption->Option.flatMap(ref => ref.current->Null.toOption)
          switch container {
          | Some(container) => NativeView.measureLayoutOptional(node, container, recordMeasurement)
          | None =>
            NativeView.measureOptionalPage(node, (_x, _y, width, height, x, y) =>
              recordMeasurement(x, y, width, height)
            )
          }
        | Null => ()
        }
      }
      None
    }, (
      shouldMeasure,
      setTargetMeasurements,
      hasLaidOut,
      containerRef,
      keyboardSnapshot,
      width,
      height,
    ))
    <NativeView.MeasuredRef collapsable=false ref=targetRef onLayout={_ => setHasLaidOut(true)}>
      {children}
    </NativeView.MeasuredRef>
  }
}

type coords = {
  computedPosition?: Types.position,
  top: float,
  bottom: float,
  left: float,
  right: float,
  tipTop: float,
  tipLeft: float,
}

let coordinates = (
  position,
  target: measurements,
  bubble: option<NativeEvents.size>,
  insets: NativeSafeArea.insets,
  dimensions: NativeSafeArea.frame,
): coords =>
  switch bubble {
  | None => {top: 0.0, bottom: 0.0, left: 0.0, right: 0.0, tipTop: 0.0, tipLeft: 0.0}
  | Some({width: cw, height: ch}) =>
    let minLeft = TooltipStyle.minEdgeSpace
    let maxLeft = dimensions.width - minLeft
    let initialTop = target.y + target.height
    let left = Math.max(minLeft, target.x + target.width / 2.0 - cw / 2.0)
    let left = left + cw > maxLeft ? left - (left + cw - maxLeft) : left
    let tipTranslate = TooltipStyle.arrowHalfSize * -1.0
    let tipLeft = target.x - left + target.width / 2.0 - TooltipStyle.arrowHalfSize
    let topPosition = initialTop - ch - target.height
    let computedPosition = switch position {
    | #top => topPosition < insets.top ? #bottom : #top
    | #bottom => initialTop + ch > dimensions.height - insets.bottom ? #top : #bottom
    }
    let (top, tipTop, delta) = switch computedPosition {
    | #top => (topPosition, tipTranslate + ch, -arrowVisualOffset)
    | #bottom => (initialTop, tipTranslate, arrowVisualOffset)
    }
    {
      computedPosition,
      top: top + delta,
      bottom: top + ch + delta,
      left,
      right: left + cw,
      tipTop,
      tipLeft,
    }
  }

type gesture = {x: float, y: float}

@module("#/components/hooks/useOnGesture")
external useOnGesture: (gesture => unit) => unit = "useOnGesture"

let opposite = (position: Types.position) =>
  switch position {
  | #top => "center bottom"
  | #bottom => "center top"
  }

module Bubble = {
  type props = {
    children: React.element,
    label: string,
    position: Types.position,
    color: Types.color,
    maxWidth: float,
    modal: bool,
    closing: bool,
    onClosed: unit => unit,
    requestClose: unit => unit,
    targetMeasurements: measurements,
  }

  @react.componentWithProps
  let make = (
    {
      children,
      label,
      position,
      color,
      maxWidth,
      modal,
      closing,
      onClosed,
      requestClose,
      targetMeasurements,
    }: props,
  ) => {
    let theme = Ui.useTheme()
    let colors = TooltipStyle.getTooltipStyle(theme, color)
    let insets = NativeSafeArea.useInsets()
    let exitScale = Reanimated.useSharedValue(1.0)
    let exitStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{"transform": JsValue.toUnknown([{"scale": Reanimated.get(exitScale)}])},
    ))
    React.useEffect3(() => {
      let cancelled = ref(false)
      let finishClosing = () => {
        if !cancelled.contents {
          onClosed()
        }
      }
      if closing {
        Reanimated.set(
          exitScale,
          Reanimated.withTimingEasingFinishedValue(
            0.0,
            {duration: 300.0, easing: Reanimated.inward(Reanimated.exp)},
            @directive("'worklet'") done => {
              if done === Some(true) {
                Reanimated.scheduleOnRN(finishClosing)
              }
            },
          ),
        )
      } else {
        Reanimated.set(exitScale, 1.0)
      }
      Some(
        () => {
          cancelled := true
          Reanimated.cancelAnimation(exitScale)
        },
      )
    }, (closing, exitScale, onClosed))
    let dimensions = NativeSafeArea.useFrame()
    let (bubbleMeasurements, setBubbleMeasurements) = ReactState.useOptionalDispatchState()
    let coords = React.useMemo5(
      () => coordinates(position, targetMeasurements, bubbleMeasurements, insets, dimensions),
      (position, targetMeasurements, bubbleMeasurements, insets, dimensions),
    )
    let requestCloseWrapped = React.useCallback2(() => {
      if !closing {
        requestClose()
      }
    }, (closing, requestClose))
    useOnGesture(React.useCallback2(({x, y}) => {
        let inside = x > coords.left && x < coords.right && y > coords.top && y < coords.bottom
        if !inside {
          requestCloseWrapped()
        }
      }, (coords, requestCloseWrapped)))
    <Reanimated.AlertView
      accessible=true
      role=#alert
      accessibilityHint=""
      accessibilityLabel=label
      onAccessibilityEscape=requestCloseWrapped
      importantForAccessibility={closing ? #"no-hide-descendants" : #yes}
      accessibilityViewIsModal={modal && !closing}
      accessibilityElementsHidden=closing
      style={Style.Array([
        Ui.absolute,
        Ui.alignStart,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(
              Math.min(maxWidth, dimensions.width - TooltipStyle.minEdgeSpace * 2.0),
            ),
            "opacity": JsValue.toUnknown(bubbleMeasurements->Option.isSome ? 1 : 0),
            "top": JsValue.toUnknown(coords.top),
            "left": JsValue.toUnknown(coords.left),
            "transformOrigin": JsValue.toUnknown(
              `${Float.toString(
                  coords.tipLeft + TooltipStyle.arrowHalfSize,
                )}px ${coords.computedPosition === Some(#top) ? "bottom" : "top"}`,
            ),
          },
        ),
        exitStyle,
      ])}
    >
      <Reanimated.EnteringChildrenView
        entering={Some(Reanimated.easeBuilder(Reanimated.zoomIn, Reanimated.out(Reanimated.exp)))}
        style={Style.Object(dict{"transformOrigin": JsValue.toUnknown(opposite(position))})}
      >
        <NativeView
          style={Style.Array([
            Ui.absolute,
            Ui.top0,
            Ui.z10,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown(colors.surface),
                "borderTopLeftRadius": JsValue.toUnknown(Ui.rounded2xsRadius),
                "borderBottomRightRadius": JsValue.toUnknown(Ui.rounded2xsRadius),
                "borderColor": JsValue.toUnknown(colors.border.color),
                "borderTopWidth": JsValue.toUnknown(colors.border.width),
                "borderLeftWidth": JsValue.toUnknown(colors.border.width),
                "width": JsValue.toUnknown(TooltipStyle.arrowSize),
                "height": JsValue.toUnknown(TooltipStyle.arrowSize),
                "transform": JsValue.toUnknown([
                  {"rotate": coords.computedPosition === Some(#top) ? "225deg" : "45deg"},
                ]),
                "top": JsValue.toUnknown(coords.tipTop),
                "left": JsValue.toUnknown(coords.tipLeft),
              },
            ),
          ])}
        />
        <NativeView.StyledLayout
          style={Style.Array([
            color === #outlined ? Ui.pxSm : Ui.pxMd,
            Ui.pySm,
            Ui.roundedMd,
            Style.Object(color === #outlined ? Ui.shadowMd(theme.atoms) : Ui.shadowXs(theme.atoms)),
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown(colors.surface),
                "borderColor": JsValue.toUnknown(colors.border.color),
                "borderWidth": JsValue.toUnknown(colors.border.width),
              },
            ),
          ])}
          onLayout={event => {
            let {width, height} = event.nativeEvent["layout"]
            ReactState.dispatchUpdate(setBubbleMeasurements)(prev =>
              switch prev {
              | Some(previous) if previous.width === width && previous.height === height => prev
              | _ => Some({width, height})
              }
            )
          }}
        >
          {children}
        </NativeView.StyledLayout>
      </Reanimated.EnteringChildrenView>
    </Reanimated.AlertView>
  }
}

module ContentView = {
  @react.componentWithProps
  let make = ({children, label}: Types.content) => {
    let {position, color, maxWidth, modal, phase, onClosed, onVisibleChange} = React.useContext(
      tooltipContext,
    )
    let {targetMeasurements} = React.useContext(targetContext)
    let isWithinProvider = React.useContext(providerContext)->Null.toOption->Option.isSome
    let requestClose = React.useCallback1(() => onVisibleChange(false), [onVisibleChange])
    switch (phase, targetMeasurements) {
    | (Hidden, _) | (_, None) => React.null
    | (phase, Some(targetMeasurements)) =>
      let bubble =
        <Bubble
          label
          position
          color
          maxWidth
          modal
          closing={phase === Closing}
          onClosed
          targetMeasurements
          requestClose
        >
          {children}
        </Bubble>
      if isWithinProvider {
        React.jsx(portalGroup.portal, {children: bubble})
      } else {
        <PortalUi.Portal>{bubble}</PortalUi.Portal>
      }
    }
  }
}

module BubbleTextView = {
  @react.componentWithProps
  let make = ({children, label}: Types.content) => {
    let theme = Ui.useTheme()
    let {color} = React.useContext(tooltipContext)
    let colors = TooltipStyle.getTooltipStyle(theme, color)
    <ContentView label>
      <NativeView style={Style.Array([Ui.gapXs])}>
        <Typography
          style={Style.Array([
            Ui.textSm,
            Ui.leadingSnug,
            Style.Object(dict{"color": JsValue.toUnknown(colors.text)}),
          ])}
        >
          {children}
        </Typography>
      </NativeView>
    </ContentView>
  }
}

let \"SheetCompatProvider" = SheetCompatProviderView.make
let \"Provider" = SheetCompatProviderView.make
let \"Outer" = OuterView.make
let \"Target" = TargetView.make
let \"Content" = ContentView.make
let \"BubbleText" = BubbleTextView.make
