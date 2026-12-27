type handlers = Reanimated.contextualScrollHandlers<dict<unknown>>
type offsetOverride = {contentOffset: {"x": float, "y": float}}

// Both views use contextual worklet functions. ScrollContext preserves all
// four own fields (including undefined); the Reanimated type permits missing
// fields. Preserve the actual context object rather than copying it.
external contextualHandlers: ScrollContext.handlers => handlers = "%identity"

// Capture the worklet function rather than its whole module on the UI runtime.
@inline(never) let correctionWorklet = () => AnchorCorrection.absorbAnchorCorrection

let useAnchorCorrectionScrollHandlers = enabled => {
  let context = ScrollContext.useScrollHandlers()->contextualHandlers
  let {
    onBeginDrag: ?onBeginDragFromContext,
    onEndDrag: ?onEndDragFromContext,
    onScroll: ?onScrollFromContext,
    onMomentumEnd: ?onMomentumEndFromContext,
  }: handlers = context
  let state = Reanimated.useSharedValue(AnchorCorrection.\"INITIAL_ANCHOR_CORRECTION_STATE")
  let correction = correctionWorklet()
  let absorb = React.useCallback1(@directive("'worklet'") (kind, event: Reanimated.scrollEvent) => {
    let next = correction(Reanimated.get(state), kind, event)
    Reanimated.set(state, next.state)
    if next.offsetY === event.contentOffset["y"] {
      event
    } else {
      JsObject.copyWithOverrides(
        event,
        ({contentOffset: {"x": event.contentOffset["x"], "y": next.offsetY}}: offsetOverride),
      )
    }
  }, [state])
  let onBeginDrag = React.useCallback2(@directive("'worklet'") (event, ctx) => {
    let absorbed = absorb(#beginDrag, event)
    onBeginDragFromContext->Option.forEach(callback => callback(absorbed, ctx))
  }, (onBeginDragFromContext, absorb))
  let onEndDrag = React.useCallback2(@directive("'worklet'") (event, ctx) => {
    let absorbed = absorb(#endDrag, event)
    onEndDragFromContext->Option.forEach(callback => callback(absorbed, ctx))
  }, (onEndDragFromContext, absorb))
  let onMomentumEnd = React.useCallback2(@directive("'worklet'") (event, ctx) => {
    let absorbed = absorb(#momentumEnd, event)
    onMomentumEndFromContext->Option.forEach(callback => callback(absorbed, ctx))
  }, (onMomentumEndFromContext, absorb))
  let onScroll = React.useCallback2(@directive("'worklet'") (event, ctx) => {
    let absorbed = absorb(#scroll, event)
    onScrollFromContext->Option.forEach(callback => callback(absorbed, ctx))
  }, (onScrollFromContext, absorb))
  enabled ? ({onBeginDrag, onEndDrag, onMomentumEnd, onScroll}: handlers) : context
}
