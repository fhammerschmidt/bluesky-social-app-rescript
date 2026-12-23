module U = InterestTabsUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

let tab = React.component((props: U.tabProps) => {
  let {onSelectTab, interest, active, index, interestsDisplayName, onLayout} = props
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let label = active
    ? l(
        Lingui.msg({
          message: `"${interestsDisplayName}" category (active)`,
          comment: "Accessibility label for a category (e.g. Art, Video Games, Sports, etc.) that shows suggested accounts for the user to follow. The tab is currently selected.",
        }),
      )
    : l(
        Lingui.msg({
          message: `Select "${interestsDisplayName}" category`,
          comment: "Accessibility label for a category (e.g. Art, Video Games, Sports, etc.) that shows suggested accounts for the user to follow. The tab is not currently active and can be selected.",
        }),
      )
  <View.DetailedLayout
    key=interest onLayout={e => onLayout(index, e.nativeEvent.layout.x, e.nativeEvent.layout.width)}
  >
    <U.TabButton
      label
      onPress={() => onSelectTab(index)}
      style={Ui.web(Style.Object(dict{"outline": V.toUnknown("none")}))}
    >
      {({hovered, pressed, focused}) =>
        <View
          style={Style.Array([
            Ui.roundedFull,
            U.pxLg,
            Ui.pySm,
            Ui.border,
            active || hovered || pressed
              ? Style.Array([Style.Object(t.atoms.bg_contrast_25), t.atoms->U.borderContrastMedium])
              : focused
              ? Style.Object(
                dict{
                  "borderColor": V.toUnknown(t.palette.primary_300),
                  "backgroundColor": V.toUnknown(t.palette->U.primary25),
                },
              )
              : Style.Array([Style.Object(t.atoms.bg), Style.Object(t.atoms.border_contrast_low)]),
          ])}
        >
          <Ui.Text
            style={Style.Array([
              Ui.fontMedium,
              Style.Object(
                active || hovered || pressed ? t.atoms.text : t.atoms.text_contrast_medium,
              ),
            ])}
          >
            {React.string(interestsDisplayName)}
          </Ui.Text>
        </View>}
    </U.TabButton>
  </View.DetailedLayout>
})

