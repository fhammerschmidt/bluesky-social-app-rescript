open AppList
module Style = NativeStyle
module Scroll = ListWebScroll

type webSize = {width: option<float>, height: option<float>}

type webScrollEvent = {
  contentOffset: {"x": float, "y": float},
  layoutMeasurement: webSize,
  contentSize: webSize,
}

type webScrollHandlers = {onScroll: option<(webScrollEvent, dict<unknown>) => unit>}

@module("#/lib/ScrollContext")
external useWebScrollHandlers: unit => webScrollHandlers = "useScrollHandlers"

type featureFlags = {
  enabled: string => bool,
  @as("WebListVirtualizationEnable") webListVirtualizationEnable: string,
}

type analytics = {features: featureFlags}
@module("#/analytics") external useAnalytics: unit => analytics = "useAnalytics"

let useWebListTelemetry = WebListTelemetry.create(
  ~startedAt=Date.now(),
  ~sampled=Math.random() < 0.1,
)

type styles = {
  minHeightViewport: Style.t,
  parentTreeVisibilityDetector: Style.t,
  aboveTheFoldDetector: Style.t,
}

let styles: styles = NativeApi.StyleSheet.create({
  minHeightViewport: Style.Object(dict{"minHeight": JsValue.toUnknown("100vh")}),
  parentTreeVisibilityDetector: Style.Object(
    dict{
      "position": JsValue.toUnknown("fixed"),
      "top": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
      "bottom": JsValue.toUnknown(0),
    },
  ),
  aboveTheFoldDetector: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "top": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
    },
  ),
})

let renderAccessory = value =>
  switch value {
  | Some(Null.Value(value)) => Accessory.render(value)
  | _ => React.null
  }

let animatedBehavior = (animated, ~default) => {
  let enabled = switch animated {
  | Some(Null.Value(value)) => value
  | Some(Null.Null) => false
  | None => default
  }
  enabled ? #smooth : #instant
}

let rawNullable = value =>
  switch value {
  | Some(value) => Null.asNullable(value)
  | None => Nullable.undefined
  }

// Preserve the caller's two arguments instead of eta-reducing to Array.map(extract).
@inline(never) let rowKey = (extract, item, index) => extract(item, index)

