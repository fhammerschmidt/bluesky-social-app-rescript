type alignment = [#center | #left]

type props = {
  testID?: string,
  selectedPage: int,
  items: array<string>,
  unread?: array<bool>,
  align?: alignment,
  indicatorColor?: string,
  backgroundColor?: string,
  onSelect?: int => unit,
  onPressSelected?: int => unit,
  dragProgress?: Reanimated.sharedValue<float>,
  dragState?: Reanimated.sharedValue<Pager.scrollState>,
  transparent?: bool,
}

module Ui = RescriptUi
module Style = NativeStyle
let style = fields => Style.Object(fields)
let value = JsValue.toUnknown
let itemPadding = 10.
let contentPadding = 6.
let offscreenItemWidth = 20.

type styles = {
  contentContainer: Style.t,
  items: Style.t,
  itemsCentered: Style.t,
  itemContainer: Style.t,
  itemContainerCentered: Style.t,
  item: Style.t,
  itemCentered: Style.t,
  itemInner: Style.t,
  itemText: Style.t,
  outerBottomBorder: Style.t,
}

let styles: styles = NativeApi.StyleSheet.create({
  contentContainer: style(
    dict{
      "flexGrow": value(1),
      "backgroundColor": value("transparent"),
      "paddingHorizontal": value(contentPadding),
    },
  ),
  items: style(dict{"flexDirection": value("row")}),
  itemsCentered: style(dict{"flexGrow": value(1)}),
  itemContainer: style(dict{"flexShrink": value(0)}),
  itemContainerCentered: style(dict{"flexGrow": value(1)}),
  item: style(
    dict{
      "paddingTop": value(10),
      "paddingHorizontal": value(itemPadding),
      "justifyContent": value("center"),
    },
  ),
  itemCentered: style(dict{"flexGrow": value(1)}),
  itemInner: style(
    dict{
      "alignItems": value("center"),
      "flexGrow": value(1),
      "paddingBottom": value(10),
      "borderBottomWidth": value(3),
      "borderBottomColor": value("transparent"),
    },
  ),
  itemText: style(dict{"lineHeight": value(20), "textAlign": value("center")}),
  outerBottomBorder: style(
    dict{
      "position": value("absolute"),
      "left": value(0),
      "right": value(0),
      "top": value("100%"),
      "height": value(NativeApi.StyleSheet.value.hairlineWidth),
    },
  ),
})

let interpolate = Reanimated.interpolateValue
let interpolateClamped = Reanimated.interpolateClampedValue
let scrollTo = Reanimated.scrollToValue

type layout = NativeEvents.layout
type syncState = [#synced | #unsynced | #"needs-sync"]
let suffix = (testID, suffix) => testID->Option.map(name => name ++ "-" ++ suffix)

let unreadStyle = color =>
  style(
    dict{
      "position": value("absolute"),
      "top": value(2),
      "right": value(0),
      "width": value(8),
      "height": value(8),
      "borderRadius": value(4),
      "backgroundColor": value(color),
    },
  )

let conditional = (c, v) => c ? v : Style.False

module TabBarItem = {
  type props = {
    index: int,
    testID?: string,
    dragProgress: Reanimated.sharedValue<float>,
    item: string,
    unread?: bool,
    onPressItem: int => unit,
    onItemLayout: (int, layout) => unit,
    onTextLayout: (int, layout) => unit,
    align: alignment,
  }

  @react.componentWithProps
  let make = (
    {
      index,
      ?testID,
      dragProgress,
      item,
      ?unread,
      onPressItem,
      onItemLayout,
      onTextLayout,
      align,
    }: props,
  ) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
      if !Reanimated.inWorklet {
        Style.Object(dict{"opacity": JsValue.toUnknown(0.7)})
      } else {
        let index = Int.toFloat(index)
        Style.Object(
          dict{
            "opacity": JsValue.toUnknown(
              interpolateClamped(
                dragProgress->Reanimated.get,
                [index - 1., index, index + 1.],
                [0.7, 1., 0.7],
                #clamp,
              ),
            ),
          },
        )
      }
    })
    let handleLayout = React.useCallback2(
      (e: NativeEvents.layoutEvent) =>
        Reanimated.scheduleOnUI2(onItemLayout, index, e.nativeEvent.layout),
      (index, onItemLayout),
    )
    let handleTextLayout = React.useCallback2(
      (e: NativeEvents.layoutEvent) =>
        Reanimated.scheduleOnUI2(onTextLayout, index, e.nativeEvent.layout),
      (index, onTextLayout),
    )
    let centered = align === #center
    let hasUnread = unread->Option.getOr(false)
    <NativeView.DetailedStyledLayout
      onLayout=handleLayout
      style={Style.Array([
        styles.itemContainer,
        conditional(centered, styles.itemContainerCentered),
      ])}
    >
      <PressableWithHover
        testID={testID->Option.getOr("undefined") ++ "-selector-" ++ Int.toString(index)}
        style={NativePressable.Array([styles.item, conditional(centered, styles.itemCentered)])}
        hoverStyle={Style.Object(theme.atoms.bg_contrast_25)}
        onPress={_ => onPressItem(index)}
        accessibilityLabel=?{hasUnread
          ? Some(translate(Lingui.msgTag`${Lingui.Text(item)}, unread`))
          : None}
        accessibilityHint=""
        accessibilityRole="tab"
      >
        <Reanimated.View style={Style.Array([animatedStyle, styles.itemInner])}>
          <NativeView
            style={conditional(Option.isSome(unread), style(dict{"paddingHorizontal": value(12)}))}
          >
            <Typography
              emoji=true
              testID=?{suffix(testID, item)}
              style={Style.Array([
                styles.itemText,
                Style.Object(theme.atoms.text),
                Ui.textMd,
                Ui.fontSemiBold,
              ])}
              onLayout=handleTextLayout
            >
              {React.string(item)}
            </Typography>
            {hasUnread
              ? <NativeView.AriaHidden
                  ariaHidden=true
                  testID=?{suffix(testID, "unread-" ++ Int.toString(index))}
                  style={unreadStyle(theme.palette.primary_500)}
                />
              : ReactElements.falseNode}
          </NativeView>
        </Reanimated.View>
      </PressableWithHover>
    </NativeView.DetailedStyledLayout>
  }
}

