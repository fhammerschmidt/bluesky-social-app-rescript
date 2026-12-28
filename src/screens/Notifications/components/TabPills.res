module Style = NativeStyle
module Ui = RescriptUi

type tabItem = {key: string, label: string}
type pillLayout = {x: float, y: float, width: float, height: float}
type edgeMask = {left: bool, right: bool, width: float}

let getEdgeMask = ({left, right, width}: edgeMask) => {
  if !left && !right {
    None
  } else {
    let solid = Float.toString(width * 0.7)
    let width = Float.toString(width)
    let start = left ? `transparent 0px, transparent ${solid}px, black ${width}px` : "black 0px"
    let end_ = right
      ? `black calc(100% - ${width}px), transparent calc(100% - ${solid}px), transparent 100%`
      : "black 100%"
    Some(`linear-gradient(to right, ${start}, ${end_})`)
  }
}

let hasSize = (rect: NativeView.rectEdges) => rect.width > 0.0 && rect.height > 0.0

let areLayoutsEqual = (a: array<pillLayout>, b: array<pillLayout>) => {
  if Array.length(a) !== Array.length(b) {
    false
  } else {
    let equal = ref(true)
    for i in 0 to Array.length(a) - 1 {
      let x = a[i]->Option.getOrThrow
      let y = b[i]->Option.getOrThrow
      if x.x !== y.x || x.y !== y.y || x.width !== y.width || x.height !== y.height {
        equal := false
        break
      }
    }
    equal.contents
  }
}

module PillLabel = {
  @react.component
  let make = (
    ~label,
    ~index: float,
    ~lastIndex: float,
    ~dragProgress,
    ~activeColor,
    ~inactiveColor,
  ) => {
    let {fonts, flags} = Ui.useAlf()
    let textStyle = Ui.normalizeTextStyles(
      Style.Array([Ui.textSm, Ui.leadingSnug, Ui.fontMedium]),
      {fontScale: fonts.scaleMultiplier, fontFamily: fonts.family, flags},
    )
    let interpolateColor = Reanimated.interpolateRgbValue
    let colorStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
      let progress = Math.min(Math.max(Reanimated.get(dragProgress), 0.0), lastIndex)
      Style.Object(
        dict{
          "color": JsValue.toUnknown(
            interpolateColor(
              Math.abs(progress - index),
              [0.0, 1.0],
              [activeColor, inactiveColor],
              #RGB,
              {gamma: 1.0},
            ),
          ),
        },
      )
    })
    <Reanimated.StyledText style={Style.Array([Style.Object(textStyle), colorStyle])}>
      {React.string(label)}
    </Reanimated.StyledText>
  }
}

