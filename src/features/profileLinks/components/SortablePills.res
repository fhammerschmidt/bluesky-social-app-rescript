module Animated = Bindings.Reanimated
module Style = Bindings.NativeStyle
module Gesture = Bindings.GestureHandler

type item = {key: string, label: string, node: React.element, ghost: React.element}

type props = {
  items: array<item>,
  onReorder: array<string> => unit,
  onDragStateChange?: bool => unit,
  trailing?: React.element,
}

let shiftMs = 180.

// Capture the original worklet functions themselves, not module namespace objects.
type layoutForFrames = (array<string>, dict<Types.frame>, float, bool) => dict<Types.frame>
type rowHeightFor = dict<Types.frame> => float
@module("./SortablePills/types.res.js") external layoutForFramesValue: layoutForFrames = "layoutFor"
@module("./SortablePills/types.res.js") external rowHeightForValue: rowHeightFor = "rowHeightFor"
@module("./SortablePills/types.res.js") external gripZoneValue: float = "GRIP_ZONE"
type rowLayout = {frames: dict<Types.frame>, off: dict<Types.point>, animate: bool, height: float}

// Absolutely place each pill at its committed frame plus current animated offset.
let usePlacement = (id, layout: Animated.sharedValue<rowLayout>) => {
  let withTiming = Animated.withTimingValue
  Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let l = layout->Animated.get
    let f = l.frames->Dict.getUnsafe(id)
    let offset = l.off->Dict.getUnsafe(id)
    let o = Bindings.JsValue.isTruthy(offset) ? offset : {Types.x: 0., y: 0.}
    let duration = l.animate ? shiftMs : 0.
    Style.Object(
      dict{
        "left": Bindings.JsValue.toUnknown(Bindings.JsValue.isTruthy(f) ? f.x : 0.),
        "top": Bindings.JsValue.toUnknown(Bindings.JsValue.isTruthy(f) ? f.y : 0.),
        "transform": Bindings.JsValue.toUnknown([
          dict{"translateX": withTiming(o.x, {Animated.duration: duration})},
          dict{"translateY": withTiming(o.y, {Animated.duration: duration})},
        ]),
      },
    )
  })
}

type placedProps = {
  id: string,
  layout: Animated.sharedValue<rowLayout>,
  ready: bool,
  onLayout: Bindings.NativeEvents.sizeEvent => unit,
  children: React.element,
}

let placed = React.component(({id, layout, ready, onLayout, children}: placedProps) => {
  let style = usePlacement(id, layout)
  <Animated.LayoutView
    onLayout
    style={Style.Array([
      RescriptUi.absolute,
      style,
      !ready ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0)}) : Style.False,
    ])}
  >
    {children}
  </Animated.LayoutView>
})

type pillProps = {
  itemKey: string,
  hidden: bool,
  ready: bool,
  children: React.element,
  layout: Animated.sharedValue<rowLayout>,
  rowWidth: Animated.sharedValue<float>,
  orderSV: Animated.sharedValue<array<string>>,
  startOrder: Animated.sharedValue<array<string>>,
  activeKey: Animated.sharedValue<string>,
  px: Animated.sharedValue<float>,
  py: Animated.sharedValue<float>,
  ghostSize: Animated.sharedValue<Types.size>,
  settling: Animated.sharedValue<bool>,
  onBegin: string => unit,
  onLayout: Bindings.NativeEvents.sizeEvent => unit,
  playSelectionHaptic: unit => unit,
}

