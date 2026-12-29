module Style = NativeStyle
open DialogPresentationTypes

type sheetDefaults = {
  ref: React.ref<Nullable.t<sheetHandle>>,
  cornerRadius: option<float>,
  backgroundColor: string,
  colorScheme: [#light | #dark],
}

type sheetOverrides = {
  preventDismiss: bool,
  sourceViewTag: option<float>,
  onSnapPointChange: snapEvent => unit,
  onStateChange: stateEvent => unit,
  onPresentationSizeChange: sizeEvent => unit,
  contentScrollViewTag: option<float>,
  disableDrag: bool,
  children: React.element,
}

type sheetProps

// The app-local native component accepts a genuine set of optional native options.
// Native Babel forwards those open fields between defaults and authoritative overrides.
@val @scope("Object")
external composeSheetProps: (sheetDefaults, option<nativeOptions>, sheetOverrides) => sheetProps =
  "assign"

@module("@bsky.app/bottom-sheet") external sheet: React.component<sheetProps> = "BottomSheet"
@send external present: sheetHandle => unit = "present"
@send external dismiss: sheetHandle => unit = "dismiss"

@module("react")
external useSnapPointState: DialogTypes.nativeSnapPoint => (
  DialogTypes.nativeSnapPoint,
  DialogTypes.nativeSnapPoint => unit,
) = "useState"

@module("#/alf/util/useColorModeTheme")
external useThemeName: unit => [#light | #dark | #dim] = "useThemeName"

@module("#/alf") external useTheme: [#light | #dark | #dim] => RescriptUi.theme = "useTheme"

module SafeAreaProvider = {
  @module("react-native-safe-area-context") @scope("SafeAreaInsetsContext")
  external make: React.component<React.Context.props<NativeSafeArea.insets>> = "Provider"
}

module WidthProvider = {
  @module("#/alf") @scope("BreakpointWidthContext")
  external make: React.component<React.Context.props<option<float>>> = "Provider"
}

module OuterView = {
  @react.componentWithProps
  let make = (
    {control, ?children, ?onOpen, ?onClose, ?preventDismiss, ?nativeOptions, ?testID}: outerProps,
  ) => {
    let theme = useTheme(useThemeName())
    let ref = React.useRef(Nullable.null)
    let closeCallbacks = React.useRef([])
    let {
      ?setDialogIsOpen,
      ?setFullyExpandedCount,
    } = DialogStateContext.useDialogStateControlContext()
    let setDialogIsOpen = setDialogIsOpen->Option.getOrThrow
    let setFullyExpandedCount = setFullyExpandedCount->Option.getOrThrow
    let safeAreaInsets = NativeSafeArea.useInsets()
    let prevSnapPoint = React.useRef(DialogTypes.Hidden)
    let isRegisteredOpen = React.useRef(false)
    let (disableDrag, setDisableDrag) = ReactState.BoolUpdate.useState(false)
    let (presentation, setPresentation) = ReactState.useOptionalDataState(None)
    let (sourceViewTag, setSourceViewTag) = ReactState.useOptionalDataState(None)
    let (snapPoint, setSnapPoint) = useSnapPointState(DialogTypes.Partial)
    let (contentScrollViewTag, setContentScrollViewTag) = ReactState.useOptionalDataState(None)
    let fullHeight = nativeOptions->Option.flatMap(o => o.fullHeight)
    let maxHeight = nativeOptions->Option.flatMap(o => o.maxHeight)
    let popover = nativeOptions->Option.flatMap(o => o.popover)
    let nativeSourceViewTag = nativeOptions->Option.flatMap(o => o.sourceViewTag)
    let measuredScrollViewTag =
      AppEnv.isIos && !(fullHeight->Option.getOr(false)) ? contentScrollViewTag : None
    let shouldPreventDismiss =
      preventDismiss->Option.getOr(false) ||
        nativeOptions->Option.flatMap(o => o.preventDismiss)->Option.getOr(false)
    let callQueuedCallbacks = React.useCallback0(() => {
      for callback of closeCallbacks.current {
        NativeControl.tryCatchSync(callback, reason =>
          logCloseError(
            JsValue.isTruthy(reason) ? reason : JsPromise.String("Error running close callback"),
          )
        )
      }
      closeCallbacks.current = []
    })
    let open_ = React.useCallback7(options => {
      callQueuedCallbacks()
      setSourceViewTag(
        SourceViewTag.getDialogSourceViewTag({
          ?popover,
          nativeSourceViewTag: Nullable.fromOption(nativeSourceViewTag),
          options: Nullable.fromOption(options),
        }),
      )
      setSnapPoint(fullHeight->Option.getOr(false) ? DialogTypes.Full : Partial)
      onOpen->Option.forEach(f => f())
      setDialogIsOpen(control.id, true)
      isRegisteredOpen.current = true
      ref.current->Nullable.toOption->Option.forEach(present)
    }, (
      setDialogIsOpen,
      control.id,
      callQueuedCallbacks,
      onOpen,
      popover,
      nativeSourceViewTag,
      fullHeight,
    ))
    let close = React.useCallback0(callback => {
      switch callback {
      | Some(callback) if typeof(callback) === #function =>
        closeCallbacks.current->Array.push(callback)
      | _ => ()
      }
      ref.current->Nullable.toOption->Option.forEach(dismiss)
    })
    let onCloseAnimationComplete = React.useCallback4(() => {
      setDialogIsOpen(control.id, false)
      isRegisteredOpen.current = false
      callQueuedCallbacks()
      onClose->Option.forEach(f => f()->ignore)
    }, (callQueuedCallbacks, control.id, onClose, setDialogIsOpen))
    let onSnapPointChange = ({nativeEvent: {snapPoint}}: snapEvent) => {
      setSnapPoint(snapPoint)
      if snapPoint === DialogTypes.Full && prevSnapPoint.current !== Full {
        setFullyExpandedCount(Modify(count => count + 1))
      } else if snapPoint !== Full && prevSnapPoint.current === Full {
        setFullyExpandedCount(Modify(count => count - 1))
      }
      prevSnapPoint.current = snapPoint
    }
    let onPresentationSizeChange = React.useCallback1(
      (event: sizeEvent) => setPresentation(Some(event.nativeEvent)),
      [setPresentation],
    )
    let onStateChange = ({nativeEvent: {state}}: stateEvent) =>
      if state === #closed {
        onCloseAnimationComplete()
        setPresentation(None)
        if prevSnapPoint.current === DialogTypes.Full {
          setFullyExpandedCount(Modify(count => count - 1))
        }
        prevSnapPoint.current = Hidden
      }
    React.useImperativeHandle2(
      Nullable.make(control.ref),
      () => Nullable.make({DialogTypes.open_, close}),
      (open_, close),
    )
    let releaseOpenDialogState = React.useEffectEvent(() => {
      if isRegisteredOpen.current {
        isRegisteredOpen.current = false
        setDialogIsOpen(control.id, false)
        if prevSnapPoint.current === DialogTypes.Full {
          setFullyExpandedCount(Modify(count => count - 1))
        }
      }
    })
    React.useEffect0(() => Some(() => releaseOpenDialogState()))
    let popoverPresentation = presentation->Option.map(p => p.isPopover)->Option.getOr(false)
    let isHeightConstrained =
      maxHeight->Option.isSome || fullHeight === Some(true) || popoverPresentation
    let presentationMaxHeight = switch presentation {
    | Some(p)
      if popoverPresentation ||
      fullHeight === Some(true) ||
      maxHeight->Option.isSome ||
      measuredScrollViewTag->Option.isSome =>
      Some(Math.min(maxHeight->Option.getOr(p.height), p.height))
    | _ => None
    }
    let context = ReactState.useMemo10((): DialogTypes.context => {
      DialogTypes.close,
      isNativeDialog: true,
      availableWidth: presentation->Option.map(p => p.width),
      presentationBottomOffset: presentation->Option.map(p => p.bottomOffset)->Option.getOr(0.0),
      isNativePopover: AppEnv.isIos && popoverPresentation,
      nativeSnapPoint: snapPoint,
      disableDrag,
      preventDismiss: shouldPreventDismiss,
      setDisableDrag,
      isWithinDialog: true,
      isHeightConstrained,
      setContentScrollViewTag,
    }, (
      close,
      presentation,
      snapPoint,
      disableDrag,
      shouldPreventDismiss,
      setDisableDrag,
      isHeightConstrained,
      setContentScrollViewTag,
      presentation->Option.map(p => p.isPopover),
      popover,
    ))
    let body =
      <NativeView
        ?testID
        style={Style.Array([
          RescriptUi.relative,
          whenStyle(
            isHeightConstrained,
            Style.Array([RescriptUi.flex1, RescriptUi.android(RescriptUi.flexShrink)]),
          ),
          presentationMaxHeight
          ->Option.map(h => Style.Object(dict{"maxHeight": JsValue.toUnknown(h)}))
          ->Option.getOr(Style.False),
        ])}
      >
        {childrenOrNull(children)}
      </NativeView>
    let body = if AppEnv.isAndroid {
      <GestureHandler.RootView
        style={whenStyle(
          isHeightConstrained,
          Style.Array([RescriptUi.flex1, RescriptUi.flexShrink]),
        )}
      >
        {body}
      </GestureHandler.RootView>
    } else {
      body
    }
    let child =
      <SafeAreaProvider
        value={presentation->Option.map(p => p.safeAreaInsets)->Option.getOr(safeAreaInsets)}
      >
        <ContextProvider value=context>
          <WidthProvider value={presentation->Option.map(p => p.width)}>{body}</WidthProvider>
        </ContextProvider>
      </SafeAreaProvider>
    let props = composeSheetProps(
      {
        ref,
        cornerRadius: RescriptUi.isLiquidGlass ? None : Some(20.0),
        backgroundColor: RescriptUi.backgroundColor(theme.atoms.bg),
        colorScheme: theme.scheme,
      },
      nativeOptions,
      {
        preventDismiss: shouldPreventDismiss,
        sourceViewTag: sourceViewTag->Option.orElse(nativeSourceViewTag),
        onSnapPointChange,
        onStateChange,
        onPresentationSizeChange,
        contentScrollViewTag: measuredScrollViewTag,
        disableDrag,
        children: child,
      },
    )
    React.jsx(sheet, props)
  }
}

module BackdropView = {
  @react.component
  let make = () => React.null
}

let \"Outer" = OuterView.make
let \"Backdrop" = BackdropView.make
