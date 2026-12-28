module Types = GroupedNotificationTypes

type hideReason = [#left | #refreshed | #gone | #pressed]

type hideInput = {
  isInView: bool,
  isFetchingTop: bool,
  topRequestedAt: option<float>,
  shownTopRequestedAt: float,
}

let refreshPillHideReason = (
  {isInView, isFetchingTop, topRequestedAt, shownTopRequestedAt}: hideInput,
): hideReason =>
  if !isInView {
    #left
  } else if (
    isFetchingTop ||
    topRequestedAt->Option.mapOr(false, timestamp => timestamp > shownTopRequestedAt)
  ) {
    #refreshed
  } else {
    #gone
  }

let impressionDelayMs = 250.0
let \"IMPRESSION_DELAY_MS" = impressionDelayMs

type impression = Pending | Counted | Pressed

type showing = {
  shownAt: float,
  topRequestedAt: float,
  mutable impression: impression,
  mutable timer: option<Timer.timeoutId>,
}

type metricProps = {tab: Types.feed, reason?: hideReason, shownMs?: float}
type metric = (string, metricProps) => unit
type top = {requestedAt: float}

type input = {
  metric: metric,
  tab: Types.feed,
  isInView: bool,
  visible: bool,
  top: option<top>,
  isFetchingTop: bool,
  onPress: unit => unit,
}

let useRefreshPillMetrics = (
  {metric, tab, isInView, visible, top, isFetchingTop, onPress}: input,
) => {
  let isForeground = AppState.useAppState() !== Nullable.make(#background)
  let isShown = visible && isForeground
  let showing = React.useRef(None)
  let topRequestedAt = top->Option.map(page => page.requestedAt)
  let count = current =>
    switch current.impression {
    | Pending =>
      Timer.clearOptionalTimeout(current.timer)
      current.impression = Counted
      metric("notifications:refreshPill:impression", {tab: tab})
    | _ => ()
    }
  let end = (current, reason) => {
    showing.current = None
    Timer.clearOptionalTimeout(current.timer)
    switch current.impression {
    | Pending => ()
    | Counted | Pressed =>
      metric(
        "notifications:refreshPill:hide",
        {
          tab,
          reason: current.impression === Pressed ? #pressed : reason,
          shownMs: Date.now() - current.shownAt,
        },
      )
    }
  }
  React.useEffect7(() => {
    switch (isShown, showing.current, topRequestedAt) {
    | (true, None, Some(topRequestedAt)) =>
      let next = {shownAt: Date.now(), topRequestedAt, impression: Pending, timer: None}
      next.timer = Some(Timer.setTimeout(() => count(next), impressionDelayMs))
      showing.current = Some(next)
    | (false, Some(current), topRequestedAt) =>
      end(
        current,
        refreshPillHideReason({
          isInView: isInView && isForeground,
          isFetchingTop,
          topRequestedAt,
          shownTopRequestedAt: current.topRequestedAt,
        }),
      )
    | _ => ()
    }
    None
  }, (count, end, isShown, isInView, isForeground, isFetchingTop, topRequestedAt))
  let onEffectsGone = React.useEffectEvent(() =>
    showing.current->Option.forEach(current => end(current, #left))
  )
  React.useEffect0(() => Some(() => onEffectsGone()))
  () => {
    showing.current->Option.forEach(current => {
      count(current)
      current.impression = Pressed
      metric("notifications:refreshPill:press", {tab, shownMs: Date.now() - current.shownAt})
    })
    onPress()
  }
}
