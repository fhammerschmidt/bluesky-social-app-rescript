let latestBandwidthEstimate = ref(None)
let get = () => latestBandwidthEstimate.contents

let set = estimate => {
  if !JsValue.globalIsNaN(estimate) {
    latestBandwidthEstimate := Some(estimate)
  }
}
