let mediaDir = "bsky-draft-media"
let getMediaDirectory = () => ExpoFileSystem.makeDirectory(ExpoFileSystem.document, mediaDir)

let getMediaFile = localRefPath =>
  ExpoFileSystem.makeChildFile(getMediaDirectory(), encodeURIComponent(localRefPath))

let dirCreated = ref(false)

let ensureDirectory = () => {
  if !dirCreated.contents {
    let directory = getMediaDirectory()
    if !(directory->ExpoFileSystem.directoryExists) {
      directory->ExpoFileSystem.createEmptyDirectory
    }
    dirCreated.contents = true
  }
}

let mediaExistsCache = Set.make()
let cachePopulated = ref(false)
let populateCachePromise: ref<option<promise<unit>>> = ref(None)

type saveDetails = {
  error: JsPromise.reason,
  localRefPath: string,
  sourcePath: string,
  destPath: string,
}

type errorDetails = {error: JsPromise.reason}
type saveContext = {localRefPath: string, sourcePath: string, destFile: ExpoFileSystem.file}

// Directory creation deliberately precedes the original copy catch. The native
// copy is awaited (even where the installed SDK performs it synchronously).
let saveMedia = NativeControl.createPreparedAwaitRecovery(
  ((localRefPath, sourcePath)) => {
    ensureDirectory()
    let destFile = getMediaFile(localRefPath)
    let sourcePath = if (
      !(sourcePath->String.startsWith("file://")) && sourcePath->String.startsWith("/")
    ) {
      `file://${sourcePath}`
    } else {
      sourcePath
    }
    {localRefPath, sourcePath, destFile}
  },
  _ => None,
  (_, _) => (),
  ({sourcePath, destFile}: saveContext) =>
    ExpoFileSystem.copy(ExpoFileSystem.make(sourcePath), destFile),
  (context, _) => mediaExistsCache->Set.add(context.localRefPath),
  (context, error) => {
    DraftLogger.logger.error(
      LoggerTypes.Text("Failed to save media to drafts storage"),
      Some(
        (
          {
            error,
            localRefPath: context.localRefPath,
            sourcePath: context.sourcePath,
            destPath: context.destFile->ExpoFileSystem.uri,
          }: saveDetails
        ),
      ),
    )
    JsExn.throw(error)
  },
)

let saveMediaToLocal = (localRefPath, sourcePath) => saveMedia((localRefPath, sourcePath))

let loadMediaFromLocal = async localRefPath => {
  let file = getMediaFile(localRefPath)
  if !(file->ExpoFileSystem.exists) {
    JsError.throwWithMessage(`Media file not found: ${localRefPath}`)
  }
  file->ExpoFileSystem.uri
}

let deleteMediaFromLocal = async localRefPath => {
  let file = getMediaFile(localRefPath)
  if file->ExpoFileSystem.exists {
    file->ExpoFileSystem.delete
  }
  mediaExistsCache->Set.delete(localRefPath)->ignore
}

let populateCacheInternal = () =>
  Promise.make((resolve, _) => {
    NativeControl.tryCatchSync(
      () => {
        let directory = getMediaDirectory()
        if directory->ExpoFileSystem.directoryExists {
          for item of directory->ExpoFileSystem.list->Array.asIterable {
            mediaExistsCache->Set.add(decodeURIComponent(ExpoFileSystem.itemName(item)))
          }
        }
        cachePopulated.contents = true
      },
      error =>
        DraftLogger.logger.warn(
          "Failed to populate media cache",
          Some(({error: error}: errorDetails)),
        ),
    )
    resolve()
  })

let getPopulation = () =>
  switch populateCachePromise.contents {
  | Some(pending) => pending
  | None =>
    let pending = populateCacheInternal()
    populateCachePromise.contents = Some(pending)
    pending
  }

let mediaExists = localRefPath =>
  if mediaExistsCache->Set.has(localRefPath) {
    true
  } else {
    if !cachePopulated.contents {
      getPopulation()->ignore
    }
    false
  }

let ensureMediaCachePopulated = async () => {
  if !cachePopulated.contents {
    await getPopulation()
  }
}

let clearMediaCache = () => {
  mediaExistsCache->Set.clear
  cachePopulated.contents = false
  populateCachePromise.contents = None
}

let revokeMediaUrl = (_: string) => ()
let revokeAllMediaUrls = () => ()
