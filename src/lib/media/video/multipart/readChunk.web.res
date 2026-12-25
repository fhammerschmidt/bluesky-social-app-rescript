type chunkReader = {read: (float, float) => promise<Uint8Array.t>, close: unit => unit}
@get external rawBytes: MediaVideoTypes.compressedVideo => ArrayBuffer.t = "bytes"

let createChunkReader = (video: MediaVideoTypes.compressedVideo) => {
  let bytesPromise = ref(None)
  let getBytes = () =>
    if JsValue.isTruthy(video.bytes) {
      Promise.resolve(video->rawBytes)
    } else {
      switch bytesPromise.contents {
      | Some(bytes) => bytes
      | None =>
        let bytes = Fetch.fetchUrl(video.uri)->Promise.then(Fetch.arrayBuffer)
        bytesPromise := Some(bytes)
        bytes
      }
    }
  {
    read: async (offset, size) => {
      let buffer = await getBytes()
      JsBytes.viewRange(buffer, offset, size)
    },
    close: () => (),
  }
}
