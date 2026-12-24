module Fs = Bindings.ExpoFileSystem
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isNative: bool = "IS_NATIVE"
type details = {safeMessage: Bindings.JsPromise.reason}
type listing = {items: array<Fs.directoryItem>}
@module("#/logger") @scope("logger") external warn: (string, details) => unit = "warn"

// Earlier compressor versions left UUID-named MP4s in the temp/cache root.
let legacyOutputName = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.mp4$/i
let isLegacyCompressedVideo = name => RegExp.test(legacyOutputName, name)
let getCompressorOutputRoot = () => isIos ? Fs.makeDirectory3(Fs.document, "..", "tmp") : Fs.cache

// Call only when no upload is in flight, as in the original implementation.
let purgeCompressedVideos = () => {
  if isNative {
    let items = Bindings.NativeControl.tryCatchSync(
      () => {
        let root = getCompressorOutputRoot()
        Fs.directoryExists(root) ? Some({items: Fs.list(root)}) : None
      },
      error => {
        warn("Failed to list compressed videos", {safeMessage: error})
        None
      },
    )
    items->Option.forEach(({items}) =>
      Bindings.NativeControl.forOfArray(items, item =>
        switch item {
        | Fs.ListedFile(file) if isLegacyCompressedVideo(Fs.name(file :> Fs.file)) =>
          Bindings.NativeControl.tryCatchSync(
            () => Fs.delete(file :> Fs.file),
            error => warn("Failed to delete compressed video", {safeMessage: error}),
          )
        | _ => ()
        }
      )
    )
  }
}
