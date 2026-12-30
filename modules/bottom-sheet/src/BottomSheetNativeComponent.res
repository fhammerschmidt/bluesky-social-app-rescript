open BottomSheetTypes
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type nativeHandle
@send external dismiss: nativeHandle => unit = "dismiss"
type nativeModule
@send external dismissAll: nativeModule => promise<unknown> = "dismissAll"

@module("expo-modules-core")
external requireNativeViewManager: string => React.component<dict<unknown>> =
  "requireNativeViewManager"

@module("expo-modules-core")
external requireNativeModule: string => nativeModule = "requireNativeModule"

let nativeView = requireNativeViewManager("BottomSheet")
let nativeModule = requireNativeModule("BottomSheet")

let dismissAll = async () => {
  let _ = await dismissAll(nativeModule)
}

type sheetState = {open_: bool, presentationSize: option<presentationSize>}

type innerProps = {
  sheetProps: props,
  nativeViewRef: React.ref<Nullable.t<nativeHandle>>,
  onStateChange: stateEvent => unit,
  onPresentationSizeChange: sizeEvent => unit,
  presentationSize: option<presentationSize>,
}

let viewportCap = (maxHeight, presentationHeight, fullHeight, popover) =>
  switch (maxHeight, presentationHeight) {
  | (Some(maxHeight), Some(height)) => Some(Math.min(maxHeight, height))
  | (Some(maxHeight), None) => Some(maxHeight)
  | (None, height) if fullHeight || popover => height
  | _ => None
  }

let fixedCanvas = Style.Object(
  dict{
    "position": JsValue.toUnknown("absolute"),
    "left": JsValue.toUnknown(0),
    "right": JsValue.toUnknown(0),
  },
)

let flex = Style.Object(dict{"flex": JsValue.toUnknown(1)})
let shrink = Style.Object(dict{"flexShrink": JsValue.toUnknown(1)})

let heightStyle = height =>
  switch height {
  | Some(height) => Style.Object(dict{"maxHeight": JsValue.toUnknown(height)})
  | None => Style.False
  }

