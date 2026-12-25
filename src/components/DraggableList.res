module Style = Bindings.NativeStyle
module Animated = Bindings.Reanimated
module Gesture = Bindings.GestureHandler

type props<'item> = {
  data: array<'item>,
  keyExtractor: 'item => string,
  renderItem: ('item, React.element) => React.element,
  onReorder: array<'item> => unit,
  onDragStart?: unit => unit,
  onDragEnd?: unit => unit,
  itemHeight: float,
  scrollRef?: React.ref<Nullable.t<Animated.scrollView>>,
  scrollOffset?: Animated.sharedValue<float>,
}

type dragState = {slots: dict<float>, activeKey: string, dragStartSlot: float}

let slotsFor = (data, keyExtractor) =>
  data->Array.mapWithIndex((item, i) => (keyExtractor(item), Int.toFloat(i)))->Dict.fromArray

let idle = slots => {slots, activeKey: "", dragStartSlot: -1.}

type itemProps<'item> = {
  item: 'item,
  itemKey: string,
  itemCount: int,
  itemHeight: float,
  state: Animated.sharedValue<dragState>,
  dragY: Animated.sharedValue<float>,
  scrollCompensation: Animated.sharedValue<float>,
  isGestureActive: Animated.sharedValue<bool>,
  measureDone: Animated.sharedValue<bool>,
  renderItem: ('item, React.element) => React.element,
  onCommitReorder: array<string> => unit,
  onDragStart?: unit => unit,
  onDragEnd?: unit => unit,
}

