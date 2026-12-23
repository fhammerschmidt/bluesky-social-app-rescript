module File = Bindings.ExpoFileSystem
type chunkReader = {read: (float, float) => promise<Uint8Array.t>, close: unit => unit}

// Seek and read synchronously: concurrent uploads share a single native handle.
let createChunkReader = (video: MediaVideoTypes.compressedVideo) => {
  let handle = video.uri->File.make->File.openHandle
  {
    read: (offset, size) => {
      handle->File.setOffset(offset)
      Promise.resolve(handle->File.readBytesSync(size))
    },
    close: () => handle->File.closeHandle->ignore,
  }
}
