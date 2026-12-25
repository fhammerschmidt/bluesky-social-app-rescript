let latestBandwidthEstimate = ref(None)
let get = () => latestBandwidthEstimate.contents

let set = estimate => {
  if !Bindings.JsValue.globalIsNaN(estimate) {
    latestBandwidthEstimate := Some(estimate)
  }
}
