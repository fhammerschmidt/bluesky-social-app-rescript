module Pointer = Bindings.BrowserPointer
module Lingui = Bindings.Lingui

type item = {key: string, label: string, node: React.element, ghost: React.element}

type props = {
  items: array<item>,
  onReorder: array<string> => unit,
  onDragStateChange?: bool => unit,
  trailing?: React.element,
}

let shiftMs = 180

type drag = {key: string, pointerId: float, grabX: float, grabY: float, x: float, y: float}

type hold = {
  timer: Bindings.Timer.timeoutId,
  key: string,
  pointerId: float,
  startX: float,
  startY: float,
  mutable lastX: float,
  mutable lastY: float,
}

type swap = {key: string, x: float, y: float}

@module("react")
external useDragState: Null.t<drag> => (Null.t<drag>, Null.t<drag> => unit) = "useState"

// Move the rendered pills by CSS offsets while the DOM order remains fixed.
let make = React.component(({items, onReorder, ?onDragStateChange, ?trailing}: props) => {
  let l = Lingui.useLingui().translate
  let (order, setOrder) = Bindings.ReactState.useLazyArrayState(() =>
    items->Array.map(item => item.key)
  )
  let (drag, setDrag) = useDragState(Null.null)
  let (sizes, setSizes) = Bindings.ReactState.useDictState(dict{})
  let (rowWidth, setRowWidth) = Bindings.ReactState.useFloatState(0.)
  let (offsets, setOffsets) = Bindings.ReactState.useDictValueState(dict{})
  let (liveOrder, setLiveOrder) = Bindings.ReactState.useNullArrayState(Null.null)
  // Pointer moves can arrive before React re-renders from pointer down.
  let dragRef = React.useRef((Null.null: Null.t<drag>))
  let startOrder = React.useRef([])
  let liveOrderRef = React.useRef([])
  let rowEl = React.useRef(Nullable.null)
  let elements = React.useRef(Map.make())
  let hold = React.useRef((Null.null: Null.t<hold>))
  let lastSwap = React.useRef((Null.null: Null.t<swap>))
  let suppressClick = React.useRef(false)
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
  let active = switch drag {
  | Null.Value(drag) => byKey->Map.get(drag.key)
  | Null => None
  }
  let hasTrailing = Bindings.JsValue.isTruthy(trailing)
  let layoutKeys = if hasTrailing {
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
  let frames = ready ? Types.layoutFor(effectiveOrder, sizes, rowWidth, hasTrailing) : dict{}
  let shown = switch liveOrder {
  | Null.Value(liveOrder) => Types.layoutFor(liveOrder, sizes, rowWidth, hasTrailing)
  | Null => frames
  }
  let height = ready ? Types.rowHeightFor(shown, Nullable.undefined) : 0.
  // Measure actual layout sizes; transformed bounding rect sizes are not stable during dialog zoom.
  React.useLayoutEffect2(() =>
    switch rowEl.current {
    | Nullable.Value(row) =>
      let measure = () => {
        setRowWidth(row->Pointer.offsetWidth)
        setSizes(
          prev => {
            let next = ref(prev)
            elements.current->Map.forEachWithKey(
              (el, key) => {
                let w = el->Pointer.offsetWidth
                let h = el->Pointer.offsetHeight
                let cur = next.contents->Dict.getUnsafe(key)
                if !Bindings.JsValue.isTruthy(cur) || cur.Types.w != w || cur.h != h {
                  let copy = dict{...next.contents}
                  copy->Dict.set(key, {Types.w, h})
                  next := copy
                }
              },
            )
            next.contents
          },
        )
      }
      measure()
      let ro = Pointer.resizeObserver(measure)
      ro->Pointer.observe(row)
      elements.current->Map.forEach(el => ro->Pointer.observe(el))
      Some(() => ro->Pointer.disconnect)
    | _ => None
    }
  , (savedOrderKey, hasTrailing))
  React.useEffect0(() => Some(
    () =>
      switch hold.current {
      | Null.Value(h) => Bindings.Timer.clearTimeout(h.timer)
      | Null => ()
      },
  ))
  let cancelHold = () =>
    switch hold.current {
    | Null.Value(h) =>
      Bindings.Timer.clearTimeout(h.timer)
      hold.current = Null.null
    | Null => ()
    }
  let rowPoint = (x, y): Types.point =>
    switch rowEl.current {
    | Nullable.Value(row) =>
      let r = row->Pointer.rect
      {x: x -. r.left, y: y -. r.top}
    | _ => {x, y}
    }
  let rec onWindowMove = (e: Pointer.pointerEvent) =>
    switch dragRef.current {
    | Null.Value(drag) if e.pointerId == drag.pointerId =>
      e->Pointer.preventDefault
      let p = rowPoint(e.clientX, e.clientY)
      dragRef.current = Null.make({...drag, x: p.x, y: p.y})
      setDrag(dragRef.current)
      let ord = liveOrderRef.current
      let me = ord->Array.indexOf(drag.key)
      if me >= 0 {
        let pos = Types.layoutFor(ord, sizes, rowWidth, hasTrailing)
        let target = ref(-1)
        let i = ref(0)
        while i.contents < ord->Array.length && target.contents < 0 {
          if i.contents != me {
            let at = pos->Dict.getUnsafe(ord->Array.getUnsafe(i.contents))
            if (
              Bindings.JsValue.isTruthy(at) &&
              p.x >= at.x &&
              p.x <= at.x +. at.w &&
              p.y >= at.y &&
              p.y <= at.y +. at.h
            ) {
              target := i.contents
            }
          }
          i := i.contents + 1
        }
        if target.contents >= 0 {
          let target = target.contents
          let targetKey = ord->Array.getUnsafe(target)
          let tp = pos->Dict.getUnsafe(targetKey)
          let mp = pos->Dict.getUnsafe(drag.key)
          let cx = tp.x +. tp.w /. 2.
          let blockedByMidpoint =
            Bindings.JsValue.isTruthy(mp) &&
            Math.abs(tp.y -. mp.y) < 1. &&
            ((target > me && p.x < cx) || (target < me && p.x > cx))
          let blockedByLastSwap = switch lastSwap.current {
          | Null.Value(ls) => ls.key == targetKey && Math.hypot(p.x -. ls.x, p.y -. ls.y) < 24.
          | Null => false
          }
          if !blockedByMidpoint && !blockedByLastSwap {
            let next = ord->Array.copy
            next->Array.splice(~start=me, ~remove=1, ~insert=[])->ignore
            next->Array.splice(~start=target, ~remove=0, ~insert=[drag.key])->ignore
            liveOrderRef.current = next
            lastSwap.current = Null.make({key: targetKey, x: p.x, y: p.y})
            let to = Types.layoutFor(next, sizes, rowWidth, hasTrailing)
            let shifted = dict{}
            to
            ->Dict.keysToArray
            ->Array.forEach(key => {
              let s = frames->Dict.getUnsafe(key)
              if Bindings.JsValue.isTruthy(s) {
                let at = to->Dict.getUnsafe(key)
                shifted->Dict.set(key, {Types.x: at.x -. s.x, y: at.y -. s.y})
              }
            })
            setOffsets(shifted)
            setLiveOrder(Null.make(next))
          }
        }
      }
    | _ => ()
    }
  and onWindowUp = (e: Pointer.pointerEvent) =>
    switch dragRef.current {
    | Null.Value(drag) if e.pointerId == drag.pointerId =>
      Pointer.removeListener(#pointermove, onWindowMove)
      Pointer.removeListener(#pointerup, onWindowUp)
      Pointer.removeListener(#pointercancel, onWindowUp)
      suppressClick.current = true
      Bindings.Timer.setTimeout(() => suppressClick.current = false, 0.)->ignore
      dragRef.current = Null.null
      let final = liveOrderRef.current
      setOffsets(dict{})
      setLiveOrder(Null.null)
      setDrag(Null.null)
      setOrder(final)
      onDragStateChange->Option.forEach(f => f(false))
      if final->Array.join("\n") != startOrder.current->Array.join("\n") {
        onReorder(final)
      }
    | _ => ()
    }
  let startDrag = (key, pointerId, x, y) =>
    switch elements.current->Map.get(key) {
    | Some(el) if ready =>
      startOrder.current = effectiveOrder
      liveOrderRef.current = effectiveOrder
      lastSwap.current = Null.null
      let r = el->Pointer.rect
      let p = rowPoint(x, y)
      let next = {key, pointerId, grabX: x -. r.left, grabY: y -. r.top, x: p.x, y: p.y}
      dragRef.current = Null.make(next)
      setDrag(Null.make(next))
      setLiveOrder(Null.make(effectiveOrder))
      onDragStateChange->Option.forEach(f => f(true))
      Pointer.addListener(#pointermove, onWindowMove)
      Pointer.addListener(#pointerup, onWindowUp)
      Pointer.addListener(#pointercancel, onWindowUp)
    | _ => ()
    }
  let onPointerDown = key =>
    e => {
      if dragRef.current == Null.null && e->ReactEvent.Pointer.button == 0 {
        let r = e->Pointer.currentTarget->Pointer.rect
        if e->Pointer.clientX >= r.right -. Types.\"GRIP_ZONE" {
          e->ReactEvent.Pointer.preventDefault
          startDrag(key, e->Pointer.pointerId, e->Pointer.clientX, e->Pointer.clientY)
        } else {
          cancelHold()
          let pointerId = e->Pointer.pointerId
          let clientX = e->Pointer.clientX
          let clientY = e->Pointer.clientY
          hold.current = Null.make({
            key,
            pointerId,
            startX: clientX,
            startY: clientY,
            lastX: clientX,
            lastY: clientY,
            timer: Bindings.Timer.setTimeout(() => {
              let h = hold.current
              hold.current = Null.null
              switch h {
              | Null.Value(h) => startDrag(h.key, h.pointerId, h.lastX, h.lastY)
              | Null => ()
              }
            }, Types.\"HOLD_MS"),
          })
        }
      }
    }
  let onPointerMove = e =>
    switch hold.current {
    | Null.Value(h) if h.pointerId == e->Pointer.pointerId =>
      h.lastX = e->Pointer.clientX
      h.lastY = e->Pointer.clientY
      if Math.hypot(e->Pointer.clientX -. h.startX, e->Pointer.clientY -. h.startY) > 6. {
        cancelHold()
      }
    | _ => ()
    }
  let onPointerUp = e =>
    switch hold.current {
    | Null.Value(h) if h.pointerId == e->Pointer.pointerId => cancelHold()
    | _ => ()
    }
  let onClickCapture = e =>
    if suppressClick.current {
      e->ReactEvent.Mouse.preventDefault
      e->ReactEvent.Mouse.stopPropagation
    }
  let placement = key => {
    let f = frames->Dict.get(key)
    let o = offsets->Dict.get(key)
    ReactDOM.Style.unsafeAddStyle(
      {},
      {
        "position": "absolute",
        "left": f->Option.mapOr(0., f => f.x),
        "top": f->Option.mapOr(0., f => f.y),
        "transform": o->Option.map(o =>
          `translate(${o.Types.x->Float.toString}px, ${o.y->Float.toString}px)`
        ),
        "transition": drag == Null.null ? "none" : `transform ${shiftMs->Int.toString}ms ease-out`,
        "opacity": ready ? 1 : 0,
      },
    )
  }
  let elementRef = key =>
    ReactDOM.Ref.callbackDomRef(el => {
      switch el {
      | Nullable.Value(el) => elements.current->Map.set(key, el)->ignore
      | _ => elements.current->Map.delete(key)->ignore
      }
      None
    })
  <div
    ref={ReactDOM.Ref.domRef(rowEl)}
    style={ReactDOM.Style.unsafeAddStyle(
      {},
      {
        "position": "relative",
        "width": "100%",
        "height": height,
        "transition": drag == Null.null ? "none" : `height ${shiftMs->Int.toString}ms ease-out`,
      },
    )}
  >
    {renderOrder
    ->Array.map(key =>
      switch byKey->Map.get(key) {
      | Some(item) =>
        let hidden = switch drag {
        | Null.Value(drag) => drag.key == key
        | Null => false
        }
        <div
          key
          ref={elementRef(key)}
          role="group"
          ariaLabel={l(Lingui.msgTag`Reorder ${Lingui.Text(item.label)}`)}
          onPointerDown={onPointerDown(key)}
          onPointerMove
          onPointerUp
          onPointerCancel=onPointerUp
          onClickCapture
          style={ReactDOM.Style.unsafeAddStyle(
            placement(key),
            {
              "opacity": hidden || !ready ? 0 : 1,
              "cursor": drag == Null.null ? "grab" : "grabbing",
              "touchAction": "none",
              "userSelect": "none",
            },
          )}
        >
          {item.node}
        </div>
      | None => React.null
      }
    )
    ->React.array}
    {switch trailing {
    | Some(trailing) if Bindings.JsValue.isTruthy(trailing) =>
      <div ref={elementRef(Types.\"TRAILING")} style={placement(Types.\"TRAILING")}>{trailing}</div>
    | _ => React.null
    }}
    {switch (drag, active) {
    | (Null.Value(drag), Some(active)) =>
      <div
        style={ReactDOM.Style.unsafeAddStyle(
          {},
          {
            "position": "absolute",
            "left": drag.x -. drag.grabX,
            "top": drag.y -. drag.grabY,
            "zIndex": 1000,
            "pointerEvents": "none",
            "borderRadius": 999,
            "boxShadow": "0 6px 18px rgba(0,0,0,0.18)",
            "transform": "scale(1.04)",
          },
        )}
      >
        {active.ghost}
      </div>
    | _ => React.null
    }}
  </div>
})

let \"SortablePills" = make