let impl = (props: props<row>, ref: ReactRef.t<handle>) => {
  let {
    ?listHeaderComponent,
    ?listFooterComponent,
    ?listEmptyComponent,
    disableFullWindowScroll: ?disableFullWindowScrollProp,
    ?contentContainerStyle,
    ?data,
    ?desktopFixedHeight,
    ?headerOffset,
    ?keyExtractor,
    ?onStartReached,
    ?onStartReachedThreshold,
    ?onEndReached,
    ?onEndReachedThreshold,
    ?onScrolledDownChange,
    ?onContentSizeChange,
    ?onItemSeen,
    ?renderItem,
    ?extraData,
    style: ?baseStyle,
    ?disableVirtualization,
    ?initialNumToRender,
  } = props
  let rest = JsObject.omitBabelRest(
    props,
    [
      "ListHeaderComponent",
      "ListFooterComponent",
      "ListEmptyComponent",
      "disableFullWindowScroll",
      "contentContainerStyle",
      "data",
      "desktopFixedHeight",
      "headerOffset",
      "keyExtractor",
      "refreshing",
      "onStartReached",
      "onStartReachedThreshold",
      "onEndReached",
      "onEndReachedThreshold",
      "onRefresh",
      "onScrolledDownChange",
      "onContentSizeChange",
      "onItemSeen",
      "renderItem",
      "extraData",
      "style",
      "disableVirtualization",
      "initialNumToRender",
      "children",
      "ref",
    ],
  )
  let {onScroll} = useWebScrollHandlers()
  let {isWithinSplitView} = MessagesSplitViewContext.useIsWithinSplitView()
  let theme = RescriptUi.useTheme()
  let analytics = useAnalytics()
  let disableFullWindowScroll = disableFullWindowScrollProp->Option.getOr(isWithinSplitView)
  let sourceData = data
  let data = switch sourceData {
  | Some(Null.Value(items)) => items
  | _ => []
  }
  let isEmpty = Array.length(data) === 0
  let header = renderAccessory(listHeaderComponent)
  let footer = renderAccessory(listFooterComponent)
  let empty = renderAccessory(listEmptyComponent)
  let style = ViewsTypes.style(baseStyle)
  let style = switch headerOffset {
  | Some(offset) =>
    Styles.addStyle(style, Style.Object(dict{"paddingTop": JsValue.toUnknown(offset)}))
  | _ => style
  }

  let nativeRef = React.useRef(Nullable.null)
  let getScrollableNode = React.useCallback1(() =>
    if disableFullWindowScroll {
      switch nativeRef.current {
      | Nullable.Value(node) => Some(Scroll.Element(node))
      | _ => None
      }
    } else {
      Some(Scroll.Window)
    }
  , [disableFullWindowScroll])

  // Rows register their own DOM nodes instead of relying on the container's children.
  let rowNodesRef = React.useRef(Map.make())
  let registerRowNode = React.useCallback0((index, node) =>
    switch node {
    | Nullable.Value(node) => rowNodesRef.current->Map.set(index, node)->ignore
    | _ => rowNodesRef.current->Map.delete(index)->ignore
    }
  )
  let (isInsideVisibleTree, setIsInsideVisibleTree) = ReactState.useLazyBoolState(() => false)
  // Match the original cached key array and its two-argument extractor call.
  let keys = React.useMemo2(() =>
    switch sourceData {
    | Some(Null.Value(items)) if Array.length(items) > 0 =>
      let extract = keyExtractor->Option.getUnsafe
      items->Array.mapWithIndex((item, index) => rowKey(extract, item, index))
    | _ => []
    }
  , (sourceData, keyExtractor))
  let scrollRoot = disableFullWindowScroll ? Null.make(nativeRef) : Null.null
  let virtualizer = UseListVirtualizer.useListVirtualizer({
    enabled: !(disableVirtualization->Option.getOr(false)) &&
    analytics.features.enabled(analytics.features.webListVirtualizationEnable),
    keys,
    ?initialNumToRender,
    scrollRootRef: scrollRoot,
    isActive: isInsideVisibleTree,
  })
  let {
    start: windowStart,
    end: windowEnd,
    topSpacerHeight,
    bottomSpacerHeight,
    placeholders,
    markerRef,
    observeRow,
    getScrollOffsetForIndex,
  } = virtualizer

  ReactState.useImperativeHandleRef2(
    ref,
    (): handle => {
      scrollToTop: () =>
        getScrollableNode()->Option.forEach(node => Scroll.scrollTo(node, {top: 0.0})),
      scrollToOffset: ({?animated, offset}: ViewsTypes.offsetOptions) =>
        getScrollableNode()->Option.forEach(node =>
          Scroll.scrollTo(
            node,
            {left: 0.0, top: offset, behavior: animatedBehavior(animated, ~default=false)},
          )
        ),
      scrollToEnd: options => {
        let animated = options->Option.flatMap(options => options.animated)
        getScrollableNode()->Option.forEach(node =>
          Scroll.scrollTo(
            node,
            {
              left: 0.0,
              top: Scroll.scrollHeight(node),
              behavior: animatedBehavior(animated, ~default=true),
            },
          )
        )
      },
      scrollToIndex: ({?animated, index}: ViewsTypes.indexOptions) => {
        let scrollIntoView = node =>
          BrowserGeometry.scrollIntoView(
            node,
            {block: #center, behavior: animatedBehavior(animated, ~default=true)},
          )
        switch rowNodesRef.current->Map.get(index) {
        | Some(node) => scrollIntoView(node)
        | None =>
          switch getScrollOffsetForIndex(index) {
          | Null.Value(offset) =>
            getScrollableNode()->Option.forEach(node =>
              Scroll.scrollTo(node, {top: offset, behavior: #instant})
            )
            Scroll.whenRowMounts(() => rowNodesRef.current->Map.get(index), scrollIntoView, 10)
          | Null.Null => ()
          }
        }
      },
    },
    (getScrollableNode, getScrollOffsetForIndex),
  )

  let containerRef = React.useRef(Nullable.null)
  WebListRows.useResizeObserver(containerRef, onContentSizeChange)
  useWebListTelemetry({
    containerRef: nativeRef,
    enabled: isInsideVisibleTree,
    itemCount: Array.length(data),
    rowNodesRef,
  })
  let handleScroll = useVoidCallback(() => {
    if isInsideVisibleTree {
      let node = getScrollableNode()
      switch onScroll {
      | Some(callback) =>
        callback(
          {
            contentOffset: {
              "x": Math.max(0.0, node->Option.mapOr(0.0, Scroll.scrollX)),
              "y": Math.max(0.0, node->Option.mapOr(0.0, Scroll.scrollY)),
            },
            layoutMeasurement: {
              width: node->Option.map(Scroll.clientWidth),
              height: node->Option.map(Scroll.clientHeight),
            },
            contentSize: {
              width: node->Option.map(Scroll.scrollWidth),
              height: node->Option.map(Scroll.scrollHeight),
            },
          },
          dict{},
        )
      | _ => ()
      }
    }
  })
  React.useEffect4(() => {
    if !isInsideVisibleTree {
      None
    } else {
      switch getScrollableNode() {
      | Some(node) =>
        Scroll.addScrollListener(node, handleScroll)
        Some(() => Scroll.removeScrollListener(node, handleScroll))
      | None => Some(() => ())
      }
    }
  }, (isInsideVisibleTree, handleScroll, disableFullWindowScroll, getScrollableNode))

  let isScrolledDown = React.useRef(false)
  let handleAboveTheFoldVisibleChange = isAboveTheFold => {
    let didScrollDown = !isAboveTheFold
    if isScrolledDown.current !== didScrollDown {
      isScrolledDown.current = didScrollDown
      React.startTransition(() =>
        onScrolledDownChange->Option.forEach(callback => callback(didScrollDown))
      )
    }
  }
  let startThreshold = onStartReachedThreshold->Option.getOr(2.0)
  let endThreshold = onEndReachedThreshold->Option.getOr(2.0)
  let onHeadVisibilityChange = useBoolCallback(visible => {
    if visible {
      onStartReached->Option.forEach(callback =>
        callback({distanceFromStart: JsValue.isTruthy(startThreshold) ? startThreshold : 0.0})
      )
    }
  })
  let onTailVisibilityChange = useBoolCallback(visible => {
    if visible {
      onEndReached->Option.forEach(callback =>
        callback({distanceFromEnd: JsValue.isTruthy(endThreshold) ? endThreshold : 0.0})
      )
    }
  })

  let visibleRows = if isEmpty {
    empty
  } else {
    <>
      {Option.isSome(observeRow)
        ? <NativeView.WebRefView ref=markerRef />
        : ReactElements.undefined}
      {switch placeholders {
      | Some(placeholders) =>
        placeholders.before
        ->Array.map(placeholder =>
          <WebListRows.FindablePlaceholder
            key=placeholder.key height=placeholder.height text=placeholder.text
          />
        )
        ->React.array
      | None =>
        Option.isSome(observeRow)
          ? <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(topSpacerHeight)})} />
          : ReactElements.undefined
      }}
      {data
      ->Array.slice(~start=windowStart, ~end=windowEnd)
      ->Array.mapWithIndex((item, i) => {
        let index = windowStart + i
        let key = keys->Array.getUnsafe(index)
        <WebListRows.Row
          key
          rowKey=key
          item
          index
          renderItem={rawNullable(renderItem)}
          extraData
          onItemSeen
          registerRowNode
          observeRow
        />
      })
      ->React.array}
      {switch placeholders {
      | Some(placeholders) =>
        placeholders.after
        ->Array.map(placeholder =>
          <WebListRows.FindablePlaceholder
            key=placeholder.key height=placeholder.height text=placeholder.text
          />
        )
        ->React.array
      | None =>
        Option.isSome(observeRow)
          ? <NativeView
              style={Style.Object(dict{"height": JsValue.toUnknown(bottomSpacerHeight)})}
            />
          : ReactElements.undefined
      }}
    </>
  }

  let outerStyle = Style.Array([
    isWithinSplitView
      ? RescriptUi.web(
          Style.Object(
            dict{
              "scrollbarWidth": JsValue.toUnknown("thin"),
              "scrollbarColor": JsValue.toUnknown(
                RescriptUi.contrast100(theme.palette) ++ " transparent",
              ),
            },
          ),
        )
      : Style.False,
    style,
    disableFullWindowScroll
      ? Style.Object(
          dict{
            "flex": JsValue.toUnknown(1),
            "overflowY": JsValue.toUnknown(isWithinSplitView ? "auto" : "scroll"),
          },
        )
      : Style.False,
  ])
  let innerStyle = Style.Array([
    ViewsTypes.style(contentContainerStyle),
    JsValue.isTruthy(desktopFixedHeight) && !disableFullWindowScroll
      ? styles.minHeightViewport
      : Style.Null,
  ])
  let parentVisibility =
    <WebListRows.Visibility
      onVisibleChange=setIsInsideVisibleTree style=styles.parentTreeVisibilityDetector
    />
  let layout =
    <RescriptUi.LayoutCenter>
      <NativeView.WebRefView ref=containerRef style=innerStyle>
        <WebListRows.Visibility
          root=scrollRoot
          onVisibleChange=handleAboveTheFoldVisibleChange
          style={Style.Array([
            styles.aboveTheFoldDetector,
            Style.Object(dict{"height": JsValue.toUnknown(headerOffset)}),
          ])}
        />
        {if Option.isSome(onStartReached) && !isEmpty {
          <WebListRows.EdgeVisibility
            root=scrollRoot
            onVisibleChange=onHeadVisibilityChange
            topMargin={JsValue.toString(startThreshold * 100.0) ++ "%"}
            containerRef
          />
        } else {
          React.null
        }}
        {header}
        {visibleRows}
        {if Option.isSome(onEndReached) && !isEmpty {
          <WebListRows.EdgeVisibility
            root=scrollRoot
            onVisibleChange=onTailVisibilityChange
            bottomMargin={JsValue.toString(endThreshold * 100.0) ++ "%"}
            containerRef
          />
        } else {
          React.null
        }}
        {footer}
      </NativeView.WebRefView>
    </RescriptUi.LayoutCenter>
  let viewProps: NativeView.WebListSurface.props = {
    ref: nativeRef,
    style: outerStyle,
    children: React.array([parentVisibility, layout]),
  }
  React.jsxs(NativeView.WebListSurface.make, ObjectSpread.copyUpdate(viewProps, () => rest))
}

let \"List" = React.memo(ReactState.forwardRefWithRefs(impl))
