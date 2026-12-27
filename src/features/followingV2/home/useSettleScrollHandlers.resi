type handlers = Reanimated.contextualScrollHandlers<dict<unknown>>

type reports = {
  onBeginDrag: unit => unit,
  onEndDrag: (float, float) => unit,
  onMomentumEnd: float => unit,
  onLeaveTop: unit => unit,
  onReachTop: unit => unit,
}

let useSettleScrollHandlers: (handlers, option<reports>, Reanimated.sharedValue<float>) => handlers
