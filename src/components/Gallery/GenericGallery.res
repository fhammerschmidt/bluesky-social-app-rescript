module Style = Bindings.NativeStyle
module Browser = Bindings.BrowserNavigation
module Ref = Bindings.ReactRef
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Offsets = GalleryOffsets
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isAndroid: bool = "IS_ANDROID"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

module BlockDrawerGesture = {
  type props = {children: React.element}

  @module("#/view/shell/BlockDrawerGesture")
  external make: React.component<props> = "BlockDrawerGesture"
}

type galleryRef = {scrollIntoView: float => unit}
type size = Bindings.NativeEvents.size

type itemFocusProps = {
  focusRef: Ref.callback<unknown>,
  tabIndex: option<int>,
  onFocus: unit => unit,
}

type itemContext = {
  itemKey: string,
  index: float,
  isFocusTarget: bool,
  rovingEnabled: bool,
  stretch: bool,
  onItemLayout: (string, size) => unit,
  registerFocusNode: (string, Nullable.t<unknown>) => unit,
  onItemFocus: float => unit,
}

let itemContext: React.Context.t<Null.t<itemContext>> = React.createContext(Null.null)
Bindings.ReactState.setContextDisplayName(itemContext, "GalleryItemContext")

let \"Bleed" = Bleed.\"Bleed"
let useGalleryBleed = Bleed.useGalleryBleed
let \"PageDots" = PageDots.\"PageDots"
let \"ITEM_GAP" = Offsets.\"ITEM_GAP"
let useGalleryContext = GalleryContext.useGalleryContext

let useItemCursorStyle = () =>
  switch React.useContext(GalleryContext.\"GalleryContext") {
  | Null.Value(context) if context.itemKeys->Array.length > 1 =>
    RescriptUi.web(Style.Object(dict{"cursor": JsValue.toUnknown("inherit")}))
  | _ => Style.Undefined
  }

type rootProps = {
  children?: React.element,
  footer?: React.element,
  label: string,
  testID?: string,
  ref?: Ref.t<galleryRef>,
  stretch?: bool,
  snapToItems?: bool,
  onIndexChange?: (float, float) => unit,
}

@get @return(nullable)
external onIndexChangeValue: rootProps => option<(float, float) => unit> = "onIndexChange"

type contentDims = {x: float, width: float, bleedWidth: float}

