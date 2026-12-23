module File = Bindings.ExpoFileSystem
@module("#/env") external isNative: bool = "IS_NATIVE"
let imageCacheDirectory = ref(Nullable.undefined)

let getImageCacheDirectory = () =>
  if isNative {
    switch imageCacheDirectory.contents {
    | Nullable.Value(directory) => Null.make(directory)
    | _ =>
      let dir = File.makeDirectory(File.cache, "bsky-composer")
      imageCacheDirectory := Nullable.make(dir)
      Null.make(dir)
    }
  } else {
    Null.null
  }

let moveIfNecessary = async from => {
  let cacheDir = isNative ? getImageCacheDirectory() : Null.null
  switch cacheDir {
  | Null.Value(cacheDir) if !(from->String.startsWith(cacheDir->File.directoryUri)) =>
    let source = File.make(from->String.startsWith("/") ? "file://" ++ from : from)
    let destination = File.makeChildFile(cacheDir, Bindings.Nanoid.nonSecureWithSize(36))
    cacheDir->File.createDirectory({idempotent: true, intermediates: true})
    await source->File.move(destination)
    destination->File.uri
  | _ => from
  }
}