module PillIndicator = {
  @react.component
  let make = (~layouts: array<pillLayout>, ~dragProgress, ~backgroundColor, ~borderColor) => {
    let first = layouts[0]->Option.getOrThrow
    let height = first.height
    let radius = height / 2.0
    let middleWidth = Array.reduce(layouts, 1.0, (width, layout) =>
      Math.max(width, layout.width - height)
    )
    let capWidth = NativeApi.roundToNearestPixel(radius + 1.0)
    let (inputRange, xOutputRange, widthOutputRange) = React.useMemo1(
      () => (
        Array.mapWithIndex(layouts, (_, index) => Int.toFloat(index)),
        Array.map(layouts, layout => layout.x),
        Array.map(layouts, layout => layout.width),
      ),
      [layouts],
    )
    let interpolate = Reanimated.interpolateClampedValue
    let geometry = Reanimated.useDerivedValue(@directive("'worklet'") () => {
      let progress = Reanimated.get(dragProgress)
      {
        "x": interpolate(progress, inputRange, xOutputRange, #clamp),
        "width": interpolate(progress, inputRange, widthOutputRange, #clamp),
      }
    })
    let containerStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{"transform": JsValue.toUnknown([{"translateX": Reanimated.getDerived(geometry)["x"]}])},
    ))
    let middleStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "transform": JsValue.toUnknown([
          {
            "scaleX": Math.max(0.01, Reanimated.getDerived(geometry)["width"] - height) /
            middleWidth,
          },
        ]),
      },
    ))
    let rightCapStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "transform": JsValue.toUnknown([
          {"translateX": Reanimated.getDerived(geometry)["width"] - capWidth},
        ]),
      },
    ))
    <Reanimated.View
      accessible=false
      pointerEvents=#none
      style={Style.Array([
        Ui.absolute,
        Ui.curveContinuous,
        Style.Object(
          dict{
            "zIndex": JsValue.toUnknown(1),
            "top": JsValue.toUnknown(first.y),
            "left": JsValue.toUnknown(0),
            "width": JsValue.toUnknown(capWidth),
            "height": JsValue.toUnknown(height),
          },
        ),
        containerStyle,
      ])}
    >
      <NativeView
        style={Style.Array([
          Ui.curveContinuous,
          Ui.absolute,
          Ui.top0,
          Ui.left0,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(capWidth),
              "height": JsValue.toUnknown(height),
              "backgroundColor": JsValue.toUnknown(backgroundColor),
              "borderColor": JsValue.toUnknown(borderColor),
              "borderTopWidth": JsValue.toUnknown(1),
              "borderBottomWidth": JsValue.toUnknown(1),
              "borderLeftWidth": JsValue.toUnknown(1),
              "borderTopLeftRadius": JsValue.toUnknown(radius),
              "borderBottomLeftRadius": JsValue.toUnknown(radius),
            },
          ),
        ])}
      />
      <Reanimated.View
        style={Style.Array([
          Ui.curveContinuous,
          Ui.absolute,
          Ui.top0,
          Style.Object(
            dict{
              "left": JsValue.toUnknown(radius),
              "width": JsValue.toUnknown(middleWidth),
              "height": JsValue.toUnknown(height),
              "transformOrigin": JsValue.toUnknown("left center"),
              "backgroundColor": JsValue.toUnknown(backgroundColor),
              "borderColor": JsValue.toUnknown(borderColor),
              "borderTopWidth": JsValue.toUnknown(1),
              "borderBottomWidth": JsValue.toUnknown(1),
            },
          ),
          middleStyle,
        ])}
      />
      <Reanimated.View
        style={Style.Array([
          Ui.curveContinuous,
          Ui.absolute,
          Ui.top0,
          Ui.left0,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(capWidth),
              "height": JsValue.toUnknown(height),
              "backgroundColor": JsValue.toUnknown(backgroundColor),
              "borderColor": JsValue.toUnknown(borderColor),
              "borderTopWidth": JsValue.toUnknown(1),
              "borderBottomWidth": JsValue.toUnknown(1),
              "borderRightWidth": JsValue.toUnknown(1),
              "borderTopRightRadius": JsValue.toUnknown(radius),
              "borderBottomRightRadius": JsValue.toUnknown(radius),
            },
          ),
          rightCapStyle,
        ])}
      />
    </Reanimated.View>
  }
}

