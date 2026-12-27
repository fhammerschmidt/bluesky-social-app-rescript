type handlers = Reanimated.contextualScrollHandlers<dict<unknown>>

type reports = {
  onBeginDrag: unit => unit,
  onEndDrag: (float, float) => unit,
  onMomentumEnd: float => unit,
  onLeaveTop: unit => unit,
  onReachTop: unit => unit,
}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: option<'fn> => 'fn = "useNonReactiveCallback"

let useSettleScrollHandlers = (inner: handlers, reports: option<reports>, offsetY) => {
  let {
    onBeginDrag: ?onBeginDragInner,
    onEndDrag: ?onEndDragInner,
    onScroll: ?onScrollInner,
    onMomentumEnd: ?onMomentumEndInner,
  }: handlers = inner
  let isAtTop = Reanimated.useSharedValue(true)
  let onBeginDragJS = useNonReactiveCallback(reports->Option.map(reports => reports.onBeginDrag))
  let onEndDragJS = useNonReactiveCallback(reports->Option.map(reports => reports.onEndDrag))
  let onMomentumEndJS = useNonReactiveCallback(
    reports->Option.map(reports => reports.onMomentumEnd),
  )
  let onLeaveTopJS = useNonReactiveCallback(reports->Option.map(reports => reports.onLeaveTop))
  let onReachTopJS = useNonReactiveCallback(reports->Option.map(reports => reports.onReachTop))
  let topLimit = UseSettleAtTop.\"SETTLE_AT_TOP_LIMIT"
  let onBeginDrag = React.useCallback3(
    @directive("'worklet'") (event: Reanimated.scrollEvent, ctx) => {
      onBeginDragInner->Option.forEach(callback => callback(event, ctx))
      Reanimated.set(offsetY, event.contentOffset["y"])
      Reanimated.scheduleOnRN(onBeginDragJS)
    },
    (onBeginDragInner, offsetY, onBeginDragJS),
  )
  let onEndDrag = React.useCallback5(
    @directive("'worklet'") (event: Reanimated.scrollEvent, ctx) => {
      onEndDragInner->Option.forEach(callback => callback(event, ctx))
      Reanimated.set(offsetY, event.contentOffset["y"])
      let atTop = event.contentOffset["y"] <= topLimit
      if atTop && !Reanimated.get(isAtTop) {
        Reanimated.scheduleOnRN(onReachTopJS)
      }
      Reanimated.set(isAtTop, atTop)
      Reanimated.scheduleOnRN2(
        onEndDragJS,
        event.contentOffset["y"],
        switch event.velocity {
        | Nullable.Value(velocity) =>
          switch velocity["y"] {
          | Nullable.Value(y) => y
          | _ => 0.
          }
        | _ => 0.
        },
      )
    },
    (onEndDragInner, offsetY, isAtTop, onReachTopJS, onEndDragJS),
  )
  let onMomentumEnd = React.useCallback5(
    @directive("'worklet'") (event: Reanimated.scrollEvent, ctx) => {
      onMomentumEndInner->Option.forEach(callback => callback(event, ctx))
      Reanimated.set(offsetY, event.contentOffset["y"])
      let atTop = event.contentOffset["y"] <= topLimit
      if atTop && !Reanimated.get(isAtTop) {
        Reanimated.scheduleOnRN(onReachTopJS)
      }
      Reanimated.set(isAtTop, atTop)
      Reanimated.scheduleOnRN1(onMomentumEndJS, event.contentOffset["y"])
    },
    (onMomentumEndInner, offsetY, isAtTop, onReachTopJS, onMomentumEndJS),
  )
  let onScroll = React.useCallback5(
    @directive("'worklet'") (event: Reanimated.scrollEvent, ctx) => {
      onScrollInner->Option.forEach(callback => callback(event, ctx))
      Reanimated.set(offsetY, event.contentOffset["y"])
      let atTop = event.contentOffset["y"] <= topLimit
      if atTop !== Reanimated.get(isAtTop) {
        Reanimated.set(isAtTop, atTop)
        Reanimated.scheduleOnRN(atTop ? onReachTopJS : onLeaveTopJS)
      }
    },
    (onScrollInner, offsetY, isAtTop, onReachTopJS, onLeaveTopJS),
  )
  reports === None ? inner : ({onBeginDrag, onEndDrag, onMomentumEnd, onScroll}: handlers)
}
