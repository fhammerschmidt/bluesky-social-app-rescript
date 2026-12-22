/**
 * Tracks bytes sent per part and reports overall progress (0..1) to the
 * existing single-value progress callback. Parts upload concurrently, so each
 * part reports its own running byte count and this sums them against the total.
 */
let createProgressAggregator = (totalBytes, setProgress) => {
  let sentByPart = Map.make()
  (partNumber, bytesSent) => {
    sentByPart->Map.set(partNumber, bytesSent)
    let sum = ref(0.)
    sentByPart->Map.forEach(value => sum := sum.contents +. value)
    setProgress(
      if totalBytes > 0. {
        Math.min(sum.contents /. totalBytes, 1.)
      } else {
        0.
      },
    )->ignore
  }
}