module Inner = {
  @react.componentWithProps
  let make = (
    {
      sheetProps,
      nativeViewRef,
      onStateChange,
      onPresentationSizeChange,
      presentationSize,
    }: innerProps,
  ) => {
    let {
      children,
      ?backgroundColor,
      ?containerBackgroundColor,
      ?contentScrollViewTag,
      ?maxHeight,
      ?popover,
      ?popoverWidth,
      ?cornerRadius,
      ?fullHeight,
    } = sheetProps
    let isIos = Bindings.NativeApi.Platform.os === "ios"
    let isAndroid = Bindings.NativeApi.Platform.os === "android"
    let presentationHeight = if isIos {
      presentationSize->Option.map(size => size.height)
    } else {
      None
    }
    let hasPresentedPopover =
      presentationSize->Option.map(size => size.isPopover)->Option.getOr(false)
    let fullHeight = fullHeight->Option.getOr(false)
    let usesMeasuredContentHeight =
      isIos && presentationHeight->Option.isSome && contentScrollViewTag->Option.isSome
    let isHeightConstrained = maxHeight->Option.isSome || fullHeight || hasPresentedPopover
    let viewportMaxHeight = viewportCap(
      maxHeight,
      presentationHeight,
      fullHeight,
      hasPresentedPopover,
    )
    // Measured content may be capped without stretching its natural height.
    let effectiveViewportMaxHeight = switch viewportMaxHeight {
    | Some(_) => viewportMaxHeight
    | None if usesMeasuredContentHeight => presentationHeight
    | None => None
    }
    let nativeContainerBackgroundColor = if isIos {
      switch containerBackgroundColor {
      | Some(_) => containerBackgroundColor
      | None => backgroundColor
      }
    } else {
      backgroundColor
    }
    let cornerRadius = cornerRadius->Option.getOr(0.)
    let background = if isIos {
      Some(Text("transparent"))
    } else {
      backgroundColor
    }
    // Android sizes the Fabric canvas after the first layout. Both flex wrappers
    // must allow Yoga to shrink the initial content-height flex basis.
    let contentStyle = Style.Array([
      Style.Object(
        dict{"flex": JsValue.toUnknown(1), "backgroundColor": JsValue.toUnknown(background)},
      ),
      heightStyle(effectiveViewportMaxHeight),
      if isAndroid {
        Style.Object(
          dict{
            "flexShrink": JsValue.toUnknown(1),
            "borderTopLeftRadius": JsValue.toUnknown(cornerRadius),
            "borderTopRightRadius": JsValue.toUnknown(cornerRadius),
            "overflow": JsValue.toUnknown("hidden"),
          },
        )
      } else {
        Style.False
      },
    ])
    let innerStyle = Style.Array([
      if isHeightConstrained {
        flex
      } else {
        Style.False
      },
      heightStyle(effectiveViewportMaxHeight),
      if isHeightConstrained && isAndroid {
        shrink
      } else {
        Style.False
      },
    ])
    // Forward native View props, retaining unmodeled platform options. The
    // measured height/width itself belongs to the native Fabric canvas.
    let rest = Bindings.JsObject.omitOwnEnumerable(
      sheetProps,
      [
        "children",
        "backgroundColor",
        "containerBackgroundColor",
        "contentScrollViewTag",
        "maxHeight",
        "onStateChange",
        "onPresentationSizeChange",
        "popover",
        "popoverWidth",
        "ref",
      ],
    )
    if isIos {
      rest->Dict.set("contentScrollViewTag", JsValue.toUnknown(contentScrollViewTag))
      rest->Dict.set("popover", JsValue.toUnknown(popover->Option.getOr(#never)))
      rest->Dict.set("popoverWidth", JsValue.toUnknown(popoverWidth))
      rest->Dict.set("onPresentationSizeChange", JsValue.toUnknown(onPresentationSizeChange))
    }
    rest->Dict.set("maxHeight", JsValue.toUnknown(maxHeight))
    rest->Dict.set("onStateChange", JsValue.toUnknown(onStateChange))
    rest->Dict.set("ref", JsValue.toUnknown(nativeViewRef))
    // Insets are the fallback until native sizing lands; never set width or height.
    rest->Dict.set("style", JsValue.toUnknown(fixedCanvas))
    rest->Dict.set("containerBackgroundColor", JsValue.toUnknown(nativeContainerBackgroundColor))
    rest->Dict.set(
      "children",
      JsValue.toUnknown(
        <Bindings.NativeView style=contentStyle>
          <Bindings.NativeView style=innerStyle>
            <BottomSheetPortal.PortalProvider>{children}</BottomSheetPortal.PortalProvider>
          </Bindings.NativeView>
        </Bindings.NativeView>,
      ),
    )
    React.jsx(nativeView, rest)
  }
}

@react.componentWithProps
let make = (props: props) => {
  let portal = BottomSheetPortal.useBottomSheetPortal_INTERNAL()
  let nativeRef = React.useRef(Nullable.null)
  let (state, setState) = React.useState((): sheetState => {open_: false, presentationSize: None})
  // Native events can arrive together in one React batch. The original class
  // reads its last committed presentation size, not an earlier queued update.
  let committed = React.useRef(state)
  let latest = React.useRef(props)
  React.useLayoutEffectOnEveryRender(() => {
    latest.current = props
    committed.current = state
    None
  })
  let handle = React.useMemo0((): handle => {
    present: () => setState(_ => {open_: true, presentationSize: None}),
    dismiss: () =>
      switch nativeRef.current {
      | Nullable.Value(view) => dismiss(view)
      | _ => ()
      },
  })
  Bindings.ReactState.useImperativeHandleRef(props.ref, () => handle, [handle])
  let onStateChange = React.useCallback0((event: stateEvent) => {
    let isOpen = event.nativeEvent.state !== #closed
    let presentationSize = if isOpen {
      committed.current.presentationSize
    } else {
      None
    }
    setState(_ => {open_: isOpen, presentationSize})
    latest.current.onStateChange->Option.forEach(callback => callback(event))
  })
  let onPresentationSizeChange = React.useCallback0((event: sizeEvent) => {
    setState(previous => {...previous, presentationSize: Some(event.nativeEvent)})
    latest.current.onPresentationSizeChange->Option.forEach(callback => callback(event))
  })
  if !JsValue.isTruthy(portal) {
    JsExn.throw(
      JsError.make(
        "BottomSheet: You need to wrap your component tree with a <BottomSheetPortalProvider> to use the bottom sheet.",
      ),
    )
  }
  if !state.open_ {
    React.null
  } else {
    React.jsx(
      portal,
      {
        children: <Inner
          sheetProps=props
          nativeViewRef=nativeRef
          onStateChange
          onPresentationSizeChange
          presentationSize={state.presentationSize}
        />,
      },
    )
  }
}

let \"BottomSheetNativeComponent" = BottomSheetTypes.withStatics(make, {dismissAll: dismissAll})
