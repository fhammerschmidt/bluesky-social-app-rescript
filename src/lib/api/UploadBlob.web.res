// Web callers can pass the actual File (a Blob) without loading it into memory.
let uploadBlob = async (client, input, encoding) =>
  switch UploadBlobTypes.runtimeInput(input) {
  | UploadBlobTypes.Uri(uri)
    if uri->String.startsWith("data:") || uri->String.startsWith("blob:") =>
    let blob = await Fetch.fetchUrl(uri)->Promise.then(Fetch.blob)
    let response = await RescriptAtproto.Client.uploadBlob(client, blob, {encoding: encoding})
    ({blob: response.body.blob}: RescriptAtproto.Client.uploadBody)
  | Blob(blob) =>
    let response = await RescriptAtproto.Client.uploadBlob(client, blob, {encoding: encoding})
    ({blob: response.body.blob}: RescriptAtproto.Client.uploadBody)
  | _ => UploadBlobTypes.invalidInput(input)
  }
