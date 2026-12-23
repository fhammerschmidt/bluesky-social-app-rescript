let getUriSize = async uri => {
  let response = await Bindings.Fetch.fetchUrl(uri)
  let blob = await response->Bindings.Fetch.blob
  blob->Bindings.BrowserMedia.blobSize
}
