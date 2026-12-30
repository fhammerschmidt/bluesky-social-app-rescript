// Android file:// URIs require XMLHttpRequest rather than fetch.
let loadBlob = async uri =>
  await Promise.make((resolve, reject) => {
    let xhr = Xhr.make()
    xhr->Xhr.onLoad(() => resolve(xhr->Xhr.responseBlob))
    xhr->Xhr.onError(() => reject(JsError.make("Failed to load blob")))
    xhr->Xhr.setResponseType(#blob)
    xhr->Xhr.openAsyncGet(#GET, uri, true)
    xhr->Xhr.sendNull(Null.null)
  })

// React Native can inflate JPEG uploads. Copy to a temporary .bin rather
// than changing the original, then delete the temporary copy after the read.
let loadCopiedBlob = NativeControl.createPreparedAwaitRecoveryWithOptions(
  path => path,
  _ => None,
  (_, _) => (),
  loadBlob,
  (_, blob) => blob,
  (_, reason) => JsExn.throw(reason),
  {guardPreparation: false, onFinally: ManipNativeFile.safeDelete},
)

let withSafeFile = JsPromise.assimilatedAsync(async uri =>
  if uri->String.endsWith(".jpeg") || uri->String.endsWith(".jpg") {
    let path =
      ExpoFileSystem.makeChildFile(
        ExpoFileSystem.cache,
        `${NativeUuid.v4()}.bin`,
      )->ExpoFileSystem.uri
    let copied = try {
      await ExpoFileSystem.copy(ExpoFileSystem.make(uri), ExpoFileSystem.make(path))
      true
    } catch {
    | _ => false
    }
    copied ? loadCopiedBlob(path) : loadBlob(uri)
  } else {
    loadBlob(uri)
  }
)

let asBlob = JsPromise.assimilatedAsync(async uri => withSafeFile(uri))

let uploadBlob = (client, input, encoding) =>
  JsPromise.assimilatedAsync(async () =>
    switch UploadBlobTypes.runtimeInput(input) {
    | UploadBlobTypes.Uri(uri) if uri->String.startsWith("file:") =>
      UploadBlobTypes.upload(client, await asBlob(uri), encoding)
    | Uri(uri) if uri->String.startsWith("/") =>
      UploadBlobTypes.upload(client, await asBlob(`file://${uri}`), encoding)
    | Uri(uri) if uri->String.startsWith("data:") =>
      let blob = await Fetch.fetchUrl(uri)->Promise.then(Fetch.blob)
      UploadBlobTypes.upload(client, blob, encoding)
    | Blob(blob) => UploadBlobTypes.upload(client, blob, encoding)
    | _ => UploadBlobTypes.invalidInput(input)
    }
  )()
