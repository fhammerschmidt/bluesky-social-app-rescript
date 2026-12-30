// Keep the narrow subset in its own lazy chunk. Cache the exact Promise until
// it rejects, then allow another load attempt.
@val external importSubset: @as("./mediabunnySubset") _ => promise<MediaBunny.module_> = "import"
let cached = ref(None)

let loadMediaBunny = () =>
  switch cached.contents {
  | Some(pending) => pending
  | None =>
    let pending = importSubset()->JsPromise.catchValue(error => {
      cached := None
      JsExn.throw(error)
    })
    cached := Some(pending)
    pending
  }
