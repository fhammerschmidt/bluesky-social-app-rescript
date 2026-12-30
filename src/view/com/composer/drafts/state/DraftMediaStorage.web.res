type mediaRecord = {blob: BrowserMedia.blob, createdAt: string}
type errorDetails = {error: JsPromise.reason}
type sourceDetails = {error: JsPromise.reason, sourcePath: string}
type conversionDetails = {error: JsPromise.reason, localRefPath: string, sourcePath: string}
type saveDetails = {error: JsPromise.reason, localRefPath: string}
type urlDetails = {url: string}

let store = IdbKeyval.createStore("bsky-draft-media", "media")
let mediaExistsCache = Set.make()
let cachePopulated = ref(false)
let populateCachePromise: ref<option<promise<unit>>> = ref(None)
let createdBlobUrls = Set.make()

// Native async returns the response.blob() promise rather than awaiting it;
// the blob-URL catch covers fetch and synchronous invocation failures only.
let blobFromBlobUrl = JsPromise.assimilatedAsync(
  NativeControl.createPreparedAwaitRecovery(
    sourcePath => sourcePath,
    _ => None,
    (_, _) => (),
    Fetch.fetchUrl,
    (_, response) => Fetch.blob(response),
    (sourcePath, error) => {
      DraftLogger.logger.error(
        LoggerTypes.Text("Failed to fetch blob URL - it may have been revoked"),
        Some(({error, sourcePath}: sourceDetails)),
      )
      JsExn.throw(error)
    },
  ),
)

let blobFromOtherUrl = JsPromise.assimilatedAsync(async sourcePath => {
  let response = await Fetch.fetchUrl(sourcePath)
  if !(sourcePath->String.startsWith("data:")) && !Fetch.ok(response) {
    JsError.throwWithMessage(`Failed to fetch media: ${Float.toString(Fetch.status(response))}`)
  }
  Fetch.blob(response)
})

let toBlob = sourcePath =>
  if sourcePath->String.startsWith("blob:") {
    blobFromBlobUrl(sourcePath)
  } else {
    blobFromOtherUrl(sourcePath)
  }

// The two native awaits share one raw failure boundary, with conversion and
// storage distinguished for the original logging and rejection identity.
type phase = Converting | Saving
type saveContext = {localRefPath: string, sourcePath: string, phase: ref<phase>}

let saveMedia = NativeControl.createAwaitTransformGuard(
  ((localRefPath, sourcePath)): saveContext => {localRefPath, sourcePath, phase: ref(Converting)},
  context => toBlob(context.sourcePath),
  (context, blob) => {
    context.phase.contents = Saving
    let pending = IdbKeyval.set(
      context.localRefPath,
      {blob, createdAt: Date.make()->Date.toISOString},
      store,
    )
    {pending, value: ()}
  },
  (context, _) => mediaExistsCache->Set.add(context.localRefPath),
  (context, error) => {
    switch context.phase.contents {
    | Converting =>
      DraftLogger.logger.error(
        LoggerTypes.Text("Failed to convert source to blob"),
        Some(
          (
            {
              error,
              localRefPath: context.localRefPath,
              sourcePath: context.sourcePath,
            }: conversionDetails
          ),
        ),
      )
    | Saving =>
      DraftLogger.logger.error(
        LoggerTypes.Text("Failed to save media to IndexedDB"),
        Some(({error, localRefPath: context.localRefPath}: saveDetails)),
      )
    }
    JsExn.throw(error)
  },
  _ => (),
)

let saveMediaToLocal = (localRefPath, sourcePath) => saveMedia((localRefPath, sourcePath))

let loadMediaFromLocal = async localRefPath => {
  let record: Nullable.t<mediaRecord> = await IdbKeyval.get(localRefPath, store)
  switch record {
  | Nullable.Value(record) =>
    let url = BrowserCanvas.createObjectURL(record.blob)
    DraftLogger.logger.debug("Created blob URL", Some(({url: url}: urlDetails)))
    createdBlobUrls->Set.add(url)
    url
  | _ => JsError.throwWithMessage(`Media file not found: ${localRefPath}`)
  }
}

let deleteMediaFromLocal = async localRefPath => {
  await IdbKeyval.deleteValue(localRefPath, store)
  mediaExistsCache->Set.delete(localRefPath)->ignore
}

let populateCacheInternal = NativeControl.createPreparedAwaitRecovery(
  () => (),
  _ => None,
  (_, _) => (),
  () => IdbKeyval.keys(store),
  (_, keys) => {
    for key of keys->Array.asIterable {
      mediaExistsCache->Set.add(key)
    }
    cachePopulated.contents = true
  },
  (_, error) =>
    DraftLogger.logger.warn("Failed to populate media cache", Some(({error: error}: errorDetails))),
)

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

let revokeMediaUrl = url => {
  if url->String.startsWith("blob:") {
    DraftLogger.logger.debug("Revoking blob URL", Some(({url: url}: urlDetails)))
    BrowserCanvas.revokeObjectURL(url)
    createdBlobUrls->Set.delete(url)->ignore
  }
}

let revokeAllMediaUrls = () => {
  DraftLogger.logger.debug(`Revoking ${Int.toString(createdBlobUrls->Set.size)} blob URLs`, None)
  for url of createdBlobUrls->Set.values->IteratorObject.asIterable {
    BrowserCanvas.revokeObjectURL(url)
  }
  createdBlobUrls->Set.clear
}
