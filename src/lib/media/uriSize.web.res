let getUriSize = async uri => {
  let response = await Fetch.fetchUrl(uri)
  let blob = await response->Fetch.blob
  blob->BrowserMedia.blobSize
}