module TabPill = {
  @react.component
  let make = (
    ~elementRef,
    ~tab: tabItem,
    ~active,
    ~index,
    ~onLayout,
    ~onSelectTab,
    ~getAccessibilityHint,
  ) => {
    let {translate} = Lingui.useLingui()
    <NativeView.CallbackLayout ref=elementRef onLayout>
      <NativePressable.Tab
        accessibilityLabel={active
          ? translate(Lingui.msgTag`${Lingui.Text(tab.label)} tab, selected`)
          : translate(Lingui.msgTag`Select ${Lingui.Text(tab.label)} tab`)}
        accessibilityHint={switch getAccessibilityHint {
        | Some(getHint) => getHint(tab)
        | _ => translate(Lingui.msgTag`Shows ${Lingui.Text(tab.label)} notifications`)
        }}
        accessibilityRole=#tab
        accessibilityState={NativeEvents.selected: active}
        onPress={() => onSelectTab(index)}
        style={Style.Array([Ui.roundedFull, Ui.curveContinuous])}
      >
        <NativeView
          style={Style.Array([
            Ui.roundedFull,
            Ui.curveContinuous,
            Ui.pxLg,
            Style.Object(dict{"paddingVertical": JsValue.toUnknown(6)}),
            Ui.bgTransparent,
            Style.Object(
              dict{
                "borderWidth": JsValue.toUnknown(1),
                "borderColor": JsValue.toUnknown("transparent"),
              },
            ),
          ])}
        >
          <Ui.Text
            accessible=false
            style={Style.Array([
              Ui.fontMedium,
              Style.Object(dict{"opacity": JsValue.toUnknown(0)}),
            ])}
          >
            {React.string(tab.label)}
          </Ui.Text>
        </NativeView>
      </NativePressable.Tab>
    </NativeView.CallbackLayout>
  }
}

module PillScroll = {
  type props = {
    ref: React.ref<Nullable.t<NativeView.scrollView>>,
    onLayout: unit => unit,
    style: Style.t,
    showsHorizontalScrollIndicator: bool,
    decelerationRate: [#fast],
    snapToOffsets: option<array<float>>,
    onScroll: option<NativeEvents.scrollEvent => unit>,
    scrollEventThrottle: option<float>,
    children: React.element,
  }

  @module("#/view/com/pager/DraggableScrollView")
  external make: React.component<props> = "DraggableScrollView"
}

type direction = Left | Right

module ScrollButton = {
  @react.component
  let make = (
    ~direction,
    ~pillTop: float,
    ~gutterWidth: float,
    ~pillHeight: float,
    ~onPress,
    ~onPressIn,
    ~onPressOut,
  ) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let (side, padding, oppositePadding, label, icon) = switch direction {
    | Left => (
        Ui.left0,
        Style.Object(dict{"paddingLeft": JsValue.toUnknown(gutterWidth)}),
        Ui.prMd,
        translate(Lingui.msgTag`Scroll left`),
        SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded",
      )
    | Right => (
        Ui.right0,
        Style.Object(dict{"paddingRight": JsValue.toUnknown(gutterWidth)}),
        Ui.plMd,
        translate(Lingui.msgTag`Scroll right`),
        SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded",
      )
    }
    <NativeView
      style={Style.Array([
        Ui.absolute,
        side,
        Style.Object(dict{"top": JsValue.toUnknown(pillTop)}),
        padding,
        oppositePadding,
        Ui.z10,
      ])}
    >
      <InterestTabsUi.ScrollerButton
        label
        onPress
        onPressIn
        onPressOut
        color=#secondary
        size=#small
        style={Style.Array([
          Ui.border,
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(theme.atoms.bg),
          Ui.roundedFull,
          Ui.curveContinuous,
          Style.Object(
            dict{"height": JsValue.toUnknown(pillHeight), "width": JsValue.toUnknown(pillHeight)},
          ),
        ])}
      >
        <InterestTabsUi.ButtonIcon icon />
      </InterestTabsUi.ScrollerButton>
    </NativeView>
  }
}

type props = {
  tabs: array<tabItem>,
  selectedTab: string,
  dragProgress: Reanimated.sharedValue<float>,
  onSelectTab: string => unit,
  contentContainerStyle?: Style.t,
  gutterWidth?: float,
  getAccessibilityHint?: tabItem => string,
}

