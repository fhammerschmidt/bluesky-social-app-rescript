// A reader's actual rest at the top triggers a compare-and-swap settle.
let settleAtTopLimit = 5.
let settleQuietMs = 250.
let \"SETTLE_AT_TOP_LIMIT" = settleAtTopLimit
let \"SETTLE_QUIET_MS" = settleQuietMs

type handlers = {
  onBeginDrag: unit => unit,
  onEndDrag: (float, float) => unit,
  onMomentumEnd: float => unit,
  onLeaveTop: unit => unit,
}

type props = {enabled: bool, onRestAtTop?: unit => unit}

let useSettleAtTop = (feedDesc, params, {enabled, ?onRestAtTop}: props) => {
  let client = ReactQuery.useQueryClient()
  let settle = PostFeed.usePostFeedSettle(feedDesc, params)
  let key = PostFeed.\"RQKEY"(feedDesc, params)
  let isDragging = React.useRef(false)
  let timeout = React.useRef(None)
  let cancel = () => {
    Timer.clearOptionalTimeout(timeout.current)
    timeout.current = None
  }
  React.useEffect0(() => Some(cancel))
  let onRest = offsetY => {
    cancel()
    if enabled && !isDragging.current && !(offsetY > settleAtTopLimit) {
      let before = V2PostFeedCache.data(client, key)
      timeout.current = Some(Timer.setTimeout(() => {
          timeout.current = None
          onRestAtTop->Option.forEach(callback => callback())
          settle(before)->ignore
        }, settleQuietMs))
    }
  }

  (
    {
      onBeginDrag: () => {
        isDragging.current = true
        cancel()
      },
      onEndDrag: (offsetY, velocityY) => {
        isDragging.current = false
        if !JsValue.isTruthy(velocityY) {
          onRest(offsetY)
        }
      },
      onMomentumEnd: onRest,
      onLeaveTop: cancel,
    }: handlers
  )
}