let \"SortableItem" = React.component((
  {
    item,
    itemKey,
    itemCount,
    itemHeight,
    state,
    dragY,
    scrollCompensation,
    isGestureActive,
    measureDone,
    renderItem,
    onCommitReorder,
    ?onDragStart,
    ?onDragEnd,
  }: itemProps<'item>,
) => {
  let theme = RescriptUi.useTheme()
  let {
    dragStart: playDragStartHaptic,
    selection: playSelectionHaptic,
  } = SortablePillsNativeUi.useHaptics()
  let lastHapticSlot = Animated.useSharedValue(-1.)
  let timingFinished = Animated.withTimingFinishedValue
  let timing = Animated.withTimingValue
  let spring = Animated.withPresetSpringValue
  let springConfig = Animated.reanimated3DefaultSpringConfig
  let isIos = SortablePillsNativeUi.isIos
  let finishDrop =
    @directive("'worklet'") (startSlot, newSlot) => {
      if newSlot != startSlot {
        let cur = Animated.get(state)
        let sorted = Bindings.JsArray.newSparse(itemCount)
        for key of Dict.keysToArray(cur.slots)->Array.asIterable {
          Bindings.JsArray.setAtNumber(sorted, Dict.getUnsafe(cur.slots, key), key)
        }
        let movedKey = Bindings.JsArray.getAtNumber(sorted, startSlot)
        Bindings.JsArray.spliceRemoveAt(sorted, startSlot, 1.)->ignore
        Bindings.JsArray.spliceInsertAt(sorted, newSlot, 0., movedKey)->ignore
        let nextSlots = dict{}
        for i in 0 to sorted->Array.length - 1 {
          Dict.set(nextSlots, Array.getUnsafe(sorted, i), Int.toFloat(i))
        }
        state->Animated.set({slots: nextSlots, activeKey: "", dragStartSlot: -1.})
        dragY->Animated.set(0.)
        Animated.scheduleOnRN1(onCommitReorder, sorted)
      } else {
        let s = state->Animated.get
        state->Animated.set({...s, activeKey: "", dragStartSlot: -1.})
        dragY->Animated.set(0.)
        switch onDragEnd {
        | Some(callback) => Animated.scheduleOnRN(callback)
        | None => ()
        }
      }
    }
  let getDropSlot =
    @directive("'worklet'") startSlot => {
      let rawSlot = Math.round((startSlot * itemHeight + Animated.get(dragY)) / itemHeight)
      Math.max(0., Math.min(rawSlot, Int.toFloat(itemCount - 1)))
    }
  let startDrag =
    @directive("'worklet'") () => {
      let prev = state->Animated.get
      if prev.activeKey != "" && !Animated.get(isGestureActive) {
        finishDrop(prev.dragStartSlot, getDropSlot(prev.dragStartSlot))
      }
      let s = state->Animated.get
      switch Dict.get(s.slots, itemKey) {
      | None => false
      | Some(mySlot) =>
        state->Animated.set({...s, activeKey: itemKey, dragStartSlot: mySlot})
        dragY->Animated.set(0.)
        scrollCompensation->Animated.set(0.)
        isGestureActive->Animated.set(true)
        measureDone->Animated.set(false)
        lastHapticSlot->Animated.set(mySlot)
        switch onDragStart {
        | Some(callback) => Animated.scheduleOnRN(callback)
        | None => ()
        }
        Animated.scheduleOnRN(playDragStartHaptic)
        true
      }
    }
  let gesture = Gesture.useSortablePanGesture({
    onActivate: @directive("'worklet'") () => startDrag()->ignore,
    onUpdate: @directive("'worklet'") event => {
      let activeKey = (state->Animated.get).activeKey
      if activeKey == itemKey || (activeKey == "" && startDrag()) {
        let startSlot = (state->Animated.get).dragStartSlot
        let minY = -startSlot * itemHeight
        let maxY = (Int.toFloat(itemCount - 1) - startSlot) * itemHeight
        let effectiveY = event.translationY + Animated.get(scrollCompensation)
        let clampedY = Math.max(minY, Math.min(effectiveY, maxY))
        dragY->Animated.set(clampedY)
        let currentSlot = Math.round((startSlot * itemHeight + clampedY) / itemHeight)
        let clampedSlot = Math.max(0., Math.min(currentSlot, Int.toFloat(itemCount - 1)))
        if clampedSlot != Animated.get(lastHapticSlot) {
          lastHapticSlot->Animated.set(clampedSlot)
          Animated.scheduleOnRN(playSelectionHaptic)
        }
      }
    },
    onDeactivate: @directive("'worklet'") () => {
      isGestureActive->Animated.set(false)
      if (state->Animated.get).activeKey == itemKey {
        let startSlot = (state->Animated.get).dragStartSlot
        let newSlot = getDropSlot(startSlot)
        let snapOffset = (newSlot - startSlot) * itemHeight
        dragY->Animated.set(
          timingFinished(snapOffset, {duration: 200.}, @directive("'worklet'") finished => {
            if finished->Option.getOr(false) {
              finishDrop(startSlot, newSlot)
            }
          }),
        )
      }
    },
    onFinalize: @directive("'worklet'") () => {
      isGestureActive->Animated.set(false)
      if (state->Animated.get).activeKey == itemKey && Animated.get(dragY) == 0. {
        let s = state->Animated.get
        state->Animated.set({...s, activeKey: "", dragStartSlot: -1.})
        switch onDragEnd {
        | Some(callback) => Animated.scheduleOnRN(callback)
        | None => ()
        }
      }
    },
  })
  let isFirstRender = Animated.useSharedValue(true)
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let s = state->Animated.get
    switch Dict.get(s.slots, itemKey) {
    | None => Style.Object(dict{})
    | Some(mySlot) =>
      let baseY = mySlot * itemHeight
      if s.activeKey == itemKey {
        Style.Object(
          dict{
            "transform": Bindings.JsValue.toUnknown([
              dict{"translateY": s.dragStartSlot * itemHeight + Animated.get(dragY)},
              dict{"scale": spring(1.03, springConfig)},
            ]),
            "zIndex": Bindings.JsValue.toUnknown(999),
            ...isIos
              ? dict{
                  "shadowColor": Bindings.JsValue.toUnknown("#000"),
                  "shadowOffset": Bindings.JsValue.toUnknown({"width": 0, "height": 1}),
                  "shadowOpacity": Bindings.JsValue.toUnknown(spring(0.08, springConfig)),
                  "shadowRadius": Bindings.JsValue.toUnknown(spring(4., springConfig)),
                }
              : dict{"elevation": Bindings.JsValue.toUnknown(spring(3., springConfig))},
          },
        )
      } else {
        let inactive = isIos
          ? dict{
              "shadowOpacity": Bindings.JsValue.toUnknown(spring(0., springConfig)),
              "shadowRadius": Bindings.JsValue.toUnknown(spring(0., springConfig)),
            }
          : dict{"elevation": Bindings.JsValue.toUnknown(spring(0., springConfig))}
        let (translateY, scale) = if s.activeKey != "" {
          isFirstRender->Animated.set(false)
          let currentDragPos = Math.round(
            (s.dragStartSlot * itemHeight + Animated.get(dragY)) / itemHeight,
          )
          let clampedPos = Math.max(0., Math.min(currentDragPos, Int.toFloat(itemCount - 1)))
          let offset = if (
            s.dragStartSlot < clampedPos && mySlot > s.dragStartSlot && mySlot <= clampedPos
          ) {
            -itemHeight
          } else if (
            s.dragStartSlot > clampedPos && mySlot < s.dragStartSlot && mySlot >= clampedPos
          ) {
            itemHeight
          } else {
            0.
          }
          (timing(baseY + offset, {duration: 200.}), spring(1., springConfig))
        } else if Animated.get(isFirstRender) {
          isFirstRender->Animated.set(false)
          (baseY, 1.)
        } else {
          (timing(baseY, {duration: 200.}), 1.)
        }
        Style.Object(
          dict{
            "transform": Bindings.JsValue.toUnknown([
              dict{"translateY": translateY},
              dict{"scale": scale},
            ]),
            "zIndex": Bindings.JsValue.toUnknown(0),
            ...inactive,
          },
        )
      }
    }
  })
  let dragHandle =
    <Gesture.Detector gesture>
      <Animated.DragHandleView
        testID="feed-drag-handle"
        style={Style.Array([
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          RescriptUi.pxSm,
          RescriptUi.pyMd,
          RescriptUi.web(Style.Object(dict{"cursor": Bindings.JsValue.toUnknown("grab")})),
        ])}
        hitSlop={top: 8., bottom: 8., left: 8., right: 8.}
      >
        {React.jsx(
          SvgIconDotGrid.\"DotGrid2x3_Stroke2_Corner0_Rounded",
          dict{
            "size": Bindings.JsValue.toUnknown("lg"),
            "fill": Bindings.JsValue.toUnknown(theme.atoms.text_contrast_medium->RescriptUi.color),
            "style": Bindings.JsValue.toUnknown(
              RescriptUi.web(
                Style.Object(dict{"pointerEvents": Bindings.JsValue.toUnknown("none")}),
              ),
            ),
          },
        )}
      </Animated.DragHandleView>
    </Gesture.Detector>
  <Animated.View
    style={Style.Array([
      Style.Object(
        dict{
          "position": Bindings.JsValue.toUnknown("absolute"),
          "top": Bindings.JsValue.toUnknown(0),
          "left": Bindings.JsValue.toUnknown(0),
          "right": Bindings.JsValue.toUnknown(0),
          "height": Bindings.JsValue.toUnknown(itemHeight),
        },
      ),
      animatedStyle,
    ])}
  >
    {renderItem(item, dragHandle)}
  </Animated.View>
})

