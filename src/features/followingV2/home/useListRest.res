let quietMs = 120.
let \"LIST_REST_QUIET_MS" = quietMs

type handlers = Reanimated.contextualScrollHandlers<dict<unknown>>
type waiting = {promise: promise<unit>, resolve: unit => unit}
type result = {scrollHandlers: handlers, onLayout: unit => unit, atRest: unit => promise<unit>}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

// A list rests only after first layout, outside a drag, after the quiet period;
// all callers waiting for that rest share one promise.
let useListRest = (inner: handlers, enabled) => {
  let {
    onBeginDrag: ?onBeginDragInner,
    onEndDrag: ?onEndDragInner,
    onScroll: ?onScrollInner,
    ?onMomentumEnd,
  }: handlers = inner
  let isDragging = Reanimated.useSharedValue(false)
  let lastScrollAt = Reanimated.useSharedValue(0.)
  let isLaidOut = React.useRef(false)
  let waiting = React.useRef(None)
  let timeout = React.useRef(None)
  React.useEffect0(() => Some(() => Timer.clearOptionalTimeout(timeout.current)))

  // The recursively scheduled check reads only stable refs/shared values.
  let rec checkRest = () => {
    Timer.clearOptionalTimeout(timeout.current)
    switch waiting.current {
    | Some(pending) if isLaidOut.current && !Reanimated.get(isDragging) =>
      let wait = Reanimated.get(lastScrollAt) + quietMs - Date.now()
      if wait > 0. {
        timeout.current = Some(Timer.setTimeout(checkRest, wait))
      } else {
        pending.resolve()
        waiting.current = None
      }
    | _ => ()
    }
  }
  let check = useNonReactiveCallback(checkRest)
  let onBeginDrag = React.useCallback2(@directive("'worklet'") (event, context) => {
    onBeginDragInner->Option.forEach(callback => callback(event, context))
    Reanimated.set(isDragging, true)
  }, (onBeginDragInner, isDragging))
  let onEndDrag = React.useCallback4(@directive("'worklet'") (event, context) => {
    onEndDragInner->Option.forEach(callback => callback(event, context))
    Reanimated.set(isDragging, false)
    Reanimated.set(lastScrollAt, Date.now())
    Reanimated.scheduleOnRN(check)
  }, (onEndDragInner, isDragging, lastScrollAt, check))
  let onScroll = React.useCallback2(@directive("'worklet'") (event, context) => {
    onScrollInner->Option.forEach(callback => callback(event, context))
    Reanimated.set(lastScrollAt, Date.now())
  }, (onScrollInner, lastScrollAt))

  (
    {
      scrollHandlers: enabled ? {onBeginDrag, onEndDrag, onScroll, ?onMomentumEnd} : inner,
      onLayout: () => {
        isLaidOut.current = true
        check()
      },
      atRest: () => {
        let pending = switch waiting.current {
        | Some(pending) => pending
        | None =>
          let resolve = ref(() => ())
          let promise = Promise.make((run, _) => resolve := run)
          let pending = {promise, resolve: resolve.contents}
          waiting.current = Some(pending)
          pending
        }
        check()
        pending.promise
      },
    }: result
  )
}