/** A horizontal strip of arbitrary slides, measured by key across reordering. */
let \"Root" = React.component((props: rootProps) => {
  let children = props.children
  let footer = props.footer
  let label = props.label
  let testID = props.testID
  let externalRef = props.ref
  let onIndexChange = onIndexChangeValue(props)
  let stretch = props.stretch->Option.getOr(false)
  let snapToItems = props.snapToItems->Option.getOr(false)
  let l = Lingui.useLingui().translate
  let {screenReaderEnabled, reduceMotionEnabled} = RescriptUi.useA11y()

  let slides = Bindings.ReactElements.flattenChildren(children)->Array.filter(React.isValidElement)
  let keys = slides->Array.map(slide => JsValue.toString(Bindings.ReactElements.key(slide)))
  let keysSignature = keys->Array.join("\u0000")
  let itemCount = keys->Array.length->Int.toFloat

  let (sizes, setSizes) = React.useState((): Map.t<string, size> => Map.make())
  let (focusIndex, setFocusIndex) = Bindings.ReactState.useFloatState(0.)
  let (viewportWidth, setViewportWidth) = Bindings.ReactState.useFloatState(0.)
  let (pageIndex, setPageIndex) = Bindings.ReactState.useFloatState(0.)

  let scrollRef = React.useRef(Nullable.null)
  let itemWidthsRef = React.useRef(Map.make())
  let focusNodesRef = React.useRef(Map.make())
  let currentIndexRef = React.useRef(0.)
  let scrollOffsetRef = React.useRef(0.)
  let userScrollingRef = React.useRef(false)
  let {bleedRef} = useGalleryBleed()
  let contentRef = React.useRef(Nullable.null)
  let (contentDims, setContentDims) = React.useState(() => None)
  // Layout-relative measurement remains valid for offscreen or transformed content.
  let measure = useNonReactiveCallback(() => {
    switch (contentRef.current->Nullable.toOption, bleedRef.current->Nullable.toOption) {
    | (Some(content), Some(bleed)) =>
      Bindings.NativeView.measureLayoutWithFailure(
        content,
        bleed,
        (x, _, w, _) => {
          Bindings.NativeView.measureLayoutWithFailure(
            bleed,
            bleed,
            (_, _, bleedWidth, _) => {
              setContentDims(
                prev =>
                  switch prev {
                  | Some(prevDims)
                    if prevDims.x === x &&
                    prevDims.width === w &&
                    prevDims.bleedWidth === bleedWidth => prev
                  | _ => Some({x, width: w, bleedWidth})
                  },
              )
            },
            () => (),
          )
        },
        () => (),
      )
    | _ => ()
    }
  })
  let bleedWidth = contentDims->Option.mapOr(0., dims => dims.bleedWidth)
  let isBleeding = bleedWidth > 0.
  let insetLeft = isBleeding ? contentDims->Option.mapOr(0., dims => dims.x) : 0.
  let insetRight = isBleeding
    ? Math.max(0., bleedWidth - insetLeft - contentDims->Option.mapOr(0., dims => dims.width))
    : 0.

  let itemWidths = Map.make()
  let maxHeight = ref(0.)
  keys->Array.forEachWithIndex((key, index) => {
    let size = sizes->Bindings.JsMap.getOptional(key)
    itemWidths->Map.set(Int.toFloat(index), size->Option.mapOr(0., size => size.width))->ignore
    maxHeight := Math.max(maxHeight.contents, size->Option.mapOr(0., size => size.height))
  })
  React.useLayoutEffectOnEveryRender(() => {
    itemWidthsRef.current = itemWidths
    None
  })

  let nativeSnapping = snapToItems && !isWeb
  let snapToOffsets = if nativeSnapping {
    let offsets = [0.]
    if viewportWidth > 0. && keys->Array.every(key => sizes->Map.has(key)) {
      let maxOffset = Offsets.getMaxOffset(itemWidths, itemCount, viewportWidth)
      for index in 1 to keys->Array.length - 1 {
        let offset = Math.min(Offsets.getOffsetForIndex(itemWidths, Int.toFloat(index)), maxOffset)
        if Some(offset) !== offsets->Bindings.JsArray.at(-1) {
          offsets->Array.push(offset)
        }
      }
    }
    Some(offsets)
  } else if isAndroid {
    Some([0.])
  } else {
    None
  }

  let getScrollNode = () => GalleryNavigationTypes.node(scrollRef)->Nullable.toOption
  let getScrollLeft = () => getScrollNode()->Option.flatMap(Browser.scrollLeftOptional)
  let scrollTo = useNonReactiveCallback((options: GalleryNavigationTypes.scrollOptions) =>
    switch scrollRef.current->Nullable.toOption {
    | Some(handle) =>
      handle->Browser.scrollTo({x: options.offset, animated: options.animated->Option.getOr(false)})
    | None => ()
    }
  )
  let updatePageForOffset = useNonReactiveCallback(offset =>
    setPageIndex(Offsets.getIndexForOffset(itemWidthsRef.current, offset, itemCount))
  )
  let syncIndex = useNonReactiveCallback(index => currentIndexRef.current = index)
  let setCurrentIndex = useNonReactiveCallback(index => {
    let prev = currentIndexRef.current
    if prev !== index {
      syncIndex(index)
      onIndexChange->Option.forEach(callback => callback(index, prev))
    }
  })

  React.useEffect1(() => {
    let present = (keysSignature === "" ? [] : keysSignature->String.split("\u0000"))->Set.fromArray
    setSizes(
      prev => {
        let changed = ref(false)
        let next = Map.make()
        prev->Map.forEachWithKey(
          (size, key) => {
            if present->Set.has(key) {
              next->Map.set(key, size)->ignore
            } else {
              changed := true
            }
          },
        )
        changed.contents ? next : prev
      },
    )
    focusNodesRef.current->Map.forEachWithKey(
      (_, key) => {
        if !(present->Set.has(key)) {
          focusNodesRef.current->Map.delete(key)->ignore
        }
      },
    )
    None
  }, [keysSignature])

  let validIndex = index => JsValue.isInteger(index) && index >= 0. && index < itemCount
  let scrollIntoView = useNonReactiveCallback(index => {
    if validIndex(index) {
      let current = isWeb ? getScrollLeft()->Option.getOr(0.) : scrollOffsetRef.current
      let next = Offsets.getRevealOffset({
        itemWidths: itemWidthsRef.current,
        itemCount,
        index,
        viewportWidth,
        currentOffset: current,
      })
      if next !== current {
        if !isWeb {
          syncIndex(Offsets.getIndexForOffset(itemWidthsRef.current, next, itemCount))
        }
        scrollTo({offset: next})
      }
    }
  })
  Bindings.ReactState.useImperativeHandleRef(
    externalRef,
    () => {scrollIntoView: scrollIntoView},
    [scrollIntoView],
  )

  let onSettle = useNonReactiveCallback(index => {
    setCurrentIndex(index)
    updatePageForOffset(
      switch getScrollLeft() {
      | Some(offset) => offset
      | None => scrollOffsetRef.current
      },
    )
    if isWeb {
      setFocusIndex(index)
      let node =
        focusNodesRef.current->Bindings.JsMap.getOptional(
          keys->Bindings.JsArray.getNumberIndex(index),
        )
      let active = Browser.activeElement
      let scrollNode = getScrollNode()
      let focusIsFree = switch active->Nullable.toOption {
      | None => true
      | Some(activeNode) =>
        activeNode === Browser.body ||
          scrollNode->Option.mapOr(false, scrollNode => scrollNode->Browser.contains(active))
      }
      if focusIsFree {
        node->Option.forEach(
          node =>
            Browser.focusValue(node)->Option.forEach(
              focus => Browser.applyFocus(focus, node, [{preventScroll: true}]),
            ),
        )
      }
    }
  })
  let onItemFocus = useNonReactiveCallback(index => {
    if isWeb {
      syncIndex(index)
      setFocusIndex(index)
    }
  })
  let onItemLayout = useNonReactiveCallback((key, size: size) => {
    setSizes(
      prev =>
        switch prev->Bindings.JsMap.getOptional(key) {
        | Some(existing) if existing.width === size.width && existing.height === size.height => prev
        | _ =>
          let next = prev->Map.asIterable->Map.fromIterable
          next->Map.set(key, size)->ignore
          next
        },
    )
  })
  let registerFocusNode = useNonReactiveCallback((key, node) =>
    switch node->Nullable.toOption {
    | Some(node) if JsValue.isTruthy(node) => focusNodesRef.current->Map.set(key, node)->ignore
    | _ => focusNodesRef.current->Map.delete(key)->ignore
    }
  )
  let navigationArgs: GalleryNavigationTypes.navigationArgs = {
    scrollRef,
    itemWidthsRef,
    currentIndexRef,
    scrollTo,
    onSettle,
    itemCount,
    resetKey: keysSignature,
  }
  let cancelKeyboardNavigation = UseKeyboardHandlers.useKeyboardHandlers(navigationArgs)
  let cancelPointerNavigation = UsePointerHandlers.usePointerHandlers(navigationArgs)
  let stopScrollNavigation = UseScrollNavigation.useScrollNavigation({
    scrollRef,
    itemWidthsRef,
    currentIndexRef,
    itemCount,
    resetKey: keysSignature,
    onNavigate: setCurrentIndex,
  })
  let revealIndex = index => {
    if validIndex(index) {
      cancelKeyboardNavigation()
      cancelPointerNavigation()
      stopScrollNavigation()
      let current = getScrollLeft()->Option.getOr(0.)
      let next = Math.min(
        Offsets.getOffsetForIndex(itemWidthsRef.current, index),
        Offsets.getMaxOffset(itemWidthsRef.current, itemCount, viewportWidth),
      )
      let isAligned = Math.abs(next - current) < 1.
      scrollTo({offset: next, animated: !isAligned && !reduceMotionEnabled})
      if !isAligned {
        setCurrentIndex(index)
        setFocusIndex(index)
      }
    }
  }
  let onScrollOffset = (offsetX, isUserScroll) => {
    scrollOffsetRef.current = offsetX
    let index = Offsets.getIndexForOffset(itemWidthsRef.current, offsetX, itemCount)
    setPageIndex(index)
    if isUserScroll {
      setCurrentIndex(index)
    } else {
      syncIndex(index)
    }
  }
  let onScroll = (event: Bindings.NativeEvents.scrollEvent) => {
    let offset = event.nativeEvent.contentOffset.x
    if isWeb {
      scrollOffsetRef.current = offset
      updatePageForOffset(offset)
    } else {
      onScrollOffset(offset, userScrollingRef.current)
    }
  }
  let onScrollEnd = (event: Bindings.NativeEvents.scrollEvent) => {
    if !isWeb {
      onScrollOffset(event.nativeEvent.contentOffset.x, true)
    }
    userScrollingRef.current = false
  }
  let activeFocusIndex = Math.min(focusIndex, Math.max(0., itemCount - 1.))
  let endIndex = Offsets.getIndexForOffset(
    itemWidths,
    Offsets.getMaxOffset(itemWidths, itemCount, viewportWidth),
    itemCount,
  )
  let rovingEnabled = isWeb && !screenReaderEnabled
  let galleryContext: GalleryContext.context = {
    label,
    itemKeys: keys,
    activeIndex: pageIndex,
    endIndex,
    revealIndex,
  }
  let provider = GalleryContext.\"GalleryContext"->React.Context.provider
  let itemProvider = itemContext->React.Context.provider
  React.jsx(
    provider,
    {
      value: Null.Value(galleryContext),
      children: <Bindings.NativeView.Styled style=RescriptUi.wFull>
        <Bindings.NativeView.GalleryContent
          ref=contentRef
          testID
          style={Style.Array([
            RescriptUi.wFull,
            Style.Object(
              dict{
                "height": JsValue.toUnknown(
                  !stretch && maxHeight.contents > 0. ? Some(maxHeight.contents) : None,
                ),
                "overflow": JsValue.toUnknown("visible"),
              },
            ),
          ])}
          onLayout={event => {
            setViewportWidth(event.nativeEvent["layout"].width)
            measure()
          }}
        >
          <BlockDrawerGesture>
            <Bindings.NativeView.GalleryScroll
              ref=scrollRef
              role=#group
              ariaRoleDescription={l(Lingui.msg({message: "carousel"}))}
              ariaLabel=label
              horizontal=true
              pagingEnabled=false
              overScrollMode=#auto
              snapToOffsets
              snapToEnd=nativeSnapping
              decelerationRate={nativeSnapping ? Some(#fast) : None}
              showsHorizontalScrollIndicator=false
              directionalLockEnabled=true
              nestedScrollEnabled=true
              alwaysBounceVertical=false
              scrollEventThrottle=16.
              onScroll
              onScrollBeginDrag={() => userScrollingRef.current = true}
              onScrollEndDrag=onScrollEnd
              onMomentumScrollBegin={() => userScrollingRef.current = true}
              onMomentumScrollEnd=onScrollEnd
              style={Style.Array([
                Style.Object(dict{"flexGrow": JsValue.toUnknown(0)}),
                isBleeding
                  ? Style.Object(
                      dict{
                        "width": JsValue.toUnknown(bleedWidth),
                        "marginLeft": JsValue.toUnknown(-insetLeft),
                      },
                    )
                  : Style.False,
                RescriptUi.web(
                  Style.Object(dict{"overscrollBehaviorX": JsValue.toUnknown("contain")}),
                ),
              ])}
              contentContainerStyle={Style.Array([
                stretch ? RescriptUi.alignStretch : RescriptUi.alignStart,
                Style.Object(
                  dict{
                    "gap": JsValue.toUnknown(Offsets.\"ITEM_GAP"),
                    "paddingLeft": JsValue.toUnknown(insetLeft),
                    "paddingRight": JsValue.toUnknown(insetRight),
                  },
                ),
              ])}
            >
              {React.array(
                slides->Bindings.JsArray.mapWithIndex((slide, index) => {
                  let itemKey = keys->Array.getUnsafe(index)
                  React.jsxKeyed(
                    itemProvider,
                    {
                      value: Null.Value({
                        itemKey,
                        index: Int.toFloat(index),
                        isFocusTarget: Int.toFloat(index) === activeFocusIndex,
                        rovingEnabled,
                        stretch,
                        onItemLayout,
                        registerFocusNode,
                        onItemFocus,
                      }),
                      children: slide,
                    },
                    ~key=itemKey,
                    (),
                  )
                }),
              )}
            </Bindings.NativeView.GalleryScroll>
          </BlockDrawerGesture>
        </Bindings.NativeView.GalleryContent>
        {footer->Option.getOr(Bindings.ReactElements.undefined)}
      </Bindings.NativeView.Styled>,
    },
  )
})

type itemProps = {
  children: Bindings.ReactElements.RenderChild.t<itemFocusProps>,
  label?: string,
  testID?: string,
}

let \"Item" = React.component((props: itemProps) => {
  let children = props.children
  let label = props.label
  let testID = props.testID
  let l = Lingui.useLingui().translate
  let ctx = switch React.useContext(itemContext) {
  | Null.Value(ctx) => ctx
  | Null => JsError.throwWithMessage("Gallery.Item must be rendered inside Gallery.Root")
  }
  let {
    itemKey,
    index,
    isFocusTarget,
    rovingEnabled,
    stretch,
    onItemLayout,
    registerFocusNode,
    onItemFocus,
  } = ctx
  let tabIndex = rovingEnabled ? Some(isFocusTarget ? 0 : -1) : None
  let focusRef = node => {
    registerFocusNode(itemKey, node)
    Some(() => registerFocusNode(itemKey, Nullable.null))
  }
  let onFocus = () => onItemFocus(index)
  let renderFocusTarget = Bindings.ReactElements.RenderChild.isRenderer(children)
  let common: Bindings.NativeView.GallerySlide.props = {
    testID,
    collapsable: false,
    role: #group,
    ariaRoleDescription: l(Lingui.msg({message: "slide"})),
    ariaLabel: label,
    style: Style.Array([
      RescriptUi.flexShrink0,
      stretch ? RescriptUi.selfStretch : RescriptUi.selfStart,
    ]),
    onLayout: event => {
      let {width, height} = event.nativeEvent["layout"]
      onItemLayout(itemKey, {width, height})
    },
    children: Bindings.ReactElements.RenderChild.render(children, {focusRef, tabIndex, onFocus}),
  }
  let {collapsable, role, ariaRoleDescription, ariaLabel, style, onLayout, children} = common
  if renderFocusTarget {
    React.jsx(Bindings.NativeView.GallerySlide.make, common)
  } else if isWeb {
    React.jsx(
      Bindings.NativeView.GallerySlide.webFocusable,
      {
        testID,
        collapsable,
        role,
        ariaRoleDescription,
        ariaLabel,
        ref: focusRef,
        tabIndex,
        onFocus,
        style,
        onLayout,
        children,
      },
    )
  } else {
    React.jsx(
      Bindings.NativeView.GallerySlide.focusable,
      {
        testID,
        collapsable,
        role,
        ariaRoleDescription,
        ariaLabel,
        ref: focusRef,
        tabIndex,
        style,
        onLayout,
        children,
      },
    )
  }
})
