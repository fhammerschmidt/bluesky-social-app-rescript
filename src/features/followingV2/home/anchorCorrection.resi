type change = {contentChange: float, offsetChange: float}
type state = {shift: Null.t<float>, offsetY: Null.t<float>, contentHeight: Null.t<float>}
type kind = [#beginDrag | #scroll | #endDrag | #momentumEnd]
type result = {state: state, offsetY: float}
let \"ANCHOR_CORRECTION_TOLERANCE": float
let \"INITIAL_ANCHOR_CORRECTION_STATE": state
let anchorCorrection: change => float
let absorbAnchorCorrection: (state, kind, Reanimated.scrollEvent) => result