let sortablePill = React.component((props: pillProps) => {
  let {
    itemKey,
    hidden,
    ready,
    children,
    layout,
    rowWidth,
    orderSV,
    startOrder,
    activeKey,
    px,
    py,
    ghostSize,
    settling,
    onBegin,
    onLayout,
    playSelectionHaptic,
  } = props
  let placement = usePlacement(itemKey, layout)
  let startCenter = Animated.useSharedValue({Types.x: 0., y: 0.})
  let lastSwapKey = Animated.useSharedValue("")
  let lastSwapPoint = Animated.useSharedValue({Types.x: 0., y: 0.})
  let layoutFor = layoutForFramesValue
  let rowHeightFor = rowHeightForValue
  let gestureManager = Gesture.stateManager
  let gripZone = gripZoneValue
  let onActivate =
    @directive("'worklet'") () => {
      if !(settling->Animated.get) && activeKey->Animated.get == "" {
        let f = (layout->Animated.get).frames->Dict.getUnsafe(itemKey)
        if Bindings.JsValue.isTruthy(f) {
          let cx = f.x +. f.w /. 2.
          let cy = f.y +. f.h /. 2.
          activeKey->Animated.set(itemKey)
          startOrder->Animated.set(orderSV->Animated.get)
          startCenter->Animated.set({Types.x: cx, y: cy})
          ghostSize->Animated.set({Types.w: f.w, h: f.h})
          px->Animated.set(cx)
          py->Animated.set(cy)
          lastSwapKey->Animated.set("")
          Animated.scheduleOnRNString(onBegin, itemKey)
        }
      }
    }
  let onUpdate =
    @directive("'worklet'") (e: Gesture.dragEvent) => {
      if activeKey->Animated.get == itemKey {
        let sc = startCenter->Animated.get
        let p = {Types.x: sc.x +. e.translationX, y: sc.y +. e.translationY}
        px->Animated.set(p.x)
        py->Animated.set(p.y)
        let fr = (layout->Animated.get).frames
        let ord = orderSV->Animated.get
        let width = rowWidth->Animated.get
        let me = ord->Array.indexOf(itemKey)
        if me >= 0 {
          // Hit-test where the pills have moved, not where they started.
          let pos = layoutFor(ord, fr, width, true)
          let target = ref(-1)
          let i = ref(0)
          while i.contents < ord->Array.length && target.contents < 0 {
            if i.contents != me {
              let key = ord->Array.getUnsafe(i.contents)
              let f = fr->Dict.getUnsafe(key)
              let at = pos->Dict.getUnsafe(key)
              if (
                Bindings.JsValue.isTruthy(f) &&
                Bindings.JsValue.isTruthy(at) &&
                p.x >= at.x &&
                p.x <= at.x +. f.w &&
                p.y >= at.y &&
                p.y <= at.y +. f.h
              ) {
                target := i.contents
              }
            }
            i := i.contents + 1
          }
          if target.contents >= 0 {
            let target = target.contents
            let targetKey = ord->Array.getUnsafe(target)
            let tf = fr->Dict.getUnsafe(targetKey)
            let tp = pos->Dict.getUnsafe(targetKey)
            let mp = pos->Dict.getUnsafe(itemKey)
            let midpointBlocked = if Bindings.JsValue.isTruthy(mp) && Math.abs(tp.y -. mp.y) < 1. {
              let cx = tp.x +. tf.w /. 2.
              (target > me && p.x < cx) || (target < me && p.x > cx)
            } else {
              false
            }
            if !midpointBlocked {
              let lp = lastSwapPoint->Animated.get
              if (
                !(
                  lastSwapKey->Animated.get == targetKey &&
                    Math.hypot(p.x -. lp.x, p.y -. lp.y) < 24.
                )
              ) {
                let next = ord->Array.copy
                next->Array.splice(~start=me, ~remove=1, ~insert=[])->ignore
                next->Array.splice(~start=target, ~remove=0, ~insert=[itemKey])->ignore
                orderSV->Animated.set(next)
                lastSwapKey->Animated.set(targetKey)
                lastSwapPoint->Animated.set(p)
                let to = layoutFor(next, fr, width, true)
                let off = dict{}
                let keys = to->Dict.keysToArray
                for i in 0 to keys->Array.length - 1 {
                  let key = keys->Array.getUnsafe(i)
                  let s = fr->Dict.getUnsafe(key)
                  if Bindings.JsValue.isTruthy(s) {
                    let t = to->Dict.getUnsafe(key)
                    off->Dict.set(key, {Types.x: t.x -. s.x, y: t.y -. s.y})
                  }
                }
                layout->Animated.set({frames: fr, off, animate: true, height: rowHeightFor(to)})
                Animated.scheduleOnRN(playSelectionHaptic)
              }
            }
          }
        }
      }
    }
  let onFinalize =
    @directive("'worklet'") () =>
      if activeKey->Animated.get == itemKey && !(settling->Animated.get) {
        settling->Animated.set(true)
      }
  // Grip starts immediately; other presses hold before dragging.
  let gripPan = Gesture.useDragPanGesture({
    manualActivation: true,
    onTouchesDown: @directive("'worklet'") e => {
      let touch = e.Gesture.changedTouches->Array.getUnsafe(0)
      let f = (layout->Animated.get).frames->Dict.getUnsafe(itemKey)
      if (
        !Bindings.JsValue.isTruthy(touch) ||
        !Bindings.JsValue.isTruthy(f) ||
        touch.x < f.w -. gripZone
      ) {
        gestureManager->Gesture.fail(e.handlerTag)
      }
    },
    onTouchesMove: @directive("'worklet'") e => gestureManager->Gesture.activate(e.handlerTag),
    onActivate,
    onUpdate,
    onFinalize,
  })
  let holdPan = Gesture.useDragPanGesture({
    activateAfterLongPress: Types.\"HOLD_MS",
    onActivate,
    onUpdate,
    onFinalize,
  })
  let pan = Gesture.useCompetingGestures(gripPan, holdPan)
  <Gesture.Detector gesture=pan>
    <Animated.LayoutView
      onLayout
      style={Style.Array([
        RescriptUi.absolute,
        placement,
        hidden || !ready
          ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0)})
          : Style.False,
        RescriptUi.web(Style.Object(dict{"cursor": Bindings.JsValue.toUnknown("grab")})),
      ])}
    >
      {children}
    </Animated.LayoutView>
  </Gesture.Detector>
})