@get
external scrollRefValue: props<'item> => Nullable.t<React.ref<Nullable.t<Animated.scrollView>>> =
  "scrollRef"

@get
external scrollOffsetValue: props<'item> => Nullable.t<Animated.sharedValue<float>> = "scrollOffset"

let \"SortableList" = React.component((raw: props<'item>) => {
  let {data, keyExtractor, renderItem, onReorder, ?onDragStart, ?onDragEnd, itemHeight} = raw
  let scrollRef = scrollRefValue(raw)
  let scrollOffset = scrollOffsetValue(raw)
  let theme = RescriptUi.useTheme()
  let state = Animated.useSharedValue(idle(slotsFor(data, keyExtractor)))
  let dragY = Animated.useSharedValue(0.)
  let scrollCompensation = Animated.useSharedValue(0.)
  let isGestureActive = Animated.useSharedValue(false)
  let trackedScrollY = Animated.useSharedValue(0.)
  let listRef = Animated.useViewAnimatedRef()
  let listContentOffset = Animated.useSharedValue(0.)
  let viewportHeight = Animated.useSharedValue(0.)
  let measureDone = Animated.useSharedValue(false)
  let skipSyncForKeys = React.useRef(Null.null)
  let currentKeys = data->Array.map(keyExtractor)->Array.join(",")
  React.useLayoutEffect5(() => {
    let skipFor = skipSyncForKeys.current
    skipSyncForKeys.current = Null.null
    if skipFor !== Null.make(currentKeys) {
      state->Animated.set(idle(slotsFor(data, keyExtractor)))
      dragY->Animated.set(0.)
    }
    None
  }, (currentKeys, data, keyExtractor, state, dragY))
  let latestData = React.useRef(data)
  React.useLayoutEffect1(() => {
    latestData.current = data
    None
  }, [data])
  // The drop worklet retains this callback; match the original React Compiler dependencies.
  let handleReorder = React.useCallback5(sortedKeys => {
    let data = latestData.current
    let keys = data->Array.map(keyExtractor)
    if (
      Array.length(sortedKeys) != Array.length(keys) ||
        keys->Array.some(key => !(sortedKeys->Array.includes(key)))
    ) {
      state->Animated.set(idle(slotsFor(data, keyExtractor)))
      dragY->Animated.set(0.)
      onDragEnd->Option.forEach(f => f())
    } else {
      skipSyncForKeys.current = Null.make(sortedKeys->Array.join(","))
      let byKey = data->Array.map(item => (keyExtractor(item), item))->Map.fromArray
      onReorder(sortedKeys->Array.map(key => byKey->Map.get(key)->Option.getUnsafe))
      onDragEnd->Option.forEach(f => f())
    }
  }, (dragY, keyExtractor, onDragEnd, onReorder, state))
  let scrollTo = Animated.scrollToValue
  let measureScroll = Animated.measureScrollValue
  let measureList = Animated.measureListValue
  Animated.useFrameCallbackDefault(@directive("'worklet'") () => {
    if Animated.get(isGestureActive) {
      switch (scrollRef, scrollOffset) {
      | (Nullable.Value(scrollRef), Nullable.Value(scrollOffset)) =>
        let s = state->Animated.get
        if s.activeKey != "" {
          let measured = if !Animated.get(measureDone) {
            let scrollM = measureScroll(scrollRef)
            let listM = measureList(listRef)
            switch (scrollM, listM) {
            | (Nullable.Value(scrollM), Nullable.Value(listM)) =>
              trackedScrollY->Animated.set(Animated.get(scrollOffset))
              listContentOffset->Animated.set(
                listM.pageY - scrollM.pageY + Animated.get(trackedScrollY),
              )
              viewportHeight->Animated.set(scrollM.height)
              measureDone->Animated.set(true)
              true
            | _ => false
            }
          } else {
            true
          }
          if measured {
            let startSlot = s.dragStartSlot
            let currentDragY = Animated.get(dragY)
            let scrollY = Animated.get(trackedScrollY)
            let itemContentY =
              Animated.get(listContentOffset) + startSlot * itemHeight + currentDragY
            let itemViewportY = itemContentY - scrollY
            let itemBottomViewportY = itemViewportY + itemHeight
            let scrollDelta = if itemViewportY < 50. {
              -4.
            } else if itemBottomViewportY > Animated.get(viewportHeight) - 50. {
              4.
            } else {
              0.
            }
            if scrollDelta != 0. {
              let effectiveSlotPos = (startSlot * itemHeight + currentDragY) / itemHeight
              if (
                !(scrollDelta < 0. && effectiveSlotPos <= 0.) &&
                !(scrollDelta > 0. && effectiveSlotPos >= Int.toFloat(Array.length(data) - 1)) &&
                !(scrollDelta < 0. && scrollY <= 0.)
              ) {
                let newScrollY = Math.max(0., scrollY + scrollDelta)
                scrollTo(scrollRef, 0., newScrollY, false)->ignore
                trackedScrollY->Animated.set(newScrollY)
                scrollCompensation->Animated.set(
                  Animated.get(scrollCompensation) + (newScrollY - scrollY),
                )
              }
            }
          }
        }
      | _ => ()
      }
    }
  })->ignore
  <Animated.MeasuredListView
    ref=listRef
    style={Style.Array([
      Style.Object(
        dict{"height": Bindings.JsValue.toUnknown(Int.toFloat(Array.length(data)) * itemHeight)},
      ),
      Style.Object(theme.atoms.bg_contrast_25),
    ])}
  >
    {data
    ->Array.map(item => {
      let key = keyExtractor(item)
      React.jsxKeyed(
        \"SortableItem",
        {
          item,
          itemKey: key,
          itemCount: Array.length(data),
          itemHeight,
          state,
          dragY,
          scrollCompensation,
          isGestureActive,
          measureDone,
          renderItem,
          onCommitReorder: handleReorder,
          ?onDragStart,
          ?onDragEnd,
        },
        ~key,
        (),
      )
    })
    ->React.array}
  </Animated.MeasuredListView>
})

let make = \"SortableList"