type direction = [#left | #right]

let \"InterestTabs" = React.component((props: U.props) => {
  let {
    onSelectTab,
    interests,
    selectedInterest,
    interestsDisplayNames,
    ?disabled,
    ?tabComponent,
    ?contentContainerStyle,
    ?gutterWidth,
  } = props
  let disabled = disabled->Option.getOr(false)
  let tabComponent = tabComponent->Option.getOr(tab)
  let gutterWidth = switch gutterWidth {
  | Some(gutterWidth) => gutterWidth
  | None => U.spaceLg
  }
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let listRef = React.useRef(Nullable.null)
  let (totalWidth, setTotalWidth) = Bindings.ReactState.useFloatState(0.)
  let (scrollX, setScrollX) = Bindings.ReactState.useFloatState(0.)
  let (contentWidth, setContentWidth) = Bindings.ReactState.useFloatState(0.)
  let pendingTabOffsets = React.useRef([])
  let (tabOffsets, setTabOffsets) = Bindings.ReactState.useArrayState([])

  let scrollIntoViewIfNeeded = index =>
    switch tabOffsets->Array.getUnsafe(index) {
    | Some(btnLayout) =>
      listRef.current
      ->Nullable.toOption
      ->Option.forEach(list =>
        list->View.scrollToX({
          x: btnLayout.U.x -. (totalWidth /. 2. -. btnLayout.width /. 2.),
          animated: true,
        })
      )
    | None => ()
    }
  let onInitialLayout = U.useNonReactiveCallback(() =>
    scrollIntoViewIfNeeded(interests->Array.indexOf(selectedInterest))
  )
  React.useEffect2(() => {
    onInitialLayout()
    None
  }, (tabOffsets, onInitialLayout))

  let handleSelectTab = index => {
    onSelectTab(interests->Array.getUnsafe(index))
    scrollIntoViewIfNeeded(index)
  }
  let handleTabLayout = (index, x, width) =>
    if tabOffsets->Array.length === 0 {
      pendingTabOffsets.current->U.setOffset(index, {x, width})

      // Native sparse-array filter skips the not-yet-measured indices.
      if (
        pendingTabOffsets.current->Array.filter(Option.isSome)->Array.length ===
          interests->Array.length
      ) {
        setTabOffsets(pendingTabOffsets.current)
      }
    }

  let canScrollLeft = scrollX > 0.
  let canScrollRight = Math.ceil(scrollX) < contentWidth -. totalWidth
  let cleanupRef = React.useRef(Nullable.null)
  let isContinuouslyScrollingRef = React.useRef(false)

  let scrollLeft = () =>
    if !isContinuouslyScrollingRef.current && canScrollLeft {
      listRef.current
      ->Nullable.toOption
      ->Option.forEach(list =>
        list->View.scrollToX({x: Math.max(0., scrollX -. 200.), animated: true})
      )
    }
  let scrollRight = () =>
    if !isContinuouslyScrollingRef.current && canScrollRight {
      listRef.current
      ->Nullable.toOption
      ->Option.forEach(list =>
        list->View.scrollToX({
          x: Math.min(contentWidth -. totalWidth, scrollX +. 200.),
          animated: true,
        })
      )
    }

  let startContinuousScroll = (direction: direction) => {
    cleanupRef.current->Nullable.toOption->Option.forEach(cleanup => cleanup())
    let holdTimeout = ref(None)
    let animationFrame = ref(None)
    let isActive = ref(true)
    isContinuouslyScrollingRef.current = false

    let cleanup = () => {
      isActive := false
      switch holdTimeout.contents {
      | Some(id) if V.isTruthy(id) => clearTimeout(id)
      | _ => ()
      }
      switch animationFrame.contents {
      | Some(id) if V.isTruthy(id) => View.cancelAnimationFrame(id)
      | _ => ()
      }
      cleanupRef.current = Nullable.null
      // Retain the brief guard after a long hold so onPress won't jump.
      setTimeout(() => isContinuouslyScrollingRef.current = false, 100)->ignore
    }

    cleanupRef.current = Nullable.make(cleanup)
    holdTimeout := Some(setTimeout(() => {
        if isActive.contents {
          isContinuouslyScrollingRef.current = true
          let currentScrollPosition = ref(scrollX)

          let rec scroll = () =>
            if isActive.contents {
              switch listRef.current {
              | Nullable.Value(list) =>
                let scrollAmount = 3.
                let maxScroll = contentWidth -. totalWidth
                let step = switch direction {
                | #left if currentScrollPosition.contents > 0. =>
                  let next = Math.max(0., currentScrollPosition.contents -. scrollAmount)
                  Some((next, next > 0.))
                | #right if currentScrollPosition.contents < maxScroll =>
                  let next = Math.min(maxScroll, currentScrollPosition.contents +. scrollAmount)
                  Some((next, next < maxScroll))
                | _ => None
                }
                switch step {
                | Some((next, canContinue)) =>
                  currentScrollPosition := next
                  list->View.scrollToX({x: next, animated: false})
                  if canContinue && isActive.contents {
                    animationFrame := Some(View.requestAnimationFrame(scroll))
                  }
                | None => ()
                }
              | _ => ()
              }
            }
          scroll()
        }
      }, 500))
  }
  let stopContinuousScroll = () =>
    cleanupRef.current->Nullable.toOption->Option.forEach(cleanup => cleanup())
  React.useEffect0(() => Some(() => stopContinuousScroll()))

  let renderScroller = (direction: direction) => {
    let left = direction === #left
    let bg = t.atoms.bg->Ui.backgroundColor
    let gradient = left
      ? `linear-gradient(to right,  ${bg} 0%, ${bg} 70%, ${ColorGeneration.transparentifyColor(
            bg,
            0.,
          )} 100%)`
      : `linear-gradient(to left, ${bg} 0%, ${bg} 70%, ${ColorGeneration.transparentifyColor(
            bg,
            0.,
          )} 100%)`
    <View
      style={Style.Array([
        Ui.absolute,
        U.top0,
        left ? U.left0 : U.right0,
        U.bottom0,
        Ui.justifyCenter,
        Style.Object(
          left
            ? dict{"paddingLeft": V.toUnknown(gutterWidth)}
            : dict{"paddingRight": V.toUnknown(gutterWidth)},
        ),
        left ? U.prMd : U.plMd,
        Ui.z10,
        Ui.web(Style.Object(dict{"background": V.toUnknown(gradient)})),
      ])}
    >
      <U.ScrollerButton
        label={left
          ? l(Lingui.msg({message: "Scroll left"}))
          : l(Lingui.msg({message: "Scroll right"}))}
        onPress={left ? scrollLeft : scrollRight}
        onPressIn={() => startContinuousScroll(direction)}
        onPressOut=stopContinuousScroll
        color=#secondary
        size=#small
        style={Style.Array([
          Ui.border,
          Style.Object(t.atoms.border_contrast_low),
          Style.Object(t.atoms.bg),
          U.hFull,
          U.aspectSquare,
          Ui.roundedFull,
        ])}
      >
        <U.ButtonIcon
          icon={left
            ? SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"
            : SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"}
        />
      </U.ScrollerButton>
    </View>
  }
  <View style={Style.Array([Ui.relative, Ui.flexRow])}>
    <U.Drawer>
      <U.Scroll
        ref=listRef
        contentContainerStyle={Style.Array([
          Ui.gapSm,
          Style.Object(dict{"paddingHorizontal": V.toUnknown(gutterWidth)}),
          contentContainerStyle->Option.getOr(Style.Undefined),
        ])}
        showsHorizontalScrollIndicator=false
        decelerationRate=#fast
        snapToOffsets={tabOffsets->Array.filter(Option.isSome)->Array.length ===
          interests->Array.length
          ? Some(tabOffsets->Array.map(offset => (offset->Option.getUnsafe).x -. gutterWidth))
          : None}
        onLayout={evt => setTotalWidth(evt.nativeEvent["layout"].width)}
        onContentSizeChange=setContentWidth
        onScroll={evt => setScrollX(evt.nativeEvent.contentOffset.x)}
        scrollEventThrottle=16.
      >
        {interests
        ->Array.mapWithIndex((interest, index) =>
          React.jsxKeyed(
            tabComponent,
            {
              U.onSelectTab: handleSelectTab,
              active: interest === selectedInterest && !disabled,
              index,
              interest,
              interestsDisplayName: U.displayName(interestsDisplayNames, interest),
              onLayout: handleTabLayout,
            },
            ~key=interest,
            (),
          )
        )
        ->React.array}
      </U.Scroll>
    </U.Drawer>
    {U.isWeb && canScrollLeft ? renderScroller(#left) : React.null}
    {U.isWeb && canScrollRight ? renderScroller(#right) : React.null}
  </View>
})

let boostInterests = boosts =>
  (_a, _b) => {
    let indexA = boosts->Nullable.toOption->Option.mapOr(-1, values => values->Array.indexOf(_a))
    let indexB = boosts->Nullable.toOption->Option.mapOr(-1, values => values->Array.indexOf(_b))
    let rankA = indexA === -1 ? Float.Constants.positiveInfinity : indexA->Int.toFloat
    let rankB = indexB === -1 ? Float.Constants.positiveInfinity : indexB->Int.toFloat
    rankA -. rankB
  }