// Keep the native view hierarchy fixed; move the placeholders on the UI runtime.
let make = React.component(({items, onReorder, ?onDragStateChange, ?trailing}: props) => {
  let t = RescriptUi.useTheme()
  let {
    dragStart: playDragStartHaptic,
    selection: playSelectionHaptic,
  } = SortablePillsNativeUi.useHaptics()
  let (order, setOrder) = Bindings.ReactState.useLazyArrayState(() =>
    items->Array.map(item => item.key)
  )
  let (activeKeyState, setActiveKeyState) = Bindings.ReactState.useNullStringState(Null.null)
  let (sizes, setSizes) = Bindings.ReactState.useDictState(dict{})
  let (rowWidth, setRowWidth) = Bindings.ReactState.useFloatState(0.)
  let savedOrder = items->Array.map(item => item.key)
  let savedOrderKey = savedOrder->Array.join("\n")
  let (syncedOrderKey, setSyncedOrderKey) = Bindings.ReactState.useStringState(savedOrderKey)
  if syncedOrderKey != savedOrderKey {
    setSyncedOrderKey(savedOrderKey)
    setOrder(savedOrder)
  }
  let effectiveOrder = Types.isSameSet(order, savedOrder) ? order : savedOrder
  let renderOrder = Bindings.JsArray.fromArray(savedOrder)->Bindings.JsArray.sortDefault
  let byKey = items->Array.map(item => (item.key, item))->Map.fromArray
  let active = switch activeKeyState {
  | Null.Value(key) if Bindings.JsValue.isTruthy(key) => byKey->Map.get(key)
  | _ => None
  }
  let layoutKeys = if Bindings.JsValue.isTruthy(trailing) {
    let keys = Bindings.JsArray.fromArray(effectiveOrder)
    keys->Array.push(Types.\"TRAILING")->ignore
    keys
  } else {
    effectiveOrder
  }
  let ready =
    rowWidth > 0. &&
      layoutKeys->Array.every(key =>
        sizes->Dict.get(key)->Nullable.fromOption->Nullable.toOption->Option.isSome
      )
  let layout = Animated.useSharedValue({frames: dict{}, off: dict{}, animate: false, height: 0.})
  let rowWidthSV = Animated.useSharedValue(0.)
  let orderSV = Animated.useSharedValue(effectiveOrder)
  let startOrder = Animated.useSharedValue([])
  let activeKey = Animated.useSharedValue("")
  let px = Animated.useSharedValue(0.)
  let py = Animated.useSharedValue(0.)
  let ghostSize = Animated.useSharedValue({Types.w: 0., h: 0.})
  let settling = Animated.useSharedValue(false)
  React.useEffectOnEveryRender(() => {
    orderSV->Animated.set(effectiveOrder)
    None
  })
  let orderKey = effectiveOrder->Array.join("\n")
  let hasTrailing = Bindings.JsValue.isTruthy(trailing)
  Bindings.ReactState.useEffect8(() => {
    if ready && activeKeyState == Null.null {
      let frames = Types.layoutFor(orderKey->String.split("\n"), sizes, rowWidth, hasTrailing)
      layout->Animated.set({
        frames,
        off: dict{},
        animate: false,
        height: Types.rowHeightFor(frames, Nullable.undefined),
      })
      rowWidthSV->Animated.set(rowWidth)
    }
    None
  }, (ready, activeKeyState, orderKey, sizes, rowWidth, hasTrailing, layout, rowWidthSV))
  let onPillLayout = key =>
    (e: Bindings.NativeEvents.sizeEvent) => {
      let {width, height} = e.nativeEvent["layout"]
      setSizes(prev => {
        let cur = prev->Dict.getUnsafe(key)
        if Bindings.JsValue.isTruthy(cur) && cur.Types.w == width && cur.h == height {
          prev
        } else {
          let next = dict{...prev}
          next->Dict.set(key, {Types.w: width, h: height})
          next
        }
      })
    }
  // These callbacks run after the frame callback handle has been assigned in this render.
  let settleHandle = ref((Nullable.null: Nullable.t<Animated.frameCallback>))
  let endDrag = (finalOrder, initialOrder) => {
    setActiveKeyState(Null.null)
    onDragStateChange->Option.forEach(f => f(false))
    settleHandle.contents->Nullable.getUnsafe->Animated.setFrameActive(false)
    setOrder(finalOrder)
    if finalOrder->Array.join("\n") != initialOrder->Array.join("\n") {
      onReorder(finalOrder)
    }
  }
  let beginDrag = key => {
    setActiveKeyState(Null.make(key))
    onDragStateChange->Option.forEach(f => f(true))
    settleHandle.contents->Nullable.getUnsafe->Animated.setFrameActive(true)
    playDragStartHaptic()
  }
  let layoutFor = layoutForFramesValue
  // Ease the ghost to its moving placeholder after release.
  let settle = Animated.useFrameCallback(@directive("'worklet'") () => {
    if settling->Animated.get {
      let key = activeKey->Animated.get
      let {frames} = layout->Animated.get
      let f = frames->Dict.getUnsafe(key)
      let pos =
        layoutFor(orderSV->Animated.get, frames, rowWidthSV->Animated.get, true)->Dict.getUnsafe(
          key,
        )
      if Bindings.JsValue.isTruthy(f) && Bindings.JsValue.isTruthy(pos) {
        let tx = pos.x +. f.w /. 2.
        let ty = pos.y +. f.h /. 2.
        let x = px->Animated.get
        let y = py->Animated.get
        let nx = x +. (tx -. x) *. 0.3
        let ny = y +. (ty -. y) *. 0.3
        if Math.abs(tx -. nx) < 0.5 && Math.abs(ty -. ny) < 0.5 {
          px->Animated.set(tx)
          py->Animated.set(ty)
          settling->Animated.set(false)
          activeKey->Animated.set("")
          Animated.scheduleOnRN2(endDrag, orderSV->Animated.get, startOrder->Animated.get)
        } else {
          px->Animated.set(nx)
          py->Animated.set(ny)
        }
      }
    }
  }, false)
  settleHandle := Nullable.make(settle)
  let ghostStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let s = ghostSize->Animated.get
    Style.Object(
      dict{
        "transform": Bindings.JsValue.toUnknown([
          dict{"translateX": px->Animated.get -. s.w /. 2.},
          dict{"translateY": py->Animated.get -. s.h /. 2.},
          dict{"scale": 1.06},
        ]),
      },
    )
  })
  let withTiming = Animated.withTimingValue
  let rowStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let l = layout->Animated.get
    Style.Object(
      dict{
        "height": Bindings.JsValue.toUnknown(
          withTiming(l.height, {duration: l.animate ? shiftMs : 0.}),
        ),
      },
    )
  })
  <Animated.LayoutView
    onLayout={e => setRowWidth(e.nativeEvent["layout"].width)}
    style={Style.Array([RescriptUi.relative, RescriptUi.wFull, rowStyle])}
  >
    {renderOrder
    ->Array.map(key =>
      switch byKey->Map.get(key) {
      | Some(item) if Bindings.JsValue.isTruthy(item.node) =>
        React.jsxKeyed(
          sortablePill,
          {
            itemKey: key,
            hidden: activeKeyState === Null.make(key),
            ready,
            layout,
            rowWidth: rowWidthSV,
            orderSV,
            startOrder,
            activeKey,
            px,
            py,
            ghostSize,
            settling,
            onBegin: beginDrag,
            onLayout: onPillLayout(key),
            playSelectionHaptic,
            children: item.node,
          },
          ~key,
          (),
        )
      | _ => React.null
      }
    )
    ->React.array}
    {switch trailing {
    | Some(trailing) if Bindings.JsValue.isTruthy(trailing) =>
      React.jsx(
        placed,
        {
          id: Types.\"TRAILING",
          layout,
          ready,
          onLayout: onPillLayout(Types.\"TRAILING"),
          children: trailing,
        },
      )
    | _ => React.null
    }}
    {switch active {
    | Some(active) =>
      <Animated.View
        pointerEvents=#none
        style={Style.Array([
          RescriptUi.absolute,
          Style.Object(
            dict{
              "left": Bindings.JsValue.toUnknown(0),
              "top": Bindings.JsValue.toUnknown(0),
              "zIndex": Bindings.JsValue.toUnknown(100),
            },
          ),
          SortablePillsNativeUi.isIos
            ? Style.Object(
                dict{
                  "shadowColor": Bindings.JsValue.toUnknown(t.palette->SortablePillsNativeUi.black),
                  "shadowOffset": Bindings.JsValue.toUnknown({"width": 0, "height": 4}),
                  "shadowOpacity": Bindings.JsValue.toUnknown(0.18),
                  "shadowRadius": Bindings.JsValue.toUnknown(8),
                },
              )
            : Style.Object(dict{"elevation": Bindings.JsValue.toUnknown(6)}),
          ghostStyle,
        ])}
      >
        {active.ghost}
      </Animated.View>
    | None => React.null
    }}
  </Animated.LayoutView>
})

let \"SortablePills" = make
