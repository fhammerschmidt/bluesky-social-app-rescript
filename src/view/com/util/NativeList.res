open NativeListTypes
module Style = NativeStyle

module OffsetProvider = {
  let make = React.Context.provider(LayoutContext.scrollbarOffsetContext)
}

@module("#/components/Layout/const") external centerWidth: float = "CENTER_COLUMN_WIDTH"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (bool => unit) => bool => unit = "useNonReactiveCallback"

@get external atomColor: RescriptUi.colorAtom => string = "color"

@val @scope("Object")
external composeProps: (defaults, dict<unknown>, overrides) => ViewsTypes.flatProps = "assign"

@val @scope("Object") external mergeInsets: (insets, option<insets>) => insets = "assign"

// Worklets capture the callable/primitive values rather than imported namespaces.
@inline(never) let readIsIos = () => AppEnv.isIos
@inline(never) let readVideoUpdate = () => BlueskyVideo.updateActiveVideoViewAsync

let useScrollsToTopPropsIOS = () => {
  let isLightboxOpen = LightboxState.useLightboxIsOpenSharedValue()->Null.asNullable
  Some(
    Reanimated.useAnimatedProps(@directive("'worklet'") () => {
      let scrollsToTop = switch isLightboxOpen {
      | Nullable.Value(value) => !(value->Reanimated.get)
      | _ => true
      }
      {scrollsToTop: scrollsToTop}
    }),
  )
}

let useScrollsToTopProps = if AppEnv.isIpad {
  () => Some({scrollsToTop: false})
} else if AppEnv.isIos {
  useScrollsToTopPropsIOS
} else {
  () => None
}

let useViewability = onItemSeen => React.useMemo1(() =>
    switch onItemSeen {
    | None => (None, None)
    | Some(onItemSeen) => (
        Some(
          info => {
            for token of Array.asIterable(info.changed) {
              if token.isViewable {
                onItemSeen(token.item, token.index)
              }
            }
          },
        ),
        Some({itemVisiblePercentThreshold: 40, minimumViewTime: 500.0}),
      )
    }
  , [onItemSeen])

