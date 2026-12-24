// Width of the strip at a pill's right end where a drag starts at once.
let \"GRIP_ZONE" = 36.
// Time for a press elsewhere on a pill to become a drag.
let \"HOLD_MS" = 250.
// Gap between pills and wrapped rows.
let \"GAP" = 8.
// Key for the non-draggable trailing pill.
let \"TRAILING" = "__trailing"

type size = {w: float, h: float}
type frame = {x: float, y: float, w: float, h: float}
type point = {x: float, y: float}

// Replay the wrap layout on the UI runtime with no closures over React state.
let layoutFor =
  @directive("'worklet'") (order, sizes, rowWidth, withTrailing) => {
    let out = dict{}
    let x = ref(0.)
    let y = ref(0.)
    let rowH = ref(0.)
    let keys = if withTrailing {
      let keys = Bindings.JsArray.fromArray(order)
      keys->Array.push(\"TRAILING")->ignore
      keys
    } else {
      order
    }
    let i = ref(0)
    while i.contents < keys->Array.length {
      let key = keys->Array.getUnsafe(i.contents)
      i := i.contents + 1
      let s: size = sizes->Dict.getUnsafe(key)
      if Bindings.JsValue.isTruthy(s) {
        if x.contents > 0. && x.contents +. s.w > rowWidth +. 0.5 {
          x := 0.
          y := y.contents +. rowH.contents +. \"GAP"
          rowH := 0.
        }
        out->Dict.set(key, {x: x.contents, y: y.contents, w: s.w, h: s.h})
        x := x.contents +. s.w +. \"GAP"
        rowH := Math.max(rowH.contents, s.h)
      }
    }
    out
  }

// Sizes fill in heights when a frame does not have one.
let rowHeightFor =
  @directive("'worklet'") (frames: dict<frame>, sizes: Nullable.t<dict<size>>) => {
    let h = ref(0.)
    let keys = frames->Dict.keysToArray
    for i in 0 to keys->Array.length - 1 {
      let key = keys->Array.getUnsafe(i)
      let f = frames->Dict.getUnsafe(key)
      let frameHeight = f.h
      let fh = if Bindings.JsValue.isTruthy(frameHeight) {
        frameHeight
      } else {
        switch sizes {
        | Nullable.Value(sizes) =>
          let size = sizes->Dict.getUnsafe(key)
          let sizeHeight = Bindings.JsValue.isTruthy(size) ? size.h : 0.
          Bindings.JsValue.isTruthy(sizeHeight) ? sizeHeight : 0.
        | _ => 0.
        }
      }
      h := Math.max(h.contents, f.y +. fh)
    }
    h.contents
  }

// True when both lists hold the same keys, in any order.
let isSameSet = (a, b) =>
  a->Array.length == b->Array.length && {
      let set = b->Set.fromArray
      a->Array.every(item => set->Set.has(item))
    }