@react.componentWithProps
let make = (
  {
    ?testID,
    selectedPage,
    items,
    ?unread,
    ?align,
    ?onSelect,
    ?onPressSelected,
    ?dragProgress,
    ?dragState,
    ?transparent,
  }: props,
) => {
  let dragProgress = dragProgress->Option.getUnsafe
  let dragState = dragState->Option.getUnsafe
  let align = align->Option.getOr(#center)
  let theme = Ui.useTheme()
  let scrollElRef = Reanimated.useAnimatedRef()
  let syncScrollState = Reanimated.useSharedValue((#synced: syncState))
  let didInitialScroll = Reanimated.useSharedValue(false)
  let contentSize = Reanimated.useSharedValue(0.)
  let containerSize = Reanimated.useSharedValue(0.)
  let scrollX = Reanimated.useSharedValue(0.)
  let layouts = Reanimated.useSharedValue(([]: array<Nullable.t<layout>>))
  let textLayouts = Reanimated.useSharedValue(([]: array<Nullable.t<layout>>))
  let itemsLength = items->Array.length

  let scrollToOffsetJS = React.useCallback1(x =>
    switch scrollElRef.current {
    | Nullable.Value(scroll) => Reanimated.scrollToXY(scroll, {x, y: 0., animated: true})
    | _ => ()
    }
  , [scrollElRef])
  let indexToOffset = React.useCallback4(@directive("'worklet'") index => {
    let layout = Array.getUnsafe(layouts->Reanimated.get, Float.toInt(index))
    let availableSize = containerSize->Reanimated.get - 2. * contentPadding
    let maxOffset = Math.max(0., contentSize->Reanimated.get - availableSize)
    switch layout {
    | Nullable.Value(layout) =>
      if maxOffset === 0. {
        0.
      } else {
        let freeSpace = availableSize - layout.width
        let accumulatingOffset = interpolateClamped(
          index,
          [0., Int.toFloat(itemsLength) - 1.],
          [0., freeSpace],
          #clamp,
        )
        Math.min(Math.max(layout.x - accumulatingOffset, 0.), maxOffset)
      }
    | _ => itemsLength > 1 ? index / (Int.toFloat(itemsLength) - 1.) * maxOffset : 0.
    }
  }, (itemsLength, contentSize, containerSize, layouts))
  let progressToOffset = React.useCallback1(
    @directive("'worklet'") progress =>
      interpolateClamped(
        progress,
        [Math.floor(progress), Math.ceil(progress)],
        [indexToOffset(Math.floor(progress)), indexToOffset(Math.ceil(progress))],
        #clamp,
      ),
    [indexToOffset],
  )

  Reanimated.useReactionWithPrevious(
    @directive("'worklet'") () => layouts->Reanimated.get->Array.length,
    @directive("'worklet'") (next, prev) => {
      if Null.make(next) !== prev && next === itemsLength && !(didInitialScroll->Reanimated.get) {
        didInitialScroll->Reanimated.set(true)
        Reanimated.scheduleOnRN1(scrollToOffsetJS, progressToOffset(dragProgress->Reanimated.get))
      }
    },
  )
  Reanimated.useReactionWithPrevious(
    @directive("'worklet'") () => dragProgress->Reanimated.get,
    @directive("'worklet'") (next, prev) => {
      if (
        Null.make(next) !== prev &&
        dragState->Reanimated.value !== #idle &&
        syncScrollState->Reanimated.get === #synced
      ) {
        scrollTo(scrollElRef, progressToOffset(next), 0., false)->ignore
      }
    },
  )
  Reanimated.useReactionWithPrevious(
    @directive("'worklet'") () => dragState->Reanimated.value,
    @directive("'worklet'") (next, prev) => {
      if (
        Null.make(next) !== prev &&
        next === #idle &&
        (syncScrollState->Reanimated.get === #unsynced ||
          syncScrollState->Reanimated.get === #"needs-sync")
      ) {
        scrollTo(scrollElRef, progressToOffset(dragProgress->Reanimated.get), 0., true)->ignore
        syncScrollState->Reanimated.set(#synced)
      }
    },
  )
  let onPressUIThread = React.useCallback6(@directive("'worklet'") index => {
    switch Array.getUnsafe(layouts->Reanimated.get, index) {
    | Nullable.Value(itemLayout) =>
      let leftEdge = itemLayout.x - offscreenItemWidth
      let rightEdge = itemLayout.x + itemLayout.width + offscreenItemWidth
      let scrollLeft = scrollX->Reanimated.get
      let scrollRight = scrollLeft + containerSize->Reanimated.get
      let scrollIntoView = leftEdge < scrollLeft || rightEdge > scrollRight
      if (
        syncScrollState->Reanimated.get === #synced ||
        syncScrollState->Reanimated.get === #"needs-sync" ||
        scrollIntoView
      ) {
        scrollTo(scrollElRef, progressToOffset(Int.toFloat(index)), 0., true)->ignore
        syncScrollState->Reanimated.set(#synced)
      } else {
        syncScrollState->Reanimated.set(#"needs-sync")
      }
    | _ => ()
    }
  }, (syncScrollState, scrollElRef, scrollX, progressToOffset, containerSize, layouts))
  let onItemLayout = React.useCallback1(@directive("'worklet'") (index, layout) => {
    layouts->Reanimated.modify(values => {
      Array.setUnsafe(values, index, Nullable.make(layout))
      values
    })
  }, [layouts])
  let onTextLayout = React.useCallback1(@directive("'worklet'") (index, layout) => {
    textLayouts->Reanimated.modify(values => {
      Array.setUnsafe(values, index, Nullable.make(layout))
      values
    })
  }, [textLayouts])
  let indicatorStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let opacityZero = Style.Object(dict{"opacity": JsValue.toUnknown(0)})
    if !Reanimated.inWorklet {
      opacityZero
    } else {
      let layoutsValue = layouts->Reanimated.get
      let textLayoutsValue = textLayouts->Reanimated.get
      if (
        layoutsValue->Array.length !== itemsLength || textLayoutsValue->Array.length !== itemsLength
      ) {
        opacityZero
      } else {
        let scaleX = index => {
          let textWidth =
            Array.getUnsafe(textLayoutsValue, index)
            ->Nullable.getUnsafe
            ->((layout: NativeEvents.layout) => layout.width)
          let itemWidth =
            Array.getUnsafe(layoutsValue, index)
            ->Nullable.getUnsafe
            ->((layout: NativeEvents.layout) => layout.width)
          let indicatorWidth = Math.min(Math.max(45., textWidth), itemWidth - 2. * contentPadding)
          indicatorWidth / contentSize->Reanimated.get
        }
        let transform = if textLayoutsValue->Array.length === 1 {
          [dict{"scaleX": scaleX(0)}]
        } else {
          [
            dict{
              "translateX": interpolate(
                dragProgress->Reanimated.get,
                layoutsValue->Array.mapWithIndex(@directive("'worklet'") (_, index) =>
                  Int.toFloat(index)
                ),
                layoutsValue->Array.map(@directive("'worklet'") layout => {
                  let layout = Nullable.getUnsafe(layout)
                  layout.x + layout.width / 2. - contentSize->Reanimated.get / 2.
                }),
              ),
            },
            dict{
              "scaleX": interpolate(
                dragProgress->Reanimated.get,
                textLayoutsValue->Array.mapWithIndex(@directive("'worklet'") (_, index) =>
                  Int.toFloat(index)
                ),
                textLayoutsValue->Array.mapWithIndex(@directive("'worklet'") (_, index) =>
                  scaleX(index)
                ),
              ),
            },
          ]
        }
        Style.Object(
          dict{"opacity": JsValue.toUnknown(1), "transform": JsValue.toUnknown(transform)},
        )
      }
    }
  })
  let onPressItem = React.useCallback4(index => {
    Reanimated.scheduleOnUI1(onPressUIThread, index)
    onSelect->Option.forEach(callback => callback(index))
    if index === selectedPage {
      onPressSelected->Option.forEach(callback => callback(index))
    }
  }, (onSelect, selectedPage, onPressSelected, onPressUIThread))
  // The original React Compiler keeps this exact eight-dependency
  // array of item elements across unrelated renders.
  let itemViews = ReactState.useMemo8(() =>
    items
    ->Array.mapWithIndex((item, index) =>
      <TabBarItem
        key={Int.toString(index)}
        index
        ?testID
        dragProgress
        item
        unread=?{unread->Option.flatMap(values => values->Array.get(index))}
        onPressItem
        onItemLayout
        onTextLayout
        align
      />
    )
    ->React.array
  , (align, dragProgress, items, onItemLayout, onPressItem, onTextLayout, testID, unread))
  <Layout.CenterView
    ?testID
    style={Style.Array([
      conditional(!(transparent->Option.getOr(false)), Style.Object(theme.atoms.bg)),
      Ui.flexRow,
    ])}
    accessibilityRole=#tablist
  >
    <BlockDrawerGesture>
      <Reanimated.TabScroll
        testID={testID->Option.getOr("undefined") ++ "-selector"}
        horizontal=true
        showsHorizontalScrollIndicator=false
        ref=scrollElRef
        contentContainerStyle=styles.contentContainer
        onLayout={e => containerSize->Reanimated.set(e.nativeEvent["layout"].width)}
        onScrollBeginDrag={() => syncScrollState->Reanimated.set(#unsynced)}
        onScroll={e => scrollX->Reanimated.set(Math.round(e.nativeEvent.contentOffset.x))}
      >
        <Reanimated.View
          onLayout={e => contentSize->Reanimated.set(e.nativeEvent.layout.width)}
          style={Style.Array([styles.items, conditional(align === #center, styles.itemsCentered)])}
        >
          {itemViews}
          <Reanimated.View
            style={Style.Array([
              indicatorStyle,
              style(
                dict{
                  "position": value("absolute"),
                  "left": value(0),
                  "bottom": value(0),
                  "right": value(0),
                  "borderBottomWidth": value(2),
                  "borderColor": value(theme.palette.primary_500),
                },
              ),
            ])}
          />
        </Reanimated.View>
      </Reanimated.TabScroll>
    </BlockDrawerGesture>
    <NativeView
      style={Style.Array([Style.Object(theme.atoms.bg_contrast_100), styles.outerBottomBorder])}
    />
  </Layout.CenterView>
}

let \"TabBar" = make