let impl = (props: props, ref: ReactRef.t<handle>) => {
  let {
    ?onScrolledDownChange,
    ?refreshing,
    ?onRefresh,
    ?onItemSeen,
    ?headerOffset,
    ?sideBorders,
    ?disableTabletLayout,
    style: ?baseStyle,
    ?contentContainerStyle,
    ?progressViewOffset,
    ?automaticallyAdjustsScrollIndicatorInsets,
    ?scrollIndicatorInsets,
  } = props
  let rest = JsObject.omitBabelRest(
    props,
    [
      "onScrolledDownChange",
      "refreshing",
      "onRefresh",
      "onItemSeen",
      "headerOffset",
      "sideBorders",
      "disableTabletLayout",
      "style",
      "contentContainerStyle",
      "progressViewOffset",
      "automaticallyAdjustsScrollIndicatorInsets",
    ],
  )
  let isScrolledDown = Reanimated.useSharedValue(false)
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let {isWithinDialog} = DialogContext.useDialogContext()
  let {isWithinSplitView} = MessagesSplitViewContext.useIsWithinSplitView()
  let {isWithinOffsetView} = React.useContext(LayoutContext.scrollbarOffsetContext)
  let center = BreakpointsShared.shouldCenterNativeTabletContent({
    gtMobile,
    isWithinDialog,
    isWithinSplitView,
    isWithinOffsetView,
    disabled: ?disableTabletLayout,
  })
  let contained = isWithinDialog || isWithinSplitView || isWithinOffsetView
  let usesSystemScrollIndicatorInsets = gtMobile && !contained
  let offsetContext = React.useMemo0((): LayoutContext.offset => {isWithinOffsetView: true})
  let dedupe = UseDedupe.useDedupe(Some(400.0))
  let scrollsToTopProps = useScrollsToTopProps()
  let handleScrolledDownChange = useNonReactiveCallback(didScrollDown =>
    switch onScrolledDownChange {
    | Some(callback) => callback(didScrollDown)
    | None => ()
    }
  )
  let {onBeginDrag, onEndDrag, onScroll, onMomentumEnd} = ScrollContext.useScrollHandlers()
  let updateVideo = readVideoUpdate()
  let isIos = readIsIos()
  let scrollHandler = Reanimated.useAnimatedScrollHandlerWithContext({
    onBeginDrag: @directive("'worklet'") (event, ctx) =>
      switch onBeginDrag {
      | Some(callback) => callback(event, ctx)
      | None => ()
      },
    onEndDrag: @directive("'worklet'") (event, ctx) => {
      Reanimated.scheduleOnRNReturning(updateVideo)
      switch onEndDrag {
      | Some(callback) => callback(event, ctx)
      | None => ()
      }
    },
    onScroll: @directive("'worklet'") (event, ctx) => {
      switch onScroll {
      | Some(callback) => callback(event, ctx)
      | None => ()
      }
      let didScrollDown = event.contentOffset["y"] > 200.0
      if isScrolledDown->Reanimated.get !== didScrollDown {
        isScrolledDown->Reanimated.set(didScrollDown)
        switch onScrolledDownChange {
        | Some(_) => Reanimated.scheduleOnRN1(handleScrolledDownChange, didScrollDown)
        | None => ()
        }
      }
      if isIos {
        Reanimated.scheduleOnRNReturning1(dedupe, updateVideo)
      }
    },
    onMomentumEnd: @directive("'worklet'") (event, ctx) => {
      Reanimated.scheduleOnRNReturning(updateVideo)
      switch onMomentumEnd {
      | Some(callback) => callback(event, ctx)
      | None => ()
      }
    },
  })
  let (onViewableItemsChanged, viewabilityConfig) = useViewability(onItemSeen)
  let refreshColor = if Option.isSome(refreshing) || Option.isSome(onRefresh) {
    Some(theme.atoms.text->atomColor)
  } else {
    None
  }
  let isRefreshing = refreshing->Option.getOr(false)
  let progressViewOffset = switch progressViewOffset {
  | Some(_) => progressViewOffset
  | None => headerOffset
  }
  // Match the native component's original React Compiler cache for these effective props.
  let refreshControl = React.useMemo4(() =>
    switch refreshColor {
    | Some(color) =>
      <NativeControls.ListRefreshControl
        key=color
        refreshing=isRefreshing
        onRefresh
        tintColor=color
        titleColor=color
        progressViewOffset
      />
    | None => ReactElements.undefined
    }
  , (onRefresh, refreshColor, isRefreshing, progressViewOffset))
  let style = ViewsTypes.style(baseStyle)
  let style = switch headerOffset {
  | Some(offset) =>
    Styles.addStyle(style, Style.Object(dict{"paddingTop": JsValue.toUnknown(offset)}))
  | None => style
  }
  let automaticallyAdjustsScrollIndicatorInsets = switch automaticallyAdjustsScrollIndicatorInsets {
  | Some(_) => automaticallyAdjustsScrollIndicatorInsets
  | None =>
    if usesSystemScrollIndicatorInsets || contained {
      None
    } else {
      Some(false)
    }
  }
  let scrollIndicatorInsets = if usesSystemScrollIndicatorInsets {
    scrollIndicatorInsets
  } else if contained {
    if Option.isSome(headerOffset) || Option.isSome(scrollIndicatorInsets) {
      Some(mergeInsets({top: ?headerOffset}, scrollIndicatorInsets))
    } else {
      None
    }
  } else {
    Some(mergeInsets({top: ?headerOffset, right: 1.0}, scrollIndicatorInsets))
  }
  let centeredStyle = if center {
    Style.Object(
      dict{
        "width": JsValue.toUnknown("100%"),
        "maxWidth": JsValue.toUnknown(centerWidth),
        "alignSelf": JsValue.toUnknown("center"),
      },
    )
  } else {
    Style.False
  }
  let borders = if !center {
    Style.False
  } else {
    switch sideBorders {
    | None => Style.Undefined
    | Some(false) => Style.False
    | Some(true) =>
      let hairline = NativeApi.StyleSheet.value.hairlineWidth
      Style.Array([
        Style.Object(
          dict{
            "borderLeftWidth": JsValue.toUnknown(hairline),
            "borderRightWidth": JsValue.toUnknown(hairline),
          },
        ),
        Style.Object(theme.atoms.border_contrast_low),
      ])
    }
  }
  let listProps = composeProps(
    {showsVerticalScrollIndicator: true, onViewableItemsChanged, viewabilityConfig},
    rest,
    {
      automaticallyAdjustsScrollIndicatorInsets,
      scrollIndicatorInsets,
      indicatorStyle: theme.scheme === #dark ? #white : #black,
      refreshControl,
      onScroll: scrollHandler,
      animatedProps: scrollsToTopProps,
      scrollEventThrottle: 1,
      style: Style.Array([
        style,
        center ? Style.Object(dict{"width": JsValue.toUnknown("100%")}) : Style.False,
      ]),
      contentContainerStyle: Style.Array([
        centeredStyle,
        borders,
        ViewsTypes.style(contentContainerStyle),
      ]),
      ref,
    },
  )
  <OffsetProvider value=offsetContext>
    {React.jsx(Views.\"FlatList_INTERNAL", listProps)}
  </OffsetProvider>
}

let list = ReactState.forwardRefWithRefs(impl)
ReactState.setComponentDisplayName(list, "List")
let \"List" = React.memo(list)