@react.componentWithProps
let make = (
  {
    tabs,
    selectedTab,
    dragProgress,
    onSelectTab,
    ?contentContainerStyle,
    ?gutterWidth,
    ?getAccessibilityHint,
  }: props,
) => {
  let theme = Ui.useTheme()
  let gutterWidth = gutterWidth->Option.getOr(Ui.spaceLg)
  let {width: windowWidth} = NativeDimensions.useWindowDimensions()
  let listRef: React.ref<Nullable.t<NativeView.scrollView>> = React.useRef(Nullable.null)
  let (totalWidth, setTotalWidth) = ReactState.useFloatState(0.0)
  let (scrollX, setScrollX) = ReactState.useFloatState(0.0)
  let (contentWidth, setContentWidth) = ReactState.useFloatState(0.0)
  let (tabOffsets, setTabOffsets) = React.useState((): array<pillLayout> => [])
  let contentRef: React.ref<Nullable.t<NativeView.node>> = React.useRef(Nullable.null)
  let tabRefs = React.useRef(([]: array<Null.t<NativeView.node>>))
  let didMeasure = React.useRef(false)
  let tabLayoutKey = Array.map(tabs, tab => tab.key ++ ":" ++ tab.label)->Array.join("|")
  let tabCount = Array.length(tabs)
  let measure = React.useCallback3(() => {
    switch (listRef.current, contentRef.current) {
    | (Nullable.Value(list), Nullable.Value(content)) =>
      let viewportRect = NativeView.scrollBoundingRect(list)
      let contentRect = NativeView.nodeBoundingRect(content)
      if hasSize(viewportRect) && hasSize(contentRect) {
        let layouts = Array.fromInitializer(~length=tabCount, index => {
          switch tabRefs.current[index] {
          | Some(Null.Value(node)) =>
            let rect = NativeView.nodeBoundingRect(node)
            if hasSize(rect) {
              Some({
                x: rect.left - contentRect.left,
                y: rect.top - contentRect.top,
                width: rect.width,
                height: rect.height,
              })
            } else {
              None
            }
          | _ => None
          }
        })
        let nextLayouts = Array.filterMap(layouts, x => x)
        if Array.length(nextLayouts) === tabCount {
          setTabOffsets(current => areLayoutsEqual(current, nextLayouts) ? current : nextLayouts)
          if AppEnv.isWeb {
            setTotalWidth(viewportRect.width)
            setContentWidth(contentRect.width)
          }
          let selectedIndex = Array.findIndex(tabs, tab => tab.key === selectedTab)
          switch nextLayouts[selectedIndex] {
          | Some(layout) =>
            let centeredOffset = layout.x - (viewportRect.width / 2.0 - layout.width / 2.0)
            let maxOffset = Math.max(0.0, contentRect.width - viewportRect.width)
            switch listRef.current {
            | Nullable.Value(list) =>
              NativeView.scrollToX(
                list,
                {
                  x: Math.min(maxOffset, Math.max(0.0, centeredOffset)),
                  animated: didMeasure.current,
                },
              )
            | _ => ()
            }
          | _ => ()
          }
          didMeasure.current = true
        }
      }
    | _ => ()
    }
  }, (selectedTab, tabCount, tabs))
  React.useLayoutEffect3(() => {
    measure()
    None
  }, (measure, tabLayoutKey, windowWidth))
  let handleSelectTab = index => onSelectTab((tabs[index]->Option.getOrThrow).key)
  let canScrollLeft = scrollX > 0.0
  let canScrollRight = Math.ceil(scrollX) < contentWidth - totalWidth
  let pillTop = tabOffsets[0]->Option.mapOr(0.0, layout => layout.y)
  let pillHeight = tabOffsets[0]->Option.mapOr(0.0, layout => layout.height)
  let edgeMask = getEdgeMask({
    left: canScrollLeft,
    right: canScrollRight,
    width: gutterWidth + pillHeight + Ui.spaceMd,
  })
  let isDark = theme.scheme === #dark
  let indicatorColor = isDark ? Ui.contrast1000(theme.palette) : theme.palette.contrast_50
  let activeLabelColor = Ui.color(isDark ? Ui.textInverted(theme.atoms) : theme.atoms.text)
  let cleanupRef = React.useRef(None)
  let isContinuouslyScrollingRef = React.useRef(false)
  let scrollOnce = direction => {
    if !isContinuouslyScrollingRef.current {
      switch (listRef.current, direction) {
      | (Nullable.Value(list), Left) if canScrollLeft =>
        NativeView.scrollToX(list, {x: Math.max(0.0, scrollX - 200.0), animated: true})
      | (Nullable.Value(list), Right) if canScrollRight =>
        NativeView.scrollToX(
          list,
          {x: Math.min(contentWidth - totalWidth, scrollX + 200.0), animated: true},
        )
      | _ => ()
      }
    }
  }
  let stopContinuousScroll = () => cleanupRef.current->Option.forEach(f => f())
  let startContinuousScroll = direction => {
    stopContinuousScroll()
    let holdTimeout = ref(None)
    let animationFrame = ref(None)
    let isActive = ref(true)
    isContinuouslyScrollingRef.current = false
    let cleanup = () => {
      isActive := false
      holdTimeout.contents->Option.forEach(Timer.clearTimeout)
      animationFrame.contents->Option.forEach(frame =>
        if frame !== 0.0 {
          NativeView.cancelAnimationFrame(frame)
        }
      )
      cleanupRef.current = None
      Timer.setTimeout(() => isContinuouslyScrollingRef.current = false, 100.0)->ignore
    }
    cleanupRef.current = Some(cleanup)
    holdTimeout := Some(Timer.setTimeout(() => {
        if isActive.contents {
          isContinuouslyScrollingRef.current = true
          let currentScrollPosition = ref(scrollX)
          let rec scroll = () => {
            switch listRef.current {
            | Nullable.Value(list) if isActive.contents =>
              let maxScroll = contentWidth - totalWidth
              let next = switch direction {
              | Left if currentScrollPosition.contents > 0.0 =>
                let next = Math.max(0.0, currentScrollPosition.contents - 3.0)
                Some((next, next > 0.0))
              | Right if currentScrollPosition.contents < maxScroll =>
                let next = Math.min(maxScroll, currentScrollPosition.contents + 3.0)
                Some((next, next < maxScroll))
              | _ => None
              }
              switch next {
              | Some((newScrollX, canContinue)) =>
                currentScrollPosition := newScrollX
                NativeView.scrollToX(list, {x: newScrollX, animated: false})
                if canContinue && isActive.contents {
                  animationFrame := Some(NativeView.requestAnimationFrame(scroll))
                }
              | None => ()
              }
            | _ => ()
            }
          }
          scroll()
        }
      }, 500.0))
  }
  React.useEffect0(() => Some(() => cleanupRef.current->Option.forEach(f => f())))
  // Match the actual original production compiler's stable animated children.
  let inactiveAtom = theme.atoms.text_contrast_high
  let indicator = React.useMemo4(
    () =>
      Array.length(tabOffsets) === tabCount
        ? <PillIndicator
            layouts=tabOffsets
            dragProgress
            backgroundColor=indicatorColor
            borderColor=indicatorColor
          />
        : ReactElements.falseNode,
    (tabOffsets, tabCount, dragProgress, indicatorColor),
  )
  let labels = React.useMemo5(() =>
    React.array(
      Array.mapWithIndex(tabOffsets, (layout, index) => {
        let tab = tabs[index]->Option.getOrThrow
        <NativeView.AccessibilityHidden
          key={"label-" ++ tab.key}
          ariaHidden=true
          accessible=false
          accessibilityElementsHidden=true
          importantForAccessibility=#"no-hide-descendants"
          pointerEvents=#none
          style={Style.Array([
            Ui.absolute,
            Ui.alignCenter,
            Ui.justifyCenter,
            Style.Object(
              dict{
                "zIndex": JsValue.toUnknown(3),
                "left": JsValue.toUnknown(layout.x),
                "top": JsValue.toUnknown(layout.y),
                "width": JsValue.toUnknown(layout.width),
                "height": JsValue.toUnknown(layout.height),
              },
            ),
          ])}
        >
          <PillLabel
            label=tab.label
            index={Int.toFloat(index)}
            lastIndex={Int.toFloat(Array.length(tabOffsets) - 1)}
            dragProgress
            activeColor=activeLabelColor
            inactiveColor={Ui.color(inactiveAtom)}
          />
        </NativeView.AccessibilityHidden>
      }),
    )
  , (tabOffsets, tabs, dragProgress, activeLabelColor, inactiveAtom))
  <NativeView.Styled accessibilityRole=#tablist style={Style.Array([Ui.relative, Ui.flexRow])}>
    <InterestTabsUi.Drawer>
      <PillScroll
        ref=listRef
        onLayout=measure
        style={Ui.web(Style.Object(dict{"maskImage": JsValue.toUnknown(edgeMask)}))}
        showsHorizontalScrollIndicator=false
        decelerationRate=#fast
        snapToOffsets={Array.length(tabOffsets) === tabCount
          ? Some(Array.map(tabOffsets, layout => layout.x - gutterWidth))
          : None}
        onScroll={AppEnv.isWeb
          ? Some(event => setScrollX(event.nativeEvent.contentOffset.x))
          : None}
        scrollEventThrottle={AppEnv.isWeb ? Some(16.0) : None}
      >
        <NativeView.RefLayout
          ref=contentRef
          onLayout={_ => measure()}
          style={Style.Array([
            Ui.flexRow,
            Ui.gapSm,
            Style.Object(dict{"paddingHorizontal": JsValue.toUnknown(gutterWidth)}),
            contentContainerStyle->Option.getOr(Style.Undefined),
          ])}
        >
          {React.array(
            Array.mapWithIndex(tabs, (tab, index) =>
              <TabPill
                key=tab.key
                elementRef={element =>
                  JsArray.setAtNumber(tabRefs.current, Int.toFloat(index), element)}
                tab
                index
                onLayout=measure
                active={tab.key === selectedTab}
                onSelectTab=handleSelectTab
                getAccessibilityHint
              />
            ),
          )}
          {React.array(
            Array.mapWithIndex(tabOffsets, (layout, index) =>
              <NativeView
                key={"border-" ++ (tabs[index]->Option.getOrThrow).key}
                accessible=false
                pointerEvents=#none
                style={Style.Array([
                  Ui.absolute,
                  Ui.roundedFull,
                  Ui.curveContinuous,
                  Style.Object(theme.atoms.border_contrast_low),
                  Style.Object(
                    dict{
                      "backgroundColor": JsValue.toUnknown(
                        Ui.alpha(Ui.backgroundColor(theme.atoms.bg), 0.9),
                      ),
                      "zIndex": JsValue.toUnknown(1),
                      "borderWidth": JsValue.toUnknown(1),
                      "left": JsValue.toUnknown(layout.x),
                      "top": JsValue.toUnknown(layout.y),
                      "width": JsValue.toUnknown(layout.width),
                      "height": JsValue.toUnknown(layout.height),
                    },
                  ),
                ])}
              />
            ),
          )}
          {indicator}
          {labels}
        </NativeView.RefLayout>
      </PillScroll>
    </InterestTabsUi.Drawer>
    {AppEnv.isWeb && canScrollLeft
      ? <ScrollButton
          direction=Left
          pillTop
          gutterWidth
          pillHeight
          onPress={() => scrollOnce(Left)}
          onPressIn={() => startContinuousScroll(Left)}
          onPressOut=stopContinuousScroll
        />
      : ReactElements.falseNode}
    {AppEnv.isWeb && canScrollRight
      ? <ScrollButton
          direction=Right
          pillTop
          gutterWidth
          pillHeight
          onPress={() => scrollOnce(Right)}
          onPressIn={() => startContinuousScroll(Right)}
          onPressOut=stopContinuousScroll
        />
      : ReactElements.falseNode}
  </NativeView.Styled>
}

let \"TabPills" = make
