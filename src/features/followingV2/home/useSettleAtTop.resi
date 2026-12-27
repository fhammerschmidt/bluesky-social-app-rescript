type handlers = {
  onBeginDrag: unit => unit,
  onEndDrag: (float, float) => unit,
  onMomentumEnd: float => unit,
  onLeaveTop: unit => unit,
}

type props = {enabled: bool, onRestAtTop?: unit => unit}
@inline(5.) let \"SETTLE_AT_TOP_LIMIT": float
let \"SETTLE_QUIET_MS": float
let useSettleAtTop: (string, option<V2PostFeedTypes.params>, props) => handlers
