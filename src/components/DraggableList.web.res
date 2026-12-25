module Style = Bindings.NativeStyle
module Pointer = Bindings.BrowserPointer

type props<'item> = {
  data: array<'item>,
  keyExtractor: 'item => string,
  renderItem: ('item, React.element) => React.element,
  onReorder: array<'item> => unit,
  onDragStart?: unit => unit,
  onDragEnd?: unit => unit,
  itemHeight: float,
  scrollRef?: React.ref<Nullable.t<Bindings.Reanimated.scrollView>>,
  scrollOffset?: Bindings.Reanimated.sharedValue<float>,
}

type dragPosition = {activeIndex: int, currentY: float, startY: float}
type dragState = Idle | Dragging(dragPosition)

let \"SortableList" = React.component((
  {data, keyExtractor, renderItem, onReorder, ?onDragStart, ?onDragEnd, itemHeight}: props<'item>,
) => {
  let theme = RescriptUi.useTheme()
  let (dragState, setDragState) = React.useState(() => Idle)
  let getNewPosition = state => {
    let translationY = state.currentY - state.startY
    let rawNewPos = Math.round(
      (Int.toFloat(state.activeIndex) * itemHeight + translationY) / itemHeight,
    )
    Math.max(0., Math.min(rawNewPos, Int.toFloat(Array.length(data) - 1)))
  }
  let onPointerMove = event =>
    switch dragState {
    | Idle => ()
    | Dragging(_) =>
      event->ReactEvent.Pointer.preventDefault
      setDragState(prev =>
        switch prev {
        | Idle => Idle
        | Dragging(prev) => Dragging({...prev, currentY: Pointer.clientY(event)})
        }
      )
    }
  let onPointerUp = () =>
    switch dragState {
    | Idle => ()
    | Dragging(drag) =>
      let newPos = getNewPosition(drag)
      if newPos != Int.toFloat(drag.activeIndex) {
        let next = []
        for item of Array.asIterable(data) {
          next->Array.push(item)->ignore
        }
        let moved =
          Bindings.JsArray.spliceRemoveAt(next, Int.toFloat(drag.activeIndex), 1.)->Array.getUnsafe(
            0,
          )
        Bindings.JsArray.spliceInsertAt(next, newPos, 0., moved)->ignore
        onReorder(next)
      }
      setDragState(_ => Idle)
      onDragEnd->Option.forEach(f => f())
    }
  let onPointerDown = (event, index) => {
    event->ReactEvent.Pointer.preventDefault
    Pointer.setPointerCapture(Pointer.directTarget(event), Pointer.pointerId(event))
    let next = Dragging({
      activeIndex: index,
      currentY: Pointer.clientY(event),
      startY: Pointer.clientY(event),
    })
    setDragState(_ => next)
    onDragStart->Option.forEach(f => f())
  }
  let newPos = switch dragState {
  | Idle => -1.
  | Dragging(drag) => getNewPosition(drag)
  }
  <Bindings.NativeView.PointerContainer
    style={Style.Array([
      Style.Object(
        dict{
          "height": Bindings.JsValue.toUnknown(Int.toFloat(Array.length(data)) * itemHeight),
          "position": Bindings.JsValue.toUnknown("relative"),
        },
      ),
      Style.Object(theme.atoms.bg_contrast_25),
    ])}
    onPointerMove
    onPointerUp
    onPointerCancel=onPointerUp
  >
    {data
    ->Array.mapWithIndex((item, index) => {
      let dragAtIndex = switch dragState {
      | Dragging(drag) if drag.activeIndex == index => Some(drag)
      | _ => None
      }
      let isActive = Option.isSome(dragAtIndex)
      let translationY = switch dragAtIndex {
      | Some(drag) =>
        Math.max(
          -Int.toFloat(index) * itemHeight,
          Math.min(
            drag.currentY - drag.startY,
            Int.toFloat(Array.length(data) - 1 - index) * itemHeight,
          ),
        )
      | None => 0.
      }
      let offset = switch dragState {
      | Dragging(drag) if !isActive =>
        let orig = drag.activeIndex
        if Int.toFloat(orig) < newPos && index > orig && Int.toFloat(index) <= newPos {
          -itemHeight
        } else if Int.toFloat(orig) > newPos && index < orig && Int.toFloat(index) >= newPos {
          itemHeight
        } else {
          0.
        }
      | _ => 0.
      }
      let dragHandle =
        <div
          onPointerDown={event => onPointerDown(event, index)}
          style={ReactDOM.Style.unsafeAddStyle(
            {},
            {
              "display": "flex",
              "justifyContent": "center",
              "alignItems": "center",
              "paddingLeft": 8,
              "paddingRight": 8,
              "paddingTop": 12,
              "paddingBottom": 12,
              "cursor": isActive ? "grabbing" : "grab",
              "touchAction": "none",
              "userSelect": "none",
            },
          )}
        >
          {React.jsx(
            SvgIconDotGrid.\"DotGrid2x3_Stroke2_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("lg"),
              "fill": Bindings.JsValue.toUnknown(
                theme.atoms.text_contrast_medium->RescriptUi.color,
              ),
              "style": Bindings.JsValue.toUnknown(
                Style.Object(dict{"pointerEvents": Bindings.JsValue.toUnknown("none")}),
              ),
            },
          )}
        </div>
      let transition = switch (isActive, dragState) {
      | (true, _) => "box-shadow 200ms ease, scale 200ms ease"
      | (false, Dragging(_)) => "transform 200ms ease"
      | (false, Idle) => "none"
      }
      <Bindings.NativeView
        key={keyExtractor(item)}
        style={Style.Array([
          Style.Object(
            dict{
              "position": Bindings.JsValue.toUnknown("absolute"),
              "top": Bindings.JsValue.toUnknown(Int.toFloat(index) * itemHeight),
              "left": Bindings.JsValue.toUnknown(0),
              "right": Bindings.JsValue.toUnknown(0),
              "height": Bindings.JsValue.toUnknown(itemHeight),
              "transform": Bindings.JsValue.toUnknown([
                {"translateY": isActive ? translationY : offset},
              ]),
              "scale": Bindings.JsValue.toUnknown(isActive ? 1.03 : 1.),
              "zIndex": Bindings.JsValue.toUnknown(isActive ? 999 : 0),
              "boxShadow": Bindings.JsValue.toUnknown(
                isActive ? "0 2px 12px rgba(0,0,0,0.06)" : "none",
              ),
              "transition": Bindings.JsValue.toUnknown(transition),
            },
          ),
        ])}
      >
        {renderItem(item, dragHandle)}
      </Bindings.NativeView>
    })
    ->React.array}
  </Bindings.NativeView.PointerContainer>
})

let make = \"SortableList"
