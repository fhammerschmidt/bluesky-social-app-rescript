// Memoize the callback if its identity need not change on every render.
let useOnGesture = (onGestureCallback: GestureHandler.panBeginEvent => unit) => {
  let ctx = GlobalGestureEvents.useGlobalGestureEvents()
  React.useEffect2(() => {
    ctx.register()
    ctx.events->EventEmitter3.on("begin", onGestureCallback)->ignore
    Some(
      () => {
        ctx.unregister()
        ctx.events->EventEmitter3.offPayload("begin", onGestureCallback)->ignore
      },
    )
  }, (ctx, onGestureCallback))
}
