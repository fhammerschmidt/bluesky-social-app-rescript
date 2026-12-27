// Native MVCP offset corrections match content-height changes within 2pt.
let tolerance = 2.
let minContentChange = 0.5
let \"ANCHOR_CORRECTION_TOLERANCE" = tolerance
type change = {contentChange: float, offsetChange: float}
type state = {shift: Null.t<float>, offsetY: Null.t<float>, contentHeight: Null.t<float>}
type kind = [#beginDrag | #scroll | #endDrag | #momentumEnd]
type result = {state: state, offsetY: float}
let initialState: state = {shift: Null.null, offsetY: Null.null, contentHeight: Null.null}
let \"INITIAL_ANCHOR_CORRECTION_STATE" = initialState

let anchorCorrection =
  @directive("'worklet'") ({contentChange, offsetChange}: change) =>
    if (
      Math.abs(contentChange) <= minContentChange ||
        Math.abs(offsetChange - contentChange) > tolerance
    ) {
      0.
    } else {
      contentChange
    }

// Worklet state is shared with native code using its original explicit nulls.
let absorbAnchorCorrection =
  @directive("'worklet'") (state: state, kind: kind, event: Reanimated.scrollEvent): result => {
    let offsetY = event.contentOffset["y"]
    let contentHeight = event.contentSize.height
    let shift = kind === #beginDrag ? Null.make(0.) : state.shift
    let shift = switch (kind, shift, state.offsetY, state.contentHeight) {
    | (#scroll, Null.Value(shift), Value(previousOffset), Value(previousHeight)) =>
      Null.make(
        shift +
        anchorCorrection({
          contentChange: contentHeight - previousHeight,
          offsetChange: offsetY - previousOffset,
        }),
      )
    | _ => shift
    }
    let ends =
      kind === #momentumEnd ||
        (kind === #endDrag &&
          switch event.velocity {
          | Nullable.Value(velocity) => !JsValue.isTruthy(velocity["y"])
          | _ => true
          })
    {
      state: {
        shift: ends ? Null.null : shift,
        offsetY: Null.make(offsetY),
        contentHeight: Null.make(contentHeight),
      },
      offsetY: offsetY -
      switch shift {
      | Null.Value(shift) => shift
      | Null => 0.
      },
    }
  }
